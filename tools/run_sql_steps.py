#!/usr/bin/env python3
"""本書の SQL を実際の Databricks SQL エディタで実行し、結果を検証記録に残す。

制作用の補助スクリプトです。読者がこのスクリプトを使う必要はありません。
ブラウザー操作には agent-browser を使い、ログイン済みの Chrome の
SQL エディタ タブに SQL を貼り付けて「すべてを実行」を押し、
画面に表示された結果の表を読み取ります。

    python tools/run_sql_steps.py sql/ch06.sql            # 本文
    python tools/run_sql_steps.py practice/ch06.sql       # 章末の練習

SQL ファイルは次の形式で手順に分けます。

    -- @step 1 ボリュームの中身を一覧する
    LIST '/Volumes/workspace/bookshop/raw/';
    -- @step 2 わざと失敗させる @expect-error
    INSERT INTO ...;

一つの @step が、読者が SQL エディタに貼り付けて一度に実行する範囲です。
@expect-error を付けた手順は、エラーになることを確かめます。
結果は verification/logs/<ファイル名>.json に保存します。
"""
import json
import os
import re
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AB = os.environ.get('BOOK_AB', 'agent-browser')
EDITOR_URL = os.environ.get('BOOK_EDITOR_URL')
MASK = os.environ.get('BOOK_MASK')
EXTRA_MASKS = json.loads(os.environ.get('BOOK_EXTRA_MASKS', '{}'))

GRID_JS = r'''(async()=>{
 const res={};
 const err=document.querySelector('[data-testid="error-summary-container"]');
 if(err){res.error=(err.closest('[data-testid^="result-page"]')||err).innerText.split('\n診断エラー')[0];}
 const nav=document.querySelector('[data-testid="results-navifation-text"]');
 res.nav=nav?nav.innerText:null;
 const grid=document.querySelector('[data-testid="datagrid.grid.right"]');
 if(grid&&!res.error){
   // 列の多い結果は、画面に入る列しか描かれないので、横に送りながら集める
   let sc=grid;while(sc&&!(sc.scrollWidth>sc.clientWidth+5))sc=sc.parentElement;
   const rows={};
   const grab=()=>{for(const c of grid.querySelectorAll('[data-row][data-col]')){const r=+c.dataset.row,k=+c.dataset.col;(rows[r]=rows[r]||{})[k]=(c.querySelector('.dg--header-text')||c).innerText.trim();}};
   const wait=ms=>new Promise(r=>setTimeout(r,ms));
   if(sc){sc.scrollLeft=0;await wait(300);}
   grab();
   while(sc&&sc.scrollLeft+sc.clientWidth<sc.scrollWidth-2){sc.scrollLeft+=Math.floor(sc.clientWidth*0.8);await wait(400);grab();}
   if(sc){sc.scrollLeft=0;}
   res.rows=Object.keys(rows).map(Number).sort((a,b)=>a-b).map(r=>{const o=rows[r];return Object.keys(o).map(Number).sort((a,b)=>a-b).map(k=>o[k]);});
 }
 const foot=document.querySelector('[data-testid="CommandResultFooterMessages"]');
 if(foot){const m=foot.parentElement.innerText.match(/(\d[\d,]*)行/);res.row_count=m?m[1]:null;}
 const page=document.querySelector('[data-testid^="result-page"]');
 if(!grid&&!res.error&&page){res.text=page.innerText.slice(0,8000);}
 const st=[...document.querySelectorAll('span,div')].find(e=>/最後の処理が失敗しました/.test(e.textContent)&&e.children.length===0);
 res.failed_banner=!!st;
 return JSON.stringify(res);
})()'''


def ab(*args, timeout=180):
    r = subprocess.run([AB, '--session', 'dbx-book', *args], capture_output=True, text=True, timeout=timeout)
    out = r.stdout.strip()
    if MASK:  # 記録にアカウントのメールアドレスを残さない
        out = re.sub(MASK, '<メールアドレス>', out)
    for pattern, label in EXTRA_MASKS.items():  # ユーザー ID やワークスペース ID も残さない
        out = re.sub(pattern, label, out)
    return out


def ev(js):
    out = ab('eval', js)
    for _ in range(2):
        try:
            out = json.loads(out)
        except Exception:
            break
        if not isinstance(out, str):
            break
    return out


SEL = '[data-testid^="result-page"],[data-testid="datagrid.grid.right"],[data-testid="error-summary-container"]'
SNAP = "[...document.querySelectorAll('%s')].map(e=>e.innerText).join('\\n')" % SEL
STAMP_JS = "(()=>{document.querySelectorAll('%s').forEach(e=>e.__bookStale=1);window.__bookPrev=%s;return 1})()" % (SEL, SNAP)
# 結果欄の中身が前回と違うときだけ「新しい結果」とみなす（要素が描き直されただけでは判断しない）
FRESH_JS = "(()=>{const els=[...document.querySelectorAll('%s')];return els.length>0&&%s!==window.__bookPrev})()" % (SEL, SNAP)


IDLE_JS = "!!document.querySelector('[data-testid=\"notebook-query-run-button-idle\"]')"
# 実行ボタンが「実行中」に変わった瞬間をページ内で 50 ミリ秒ごとに記録する
WATCH_JS = ("(()=>{window.__bookRunSeen=false;clearInterval(window.__bookTimer);"
            "window.__bookTimer=setInterval(()=>{if(!document.querySelector('[data-testid=\"notebook-query-run-button-idle\"]'))"
            "window.__bookRunSeen=true},50);return 1})()")
# 画面の行の DOM は表示順に並ぶとは限らないので、エディタのモデルから本文を読む
EDITOR_TEXT_JS = ("(()=>{try{return monaco.editor.getEditors()[0].getModel().getValue()}"
                  "catch(e){return (document.querySelector('.monaco-editor .view-lines')||{}).innerText||''}})()")


def idle():
    return ev(IDLE_JS) is True


def set_sql(sql):
    # 読者が本書の SQL を貼り付けるのと同じく、入力欄の中身をまとめて置き換える
    # （1 文字ずつ入力すると、エディタの自動字下げで行頭の空白が変わるため）
    js = ("(()=>{const ed=monaco.editor.getEditors()[0];const m=ed.getModel();ed.focus();"
          "ed.executeEdits('book',[{range:m.getFullModelRange(),text:%s}]);ed.pushUndoStop();return m.getValue().length})()"
          % json.dumps(sql))
    if not isinstance(ev(js), int):
        ab('click', '.monaco-editor .view-lines')
        ab('press', 'Control+a')
        ab('press', 'Delete')
        ab('keyboard', 'inserttext', sql)
    time.sleep(0.3)
    ab('press', 'Escape')  # AI の入力候補（薄い文字）を閉じる。候補は実行される SQL には入らない


def squash(t):
    return re.sub(r'\s+', '', t or '')


def sent_commands():
    """ページがサーバーに送った SQL を、送った順に返す。

    エディタは、本文を変えると updateCmd で本文をサーバーに保存し、
    実行ボタンでは runCmd で実行する本文（newCommandText）を送る。
    画面に表示された本文ではなく、ここで実際に送られた本文を確かめる。
    リクエストのヘッダーは読まない。
    """
    out = ab('--json', 'network', 'requests', '--method', 'POST', '--filter', '/command/')
    try:
        reqs = json.loads(out)['data']['requests']
    except Exception:
        return []
    sent = []
    for r in reqs:
        try:
            body = json.loads(r.get('postData') or '')
        except Exception:
            continue
        if body.get('@method') == 'updateCmd':
            sent.append(('update', (body.get('changes') or {}).get('command')))
        elif body.get('@method') == 'runCmd':
            sent.append(('run', body.get('newCommandText')))
    return sent


def wait_synced(sql, timeout=6):
    """入力した本文が updateCmd でサーバーに届いたかを待つ。"""
    end = time.time() + timeout
    while time.time() < end:
        if any(kind == 'update' and squash(text) == squash(sql) for kind, text in sent_commands()):
            return True
        time.sleep(0.5)
    return False


_first_run = True


def run(sql, max_wait=900):
    global _first_run
    opened = False
    if EDITOR_URL and '/editor/queries/' not in ab('get', 'url'):
        ab('open', EDITOR_URL)
        opened = True
        for _ in range(30):
            time.sleep(1)
            if ev("!!document.querySelector('.monaco-editor .view-lines')") is True and idle():
                break
        time.sleep(4)  # 保存済みのクエリー本文が読み込まれ終わるのを待つ
    if opened or _first_run:
        _first_run = False
        # 開き直したときは前回の結果が遅れて描かれるので、それが出そろうまで待つ
        for _ in range(10):
            if ev("document.querySelectorAll('%s').length>0" % SEL) is True:
                break
            time.sleep(1)
        time.sleep(3)
    # ページを開いた直後は、エディタがまだ本文の変更を受け取っていないことがある。
    # そのときは画面の本文だけが変わり、少し後で保存済みの本文（前回の SQL）に戻され、
    # 実行ボタンでは前回の SQL が実行される（2026-12-08 に、第 58 章の後片付けで実際に起きた）。
    # そこで、入力した本文が updateCmd でサーバーに届いたことを確かめてから実行する。
    already = squash(ev(EDITOR_TEXT_JS)) == squash(sql)  # 同じ本文なら updateCmd は送られない
    ab('network', 'requests', '--clear')
    for attempt in range(5):
        set_sql(sql)
        time.sleep(1 + attempt)
        shown = squash(ev(EDITOR_TEXT_JS))
        if shown.startswith(squash(sql)[:200]) and (already or wait_synced(sql)):
            break
        print('  (エディタが入力を受け取っていないので、入れ直します)')
        time.sleep(2)
    else:
        raise RuntimeError('SQL を入力欄に書き込めません（サーバーに本文が届きません）')
    time.sleep(1)
    if not squash(ev(EDITOR_TEXT_JS)).startswith(squash(sql)[:200]):  # 押す直前にもう一度確かめる
        raise RuntimeError('実行の直前に、入力欄の本文が別の本文に戻りました')
    ab('network', 'requests', '--clear')
    started = datetime.now(timezone.utc).isoformat(timespec='seconds')
    # 前回の結果を読み違えないよう、結果の欄をいったん閉じてから実行する。
    # 実行すると欄が開き直り、今回の結果だけが表示される
    closed = False
    if 'button "下部のパネルを閉じる"' in ab('snapshot', '-i'):
        ab('find', 'role', 'button', 'click', '--name', '下部のパネルを閉じる')
        time.sleep(0.5)
        closed = ev("document.querySelectorAll('%s').length===0" % SEL) is True
    ev(STAMP_JS)  # 念のため、残っている結果の中身も覚えておく
    ev(WATCH_JS)
    ab('find', 'role', 'button', 'click', '--name', 'クエリーを実行')
    t0 = clicked = time.time()
    retries = 0
    idle_since = None
    while True:
        time.sleep(1)
        if 'button "起動、アタッチ、実行"' in ab('snapshot', '-i'):  # ウェアハウスが停止していたときの確認画面
            ab('find', 'role', 'button', 'click', '--name', '起動、アタッチ、実行')
            print('  (停止中のウェアハウスを起動しました)')
            continue
        if idle():
            seen = ev('window.__bookRunSeen') is True
            idle_since = idle_since or time.time()
            # 結果欄の表示はボタンより遅れることがあるため、結果が現れるまで待つ。
            # 実行中の表示を一度も見ていないうちは読まない
            if seen and (ev(FRESH_JS) is True or time.time() - idle_since > 8):
                break
            # 結果のキャッシュで一瞬で終わると実行中の表示を見逃す。
            # 閉じた結果欄が開き直して表が出ていれば、今回の結果と判断する
            # （閉じた欄が開き直すとき前回の結果が一瞬描かれることがあるので、中身が変わったことも確かめる）
            if not seen and closed and time.time() - clicked > 3 and ev(FRESH_JS) is True:
                time.sleep(2)
                if ev(FRESH_JS) is True:
                    break
            if not seen and time.time() - clicked > 10:
                if retries >= 2:
                    raise RuntimeError('実行が始まりません')
                retries += 1  # 実行が始まっていないので押し直しても二重実行にはならない
                print('  (実行ボタンを押し直します)')
                ev(WATCH_JS)
                ab('find', 'role', 'button', 'click', '--name', 'クエリーを実行')
                clicked = time.time()
                idle_since = None
        else:
            idle_since = None
        if time.time() - t0 > max_wait:
            raise TimeoutError('クエリーが終わりません')
    # 実際に実行された本文が、この手順の SQL と同じかを確かめる。
    # 違えば、記録を残さずに止める（UPDATE などは、すでに実行されているので知らせる）
    ran = [text for kind, text in sent_commands() if kind == 'run']
    if not ran:
        raise RuntimeError('実行のリクエスト（runCmd）が見つかりません')
    wrong = [text for text in ran if squash(text) != squash(sql)]
    if wrong:
        raise RuntimeError('入力した SQL ではなく、別の本文が実行されました。'
                           '表の中身を確かめてください。実行された本文：\n' + wrong[0])
    time.sleep(1.5)
    first = ev(GRID_JS)
    # 描画の途中や、一瞬だけ前の結果が見えている状態を読まないよう、
    # 2 秒あけて同じ内容が 2 回続けて読めるまで待つ
    for _ in range(5):
        time.sleep(2)
        again = ev(GRID_JS)
        if again == first:
            break
        first = again
    m = re.search(r'(\d+)ページ中(\d+)ページ', first.get('nav') or '')
    if not m:
        return started, [first]
    total = int(m.group(1))
    for _ in range(total - 1):
        ab('click', '[data-testid="previous-result-page-button"]')
        time.sleep(0.5)
    pages = []
    for i in range(total):
        time.sleep(0.9)
        pages.append(ev(GRID_JS))
        if i < total - 1:
            ab('click', '[data-testid="next-result-page-button"]')
    return started, pages


def parse(path):
    steps, cur = [], None
    for line in Path(path).read_text().splitlines():
        m = re.match(r'--\s*@step\s+(\S+)\s*(.*)$', line)
        if m:
            title = m.group(2)
            cur = {'step': m.group(1), 'title': title.replace('@expect-error', '').strip(),
                   'expect_error': '@expect-error' in title, 'sql': ''}
            steps.append(cur)
        elif cur is not None:
            cur['sql'] += line + '\n'
    for s in steps:
        s['sql'] = s['sql'].strip() + '\n'
    return steps


def show(step, pages):
    print(f"=== step {step['step']} {step['title']}" + ('  [expect-error]' if step['expect_error'] else ''))
    for i, p in enumerate(pages, 1):
        print(f'  -- result {i}/{len(pages)}')
        if p.get('error'):
            print('  ERROR:', p['error'].splitlines()[0][:300])
        for r in (p.get('rows') or [])[:40]:
            print('  ' + ' | '.join(r))
        if p.get('text'):
            print('  TEXT:', p['text'].replace('\n', ' / ')[:300])


def main():
    path = Path(sys.argv[1]).resolve()
    only = sys.argv[2:] or None
    steps = parse(path)
    inside = path.is_relative_to(ROOT)
    # 本書の外の試し書き（下書きの確認用）は記録を残さない
    log_path = (ROOT / 'verification/logs' if inside else Path('/tmp')) / (path.parent.name + '-' + path.stem + '.json')
    log_path.parent.mkdir(parents=True, exist_ok=True)
    log = json.loads(log_path.read_text()) if log_path.exists() and only else {'file': str(path.relative_to(ROOT) if inside else path), 'steps': {}}
    ok = True
    for s in steps:
        if only and s['step'] not in only:
            continue
        started, pages = run(s['sql'])
        errored = any(p.get('error') for p in pages)
        passed = errored == s['expect_error']
        ok &= passed
        log['steps'][s['step']] = {**s, 'started_utc': started, 'pages': pages,
                                   'errored': errored, 'as_expected': passed}
        show(s, pages)
        if not passed:
            print('  !!! 予期しない結果です')
        log['updated_utc'] = datetime.now(timezone.utc).isoformat(timespec='seconds')
        log_path.write_text(json.dumps(log, ensure_ascii=False, indent=1) + '\n')  # 手順ごとに保存する
    log['updated_utc'] = datetime.now(timezone.utc).isoformat(timespec='seconds')
    log_path.write_text(json.dumps(log, ensure_ascii=False, indent=1) + '\n')
    print('log:', log_path, 'OK' if ok else 'MISMATCH')


if __name__ == '__main__':
    main()

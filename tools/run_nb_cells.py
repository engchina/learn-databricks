#!/usr/bin/env python3
"""本書のノートブックのセルを実際の Databricks ノートブックで実行し、結果を検証記録に残す。

制作用の補助スクリプトです。読者がこのスクリプトを使う必要はありません。
ログイン済みの Chrome で、対象のノートブックをあらかじめ開いておきます。
ブラウザー操作には agent-browser を使います。

    python tools/run_nb_cells.py notebooks/ch46.txt          # すべてのセル
    python tools/run_nb_cells.py notebooks/ch46.txt 2 3      # 指定したセルだけ

ファイルは次の形式でセルに分けます。番号は、ノートブックの上から何番目のセルかを表します。

    # @cell 1 店舗別の売上を求める
    %sql
    SELECT ...

@expect-error を付けたセルは、エラーになることを確かめます。
結果は verification/logs/nb-<ファイル名>.json に保存します。
"""
import json
import re
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from run_sql_steps import ROOT, ab, ev  # noqa: E402

CELLS = "document.querySelectorAll('[data-testid=\"notebook-cell-container\"]')"

STATE_JS = """(()=>{const c=%s[%%d];if(!c)return 'none';
 const b=c.querySelector('[data-testid^="notebook-cell-run-button"]:not([data-testid$="menu-trigger"])');
 return b?b.dataset.testid.replace('notebook-cell-run-button-',''):'unknown'})()""" % CELLS

OUT_JS = r"""(async()=>{const c=%s[%%d];const res={};
 if(c){c.scrollIntoView({block:'center'});await new Promise(r=>setTimeout(r,1200));}  // 画面の外の表は描かれないので、見える位置に出す
 const o=c&&c.querySelector('[data-testid="notebook-cell-output-container"]');
 if(!o){res.text='';return JSON.stringify(res);}
 const grid=o.querySelector('[data-testid="datagrid.grid.right"]');
 if(grid){
   let sc=grid;while(sc&&!(sc.scrollWidth>sc.clientWidth+5))sc=sc.parentElement;
   const rows={};
   const grab=()=>{for(const x of grid.querySelectorAll('[data-row][data-col]')){const r=+x.dataset.row,k=+x.dataset.col;(rows[r]=rows[r]||{})[k]=(x.querySelector('.dg--header-text')||x).innerText.trim();}};
   const wait=ms=>new Promise(r=>setTimeout(r,ms));
   if(sc){sc.scrollLeft=0;await wait(300);}
   grab();
   while(sc&&sc.scrollLeft+sc.clientWidth<sc.scrollWidth-2){sc.scrollLeft+=Math.floor(sc.clientWidth*0.8);await wait(400);grab();}
   if(sc){sc.scrollLeft=0;}
   res.rows=Object.keys(rows).map(Number).sort((a,b)=>a-b).map(r=>{const q=rows[r];return Object.keys(q).map(Number).sort((a,b)=>a-b).map(k=>q[k]);});
   const foot=o.querySelector('[data-testid="CommandResultFooterMessages"]');
   if(foot){const m=foot.parentElement.innerText.match(/(\d[\d,]*)行/);res.row_count=m?m[1]:null;}
 }
 const err=o.querySelector('.ansiout, pre, [class*="error"]');
 const txt=o.innerText;
 const failed=/最後の処理が失敗しました/.test(c.innerText);
 if((failed||/Error|エラー|Exception/.test(txt))&&!grid){res.error=txt.slice(0,3000);}
 if(!grid){res.text=txt.slice(0,8000);}
 return JSON.stringify(res);})()""" % CELLS


def set_cell(i, text):
    js = """(()=>{const c=%s[%d];if(!c)return 'nocell';
     const ed=monaco.editor.getEditors().find(e=>c.contains(e.getDomNode()));if(!ed)return 'noeditor';
     const m=ed.getModel();ed.focus();ed.executeEdits('book',[{range:m.getFullModelRange(),text:%s}]);ed.pushUndoStop();
     return m.getValue()})()""" % (CELLS, i, json.dumps(text))
    return ev(js)


def count_cells():
    return ev('%s.length' % CELLS)


def run_cell(i, max_wait=600):
    before = ev(STATE_JS % i)
    prev_out = ev("(()=>{const o=%s[%d].querySelector('[data-testid=\"notebook-cell-output-container\"]');return o?o.innerText:''})()" % (CELLS, i))
    ev("(()=>{const c=%s[%d];window.__nbSeen=false;clearInterval(window.__nbT);window.__nbT=setInterval(()=>{const b=c.querySelector('[data-testid^=\"notebook-cell-run-button\"]:not([data-testid$=\"menu-trigger\"])');if(b&&!/idle|success|error|fail/.test(b.dataset.testid))window.__nbSeen=true},50);return 1})()" % (CELLS, i))
    ev("(()=>{const c=%s[%d];const b=c.querySelector('[data-testid^=\"notebook-cell-run-button\"]:not([data-testid$=\"menu-trigger\"])');b.click();return 1})()" % (CELLS, i))
    started = datetime.now(timezone.utc).isoformat(timespec='seconds')
    t0 = time.time()
    while True:
        time.sleep(1.5)
        st = ev(STATE_JS % i)
        seen = ev('window.__nbSeen') is True
        if seen and re.search(r'idle|success|error|fail', str(st)):
            break
        if not seen and time.time() - t0 > 20:
            now_out = ev("(()=>{const o=%s[%d].querySelector('[data-testid=\"notebook-cell-output-container\"]');return o?o.innerText:''})()" % (CELLS, i))
            if now_out != prev_out:
                break
            raise RuntimeError(f'セル {i + 1} の実行が始まりません（状態: {before} → {st}）')
        if time.time() - t0 > max_wait:
            raise TimeoutError('セルの実行が終わりません')
    out = ev(OUT_JS % i)
    for _ in range(5):  # 描画が落ち着くまで待つ
        time.sleep(2)
        again = ev(OUT_JS % i)
        if again == out:
            break
        out = again
    out['state'] = ev(STATE_JS % i)
    for k in ('error', 'text'):  # セルの内部名にはノートブックの番号が含まれるので伏せる
        if out.get(k):
            out[k] = re.sub(r'command-\d+-\d+', 'command-…', out[k])
    return started, out


def parse(path):
    cells, cur = [], None
    for line in Path(path).read_text().splitlines():
        m = re.match(r'#\s*@cell\s+(\S+)\s*(.*)$', line)
        if m:
            title = m.group(2)
            cur = {'step': m.group(1), 'title': title.replace('@expect-error', '').strip(),
                   'expect_error': '@expect-error' in title, 'sql': ''}
            cells.append(cur)
        elif cur is not None:
            cur['sql'] += line + '\n'
    for c in cells:
        c['sql'] = c['sql'].strip() + '\n'
    return cells


def main():
    path = Path(sys.argv[1]).resolve()
    only = sys.argv[2:] or None
    cells = parse(path)
    log_path = ROOT / 'verification/logs' / ('nb-' + path.stem + '.json')
    log = json.loads(log_path.read_text()) if log_path.exists() and only else {'file': str(path.relative_to(ROOT)), 'steps': {}}
    ok = True
    for c in cells:
        if only and c['step'] not in only:
            continue
        i = int(c['step']) - 1
        if count_cells() <= i:
            raise RuntimeError(f'ノートブックにセル {i + 1} がありません。先に画面でセルを追加してください')
        shown = set_cell(i, c['sql'].rstrip('\n'))
        if not isinstance(shown, str) or shown.strip() != c['sql'].strip():
            raise RuntimeError(f'セル {i + 1} に書き込めません: {shown!r}')
        time.sleep(0.5)
        ab('press', 'Escape')
        started, out = run_cell(i)
        errored = bool(out.get('error'))
        passed = errored == c['expect_error']
        ok &= passed
        log['steps'][c['step']] = {**c, 'started_utc': started, 'pages': [out], 'errored': errored, 'as_expected': passed}
        print(f"=== cell {c['step']} {c['title']} [{out.get('state')}]")
        for r in (out.get('rows') or [])[:40]:
            print('  ' + ' | '.join(r))
        if out.get('text'):
            print('  TEXT:', out['text'].replace('\n', ' / ')[:400])
        if not passed:
            print('  !!! 予期しない結果です')
        log['updated_utc'] = datetime.now(timezone.utc).isoformat(timespec='seconds')
        log_path.write_text(json.dumps(log, ensure_ascii=False, indent=1) + '\n')
    print('log:', log_path, 'OK' if ok else 'MISMATCH')


if __name__ == '__main__':
    main()

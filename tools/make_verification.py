#!/usr/bin/env python3
"""章ごとの検証記録 verification/chNN.md と、その一覧 verification/README.md を作る。

材料は次の 3 つで、手で数字を書き写しません。

- verification/logs/*.json   … SQL エディタとノートブックで実行した記録（tools/run_sql_steps.py などが書く）
- verification/ui-notes.md   … SQL 以外の画面操作を、実機で行った日時と見た内容
- course/*/chNN.md           … 原稿（図の数、実行結果の欄、章末の練習の有無を数える）

    python tools/make_verification.py
"""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOGS = ROOT / 'verification' / 'logs'
KANJI_NUM = None
PARTS = {
    '01-start': '第1部　ワークスペースに慣れる',
    '02-sql': '第2部　SQL で日報を組み立てる',
    '03-delta': '第3部　Delta Lake で訂正を扱う',
    '04-govern': '第4部　カタログで管理し、実行を振り返る',
    '05-visualize': '第5部　可視化とノートブック',
    '06-lakeflow': '第6部　Lakeflow でパイプラインとジョブを組む',
}
# 本文で「試していない」「確かめられなかった」と正直に書いた箇所を拾う
UNVERIFIED = re.compile(r'(?:[^。\n]*。)?[^。\n]*(?:試していません|試していない|確かめられませんでした|確かめていません|確かめていない)[^。\n]*。?')
MARK = re.compile(r'<!-- result (\S+) (\S+)')


def load_logs():
    logs = {}
    for p in sorted(LOGS.glob('*.json')):
        logs[p.stem] = json.loads(p.read_text())
    return logs


def ui_sections():
    """ui-notes.md の見出し（第22章・第25章、第31章〜第35章 など）を章番号ごとに分ける。"""
    text = (ROOT / 'verification' / 'ui-notes.md').read_text()
    out = {}
    for m in re.finditer(r'^## (.+?)\n(.*?)(?=^## |\Z)', text, re.S | re.M):
        head, body = m.group(1), m.group(2).strip()
        nums = set()
        for a, b in re.findall(r'第(\d+)章〜第(\d+)章', head):
            nums.update(range(int(a), int(b) + 1))
        nums.update(int(n) for n in re.findall(r'第(\d+)章', head))
        for n in nums:
            out.setdefault(n, []).append((head, body))
    return out


def chapters():
    for p in sorted((ROOT / 'course').glob('*/ch*.md')):
        n = int(p.stem[2:])
        yield n, p


def step_rows(log, name):
    rows = []
    for k in sorted(log['steps'], key=lambda s: (len(s), s)):
        s = log['steps'][k]
        page = (s.get('pages') or [{}])[-1]
        if s.get('errored'):
            first = (page.get('error') or '').strip().split('\n')[0]
            got = 'エラー：' + first[:90]
        else:
            got = f"{page.get('row_count', '-')} 行" if page.get('rows') is not None else '結果あり'
        want = 'エラーになること' if s.get('expect_error') else '成功すること'
        ok = '✓' if s.get('as_expected') else '✗'
        when = (s.get('started_utc') or '')[:19].replace('T', ' ')
        title = s.get('title', '').replace('|', '\\|')
        rows.append(f"| {name} {k} | {title} | {want} | {got.replace('|', '/')} | {ok} | {when} |")
    return rows


def main():
    logs = load_logs()
    ui = ui_sections()
    summary = []
    for n, path in chapters():
        md = path.read_text()
        title = md.split('\n', 1)[0].lstrip('# ').strip()
        where = re.search(r'> \*\*入力する場所\*\*　([^｜\n]+)', md)
        where = where.group(1).strip() if where else ''
        figs = re.findall(r'^\s*\*図 (\d+-\d+)　', md, re.M)
        marks = MARK.findall(md)
        missing = [f'{lg} {st}' for lg, st in marks if lg not in logs or st not in logs[lg]['steps']]
        has_ex = '## 章末の練習' in md and '**解答**' in md and '**正解の確かめ方**' in md
        tag = f'ch{n:02d}'
        own = [k for k in logs if k.endswith('-' + tag) or k == f'ui-{tag}']
        used = sorted({lg for lg, _ in marks} | set(own))
        lines = [f'# 第{n}章の検証記録', '',
                 f'原稿：[{title}](../{path.relative_to(ROOT)})', '',
                 '- 検証した環境：Databricks Free Edition のワークスペース（表示言語は日本語）。サーバーレスの SQL ウェアハウスとサーバーレスのノートブック、パイプライン、ジョブを使用。',
                 f'- 入力する場所：{where}',
                 f'- 図：{len(figs)} 枚（' + ('、'.join('図 ' + f for f in figs) if figs else 'なし') + '）。すべて実機の画面を撮影し、メールアドレス、ID、パスをぼかしたもの。',
                 f'- 実行結果の欄：{len(marks)} か所。' + ('すべて下の記録から書き込んだ。' if not missing else '記録が見つからない欄：' + '、'.join(missing)),
                 f'- 章末の練習：' + ('解答、実行結果、正解の確かめ方あり。' if has_ex else 'なし'),
                 '']
        nsteps = 0
        if used:
            lines += ['## SQL とノートブックの実行記録', '',
                      '時刻は UTC（日本時間は 9 時間後）。「期待」はその手順で確かめたかったこと、「結果」は画面に表示された結果です。', '',
                      '| 手順 | 内容 | 期待 | 結果 | 一致 | 実行時刻 |', '|---|---|---|---|---|---|']
            for lg in used:
                if lg in logs:
                    rows = step_rows(logs[lg], lg)
                    nsteps += len(rows)
                    lines += rows
            lines += ['', '記録の原本：' + '、'.join(f'[{lg}.json](logs/{lg}.json)' for lg in used if lg in logs), '']
        if n in ui:
            lines += ['## 画面操作の記録', '', '[ui-notes.md](ui-notes.md) から、この章に関係する部分を写しています。時刻は日本時間です。', '']
            for head, body in ui[n]:
                lines += [f'### {head}', '', body, '']
        unv = [u.strip().lstrip('- ').strip() for u in UNVERIFIED.findall(md)]
        if unv:
            lines += ['## 本書で試していないこと', '', '原稿の中で、実機で試していない、または確かめられなかったと書いた箇所です。', '']
            lines += [f'- {u}' for u in unv] + ['']
        (ROOT / 'verification' / f'{tag}.md').write_text('\n'.join(lines).rstrip() + '\n')
        summary.append((n, path, title, len(figs), len(marks), len(missing), nsteps, n in ui, has_ex, len(unv)))

    head = ['# 検証記録', '',
            '本書の「実行結果」と図は、すべて Databricks Free Edition の実際のワークスペースで、2026 年 12 月 8 日に操作して得たものです。',
            'ローカルの Spark、ほかの環境の出力、公式ドキュメントの例を実行結果として載せたものはありません。', '',
            '- SQL エディタとノートブックの実行は、`tools/run_sql_steps.py` と `tools/run_nb_cells.py` がブラウザーを操作して実行し、画面に表示された結果を [logs](logs) に JSON で残しました。原稿の実行結果の欄は `tools/fill_results.py` がこの記録から書き込みます。',
            '- アップロード、ダイアログ、ダッシュボード、パイプライン、ジョブなど SQL 以外の操作は、[ui-notes.md](ui-notes.md) に日時と画面で確かめた内容を残しました。',
            '- エラーになることを確かめる手順は、エラーになったことを「一致」として記録しています。その後に必ず、表が変わっていないことなどを確かめる SQL を実行しています。',
            '- 図の中のメールアドレス、ワークスペースのホスト名、パイプライン・ジョブ・ラン・タスクの ID、所有者・実行者、フォルダのパスはぼかしています。', '',
            '## 章ごとの記録', '',
            '| 章 | 題 | 図 | 実行結果の欄 | 記録した手順 | 画面操作の記録 | 章末の練習 | 試していないこと |',
            '|---|---|---|---|---|---|---|---|']
    part = None
    for n, path, title, nf, nm, miss, ns, has_ui, has_ex, nu in summary:
        p = path.parent.name
        if p != part:
            part = p
            head.append(f'| **{PARTS.get(p, p)}** | | | | | | | |')
        res = f'{nm}' + (f'（不足 {miss}）' if miss else '')
        head.append(f'| [第{n}章](ch{n:02d}.md) | {title.split("　", 1)[-1]} | {nf} | {res} | {ns} | {"あり" if has_ui else "-"} | {"✓" if has_ex else "✗"} | {nu or "-"} |')
    tf = sum(s[3] for s in summary)
    tm = sum(s[4] for s in summary)
    tmiss = sum(s[5] for s in summary)
    ts = sum(s[6] for s in summary)
    tex = sum(1 for s in summary if s[8])
    head += ['', f'合計：{len(summary)} 章、図 {tf} 枚、実行結果の欄 {tm} か所（記録のない欄 {tmiss}）、記録した手順 {ts}、章末の練習のある章 {tex}。', '',
             '## Free Edition で確かめた制限と、本書での扱い', '',
             '- SQL ウェアハウスは Serverless Starter Warehouse の 1 台だけで、新しく作るボタンは無効でした（第 2 章）。',
             '- 第 5 章と第 21 章のアップロードは、実機の「このボリュームにアップロード」の画面で行いました。検証に使った Chrome では、拡張機能が自動操作によるファイルの指定を受け付けなかったため、ファイルの選択だけは Windows のファイル選択画面から手で行いました。第 51 章以降の受信箱の原票は、だれが試しても同じ中身になるように、ノートブックの `dbutils.fs.put` で書き出しています。',
             '- アラート（第 45 章）は、仕組みを確かめた後にスケジュールを一時停止しました。ジョブ、ダッシュボードにはスケジュールを付けていません。メールの通知は設定していません。',
             '- ジョブの「パフォーマンスを最適化」は、最初のタスクを保存したときに自動でオンになりました（第 57 章）。検算のタスクには、設定していない「再試行」が表示され、失敗したときに自動で 2 回試行されました。これはサーバーレスの自動最適化（最大3回の再試行を含む）による再試行で、この印を外すと 1 回で止まることを、第 60 章の後に確かめました（第 58 章）。',
             '']
    (ROOT / 'verification' / 'README.md').write_text('\n'.join(head))
    print(f'{len(summary)} chapters, figs {tf}, result marks {tm}, missing {tmiss}, steps {ts}, exercises {tex}')


if __name__ == '__main__':
    main()

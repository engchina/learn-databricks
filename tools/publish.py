"""Markdown 原稿と実機の図版を組み合わせて B5 判の PDF を作る。

    python tools/publish.py

必要なもの: Python パッケージ markdown と playwright、Chromium、Noto Sans/Serif CJK JP フォント。
生成物: book/learn-databricks-ja.pdf
"""
import html
import os
import re
from pathlib import Path

import markdown
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
BOOK = ROOT / "book"
PARTS = ["ワークスペースに慣れる", "SQL で日報を組み立てる", "Delta Lake で訂正を扱う",
         "カタログで管理し、実行を振り返る", "可視化とノートブック", "Lakeflow でパイプラインとジョブを組む"]
TITLE = "書店の日報で学ぶ Databricks Free Edition"


def render(text):
    return markdown.markdown(text, extensions=["fenced_code", "tables"])


def sheet(body, header, chapter="", style="", anchor=""):
    return (f'<section class="sheet {style}" data-chapter="{chapter}" id="{anchor}">'
            f'<div class="running">{header}</div><main>{body}</main>'
            f'<footer><span>{TITLE}</span><b></b></footer></section>')


def chapter_files():
    return sorted((ROOT / "course").glob("0*/ch*.md"))


def manuscript():
    sheets = ['<section class="sheet cover"><span>Databricks Free Edition　／　日本語ハンズオン</span>'
              '<div class="rule"></div><h1>書店の日報で学ぶ<br>Databricks</h1>'
              '<p>SQL エディタから Lakeflow のジョブまで</p>'
              '<div class="imprint">神田店と上野店の注文で学ぶ　全 60 章<br>実機の Free Edition で全手順を検証</div></section>']
    readme = (ROOT / "README.md").read_text()
    intro = readme.split("### 本書の使い方")[1].split("### 第1部")[0]
    sheets.append(sheet("<h1>本書の使い方</h1>" + render(intro), "はじめに"))
    chapters = chapter_files()
    titles = [p.read_text().splitlines()[0].split("　", 1)[1] for p in chapters]
    for part, name in enumerate(PARTS):
        toc = f'<div class="eyebrow">目次　／　第 {part + 1} 部</div><h1>{name}</h1>'
        for i in range(part * 10, min(part * 10 + 10, len(chapters))):
            toc += (f'<a href="#ch{i+1}"><b>{i+1:02}</b><span>{html.escape(titles[i])}</span>'
                    '<small></small></a>')
        sheets.append(sheet(toc, "目次", style="toc"))
    for n, path in enumerate(chapters, 1):
        text = path.read_text()
        text = re.split(r"^> .*?\n\n", text, maxsplit=1, flags=re.M)[1]
        text = re.sub(r"<!-- /?result[^>]*-->\n?", "", text)
        text = re.sub(r"<!-- nav -->.*?<!-- /nav -->\n?", "", text, flags=re.S)  # 前後の章へのリンクは PDF では使わない
        text = text.replace("../images/", (ROOT / "course/images").as_uri() + "/")
        # 原稿内の相対リンクは PDF では使えないので文字だけ残す
        text = re.sub(r"\[([^\]]+)\]\((?!file:)[^)]*\.(?:md|sql|py|csv)\)", r"\1", text)
        sections = re.split(r"\n(?=## )", text.strip())
        header = f"第 {n} 章　{titles[n-1]}"
        first = (f'<div class="eyebrow">第 {(n-1)//10 + 1} 部　{PARTS[(n-1)//10]}　／　第 {n} 章</div>'
                 f'<h1>{titles[n-1]}</h1>')
        for j, section in enumerate(sections):
            body = (first if j == 0 else "") + render(section)
            sheets.append(sheet(body, header, str(n), anchor=f"ch{n}" if j == 0 else ""))
    appendix = BOOK / "appendix.md"
    if appendix.exists():
        for section in re.split(r"^## ", appendix.read_text(), flags=re.M)[1:]:
            title, content = section.split("\n", 1)
            sheets.append(sheet(f'<div class="eyebrow">付録</div><h1>{title}</h1>' + render(content),
                                "付録", chapter="appendix"))
    return "".join(sheets)


LAYOUT_JS = """async () => {
  function fits(p) {
    return p.querySelector('main').getBoundingClientRect().bottom + 10 <
           p.querySelector('footer').getBoundingClientRect().top;
  }
  // 一つの節がページに収まらなければ、段落単位で次のページへ送る。図と図注は離さない
  for (const p of [...document.querySelectorAll('.sheet[data-chapter]')]) {
    if (fits(p)) continue;
    const blocks = [...p.querySelector('main').children];
    const insertBefore = p.nextSibling;
    p.querySelector('main').replaceChildren();
    let current = p;
    for (let i = 0; i < blocks.length; i++) {
      const group = document.createElement('div');
      group.append(blocks[i]);
      if (blocks[i].querySelector && blocks[i].querySelector('img') && blocks[i+1]?.querySelector?.('em')) group.append(blocks[++i]);
      // 見出しだけがページの最後に残らないよう、次の要素と組にする
      if (/^H[23]$/.test(blocks[i].tagName) && blocks[i+1]) group.append(blocks[++i]);
      current.querySelector('main').append(group);
      if (!fits(current)) {
        group.remove();
        const extra = p.cloneNode(true);
        extra.removeAttribute('id');
        extra.querySelector('main').replaceChildren(group);
        p.parentNode.insertBefore(extra, insertBefore);
        current = extra;
      }
    }
  }
  // 同じ章の短いページは前のページに詰める
  for (const p of [...document.querySelectorAll('.sheet[data-chapter]')]) {
    if (!p.isConnected || !p.dataset.chapter) continue;
    let next = p.nextElementSibling;
    while (next && next.dataset.chapter === p.dataset.chapter) {
      const content = next.querySelector('main');
      const group = document.createElement('div');
      group.append(...content.children);
      p.querySelector('main').append(group);
      if (!fits(p)) { content.append(...group.children); group.remove(); break; }
      next.remove();
      next = p.nextElementSibling;
    }
  }
  await Promise.all([...document.images].map(im => im.decode()));
  const pages = [...document.querySelectorAll('.sheet')];
  const problems = [];
  for (const [i, p] of pages.entries()) {
    if (!p.querySelector('footer')) continue;
    if (!fits(p)) problems.push('ページの高さを超えています: ' + (i+1) + ' ' + p.innerText.slice(0,65));
    if ([...p.querySelectorAll('img')].some(im => !im.naturalWidth)) problems.push('図版がありません: ' + (i+1));
    for (const pre of p.querySelectorAll('pre')) if (pre.scrollWidth > pre.clientWidth + 1) problems.push('コードがはみ出しています: ' + (i+1));
    for (const t of p.querySelectorAll('table')) if (t.getBoundingClientRect().right > p.querySelector('main').getBoundingClientRect().right + 1) problems.push('表がはみ出しています: ' + (i+1));
    p.querySelector('footer b').textContent = i+1;
  }
  for (const link of document.querySelectorAll('.toc a')) {
    link.querySelector('small').textContent = pages.indexOf(document.querySelector(link.hash))+1;
  }
  return problems;
}"""


def main():
    out = ROOT / ".build"
    out.mkdir(exist_ok=True)
    proof = out / "proof.html"
    proof.write_text('<!doctype html><html lang="ja"><meta charset="utf-8">'
                     f'<title>{TITLE}</title>'
                     + '<style>' + (BOOK / "print.css").read_text() + '</style>' + manuscript())
    with sync_playwright() as api:
        browser = api.chromium.launch(executable_path=os.environ.get("BOOK_CHROMIUM"))
        page = browser.new_page()
        page.goto(proof.as_uri())
        page.evaluate("document.fonts.ready")
        problems = page.evaluate(LAYOUT_JS)
        if problems:
            raise SystemExit("\n".join(problems))
        page.pdf(path=BOOK / "learn-databricks-ja.pdf", print_background=True,
                 prefer_css_page_size=True, outline=True, tagged=True)
        browser.close()


if __name__ == "__main__":
    main()

"""日本語原稿を B5 判の校正用 PDF にまとめる。"""
import os
from pathlib import Path
import markdown
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[1]
css = (root / 'book/print.css').read_text()
pages = ['<section class="sheet cover"><span>Databricks Free Edition</span><h1>書店の日報で学ぶ<br>Databricks</h1><p>日本語ハンズオン　全 30 章</p><div class="imprint">初校　実機検証・図版収録前</div></section>']
for number, path in enumerate(sorted((root/'course').glob('ch*.md')), 1):
    body = markdown.markdown(path.read_text(), extensions=['fenced_code','tables'])
    pages.append(f'<section class="sheet"><div class="running">書店の日報で学ぶ Databricks Free Edition</div><main>{body}</main><footer><span>初校　実機検証前</span><b>{number+1}</b></footer></section>')
with sync_playwright() as api:
    browser = api.chromium.launch(executable_path=os.environ.get('BOOK_CHROMIUM'))
    page = browser.new_page()
    page.set_content('<html lang="ja"><meta charset="utf-8"><title>書店の日報で学ぶ Databricks　初校</title><style>'+css+'</style>'+''.join(pages))
    page.evaluate('document.fonts.ready')
    overflow = page.evaluate("Array.from(document.querySelectorAll('main')).filter(m=>m.getBoundingClientRect().bottom >= m.nextElementSibling.getBoundingClientRect().top).map(m=>m.querySelector('h1').textContent)")
    if overflow:
        raise ValueError(overflow)
    page.pdf(path=root/'book/learn-databricks-ja-draft.pdf',prefer_css_page_size=True,print_background=True,outline=True,tagged=True)
    browser.close()

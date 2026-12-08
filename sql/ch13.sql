-- @step 1 書籍ごとの販売冊数を、売れていない書籍も含めて数える
SELECT b.book, b.title, coalesce(sum(o.qty), 0) AS books
FROM workspace.bookshop.books AS b
LEFT JOIN workspace.bookshop.orders AS o
  ON b.book = o.book
GROUP BY b.book, b.title
ORDER BY b.book;
-- @step 2 マスターにない書籍の注文を探す
SELECT o.*
FROM workspace.bookshop.orders AS o
LEFT ANTI JOIN workspace.bookshop.books AS b
  ON o.book = b.book;
-- @step 3 届いたばかりの伝票を同じ方法で調べる
WITH incoming AS (
  SELECT *
  FROM VALUES
    (107, DATE'2026-04-03', 'Kanda', 'A', 1, 1200),
    (108, DATE'2026-04-03', 'Ueno', 'E', 1, 900)
    AS t(id, day, shop, book, qty, price)
)
SELECT i.*
FROM incoming AS i
LEFT ANTI JOIN workspace.bookshop.books AS b
  ON i.book = b.book;

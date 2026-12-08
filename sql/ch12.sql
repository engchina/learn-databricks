-- @step 1 書籍マスターのテーブルを作る
CREATE OR REPLACE TABLE workspace.bookshop.books (
  book STRING NOT NULL COMMENT '書籍コード',
  title STRING COMMENT '書名',
  list_price INT COMMENT '定価（円）'
)
COMMENT '書籍マスター';
-- @step 2 書籍マスターに 4 冊を登録する
INSERT INTO workspace.bookshop.books VALUES
  ('A', 'はじめての統計', 1200),
  ('B', '神田古書街めぐり', 800),
  ('C', 'データで読む東京', 1500),
  ('D', '上野の美術館案内', 2000);
-- @step 3 書籍マスターを確かめる
SELECT * FROM workspace.bookshop.books ORDER BY book;
-- @step 4 注文に書名を結び付ける
SELECT o.id, o.shop, o.book, b.title, o.qty, o.qty * o.price AS amount
FROM workspace.bookshop.orders AS o
JOIN workspace.bookshop.books AS b
  ON o.book = b.book
ORDER BY o.id;
-- @step 5 結んだ後も件数と合計が変わらないことを確かめる
SELECT count(*) AS orders, sum(o.qty * o.price) AS yen
FROM workspace.bookshop.orders AS o
JOIN workspace.bookshop.books AS b
  ON o.book = b.book;

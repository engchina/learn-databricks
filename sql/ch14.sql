-- @step 1 明細のビューを作る
CREATE OR REPLACE VIEW workspace.bookshop.order_lines
COMMENT '注文に書名と明細金額を付けた明細'
AS
SELECT o.id, o.day, o.shop, o.book, b.title, o.qty, o.price,
       o.qty * o.price AS amount
FROM workspace.bookshop.orders AS o
JOIN workspace.bookshop.books AS b
  ON o.book = b.book;
-- @step 2 ビューを表と同じように読む
SELECT * FROM workspace.bookshop.order_lines ORDER BY id;
-- @step 3 ビューの amount 列で店舗別に集計する
SELECT shop, sum(amount) AS yen
FROM workspace.bookshop.order_lines
GROUP BY shop
ORDER BY shop;
-- @step 4 スキーマにあるビューを一覧する
SHOW VIEWS IN workspace.bookshop;

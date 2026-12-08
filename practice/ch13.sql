-- @step 1 注文の単価がマスターの定価と食い違う件数
SELECT count(*) AS mismatched
FROM workspace.bookshop.orders AS o
JOIN workspace.bookshop.books AS b
  ON o.book = b.book
WHERE o.price <> b.list_price;

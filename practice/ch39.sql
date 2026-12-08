-- @step 1 結合を含む実行計画
EXPLAIN
SELECT b.title, sum(o.qty) AS books
FROM workspace.bookshop.orders_fixed AS o
JOIN workspace.bookshop.books AS b
  ON o.book = b.book
GROUP BY b.title;

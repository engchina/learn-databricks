-- @step 1 書名ごとの冊数と金額
SELECT b.title, sum(o.qty) AS books, sum(o.qty * o.price) AS yen
FROM workspace.bookshop.orders AS o
JOIN workspace.bookshop.books AS b
  ON o.book = b.book
GROUP BY b.title
ORDER BY yen DESC;

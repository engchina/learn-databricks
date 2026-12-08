-- @step 1 書籍ごとに店舗別の冊数を並べる
SELECT *
FROM (
  SELECT book, shop, qty
  FROM workspace.bookshop.orders
)
PIVOT (
  sum(qty) FOR shop IN ('Kanda' AS kanda, 'Ueno' AS ueno)
)
ORDER BY book;

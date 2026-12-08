-- @step 1 PIVOT で店舗を列に並べる
SELECT *
FROM (
  SELECT day, shop, qty * price AS amount
  FROM workspace.bookshop.orders
)
PIVOT (
  sum(amount) FOR shop IN ('Kanda' AS kanda, 'Ueno' AS ueno)
)
ORDER BY day;
-- @step 2 条件付きの集計で同じ表を作り、合計の列と行を付ける
SELECT coalesce(CAST(day AS STRING), '合計') AS day,
       sum(CASE WHEN shop = 'Kanda' THEN qty * price END) AS kanda,
       sum(CASE WHEN shop = 'Ueno' THEN qty * price END) AS ueno,
       sum(qty * price) AS total
FROM workspace.bookshop.orders
GROUP BY ROLLUP(day)
ORDER BY day = '合計', day;

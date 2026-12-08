-- @step 1 前の営業日からの売上の増減
WITH daily AS (
  SELECT day, sum(qty * price) AS yen
  FROM workspace.bookshop.orders
  GROUP BY day
)
SELECT day, yen,
       yen - lag(yen) OVER (ORDER BY day) AS change_yen
FROM daily
ORDER BY day;

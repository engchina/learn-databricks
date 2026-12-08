-- @step 1 売上が 3,500 円以上の営業日
WITH daily AS (
  SELECT day, sum(qty * price) AS yen
  FROM workspace.bookshop.orders
  GROUP BY day
)
SELECT day, yen
FROM daily
WHERE yen >= 3500
ORDER BY day;

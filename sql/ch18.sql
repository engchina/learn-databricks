-- @step 1 営業日ごとの売上と累計
WITH daily AS (
  SELECT day, sum(qty * price) AS yen
  FROM workspace.bookshop.orders
  GROUP BY day
)
SELECT day, yen,
       sum(yen) OVER (ORDER BY day) AS running_yen
FROM daily
ORDER BY day;
-- @step 2 店舗ごとに分けた累計
WITH daily AS (
  SELECT shop, day, sum(qty * price) AS yen
  FROM workspace.bookshop.orders
  GROUP BY shop, day
)
SELECT shop, day, yen,
       sum(yen) OVER (PARTITION BY shop ORDER BY day) AS running_yen
FROM daily
ORDER BY shop, day;
-- @step 3 店舗の中で明細金額の順位を付ける
SELECT shop, id, qty * price AS amount,
       rank() OVER (PARTITION BY shop ORDER BY qty * price DESC) AS rank_in_shop
FROM workspace.bookshop.orders
ORDER BY shop, rank_in_shop, id;

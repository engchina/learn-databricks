-- @step 1 明細から営業日・店舗ごとの売上を二段階で作る
WITH lines AS (
  SELECT day, shop, qty * price AS amount
  FROM workspace.bookshop.orders
),
daily AS (
  SELECT day, shop, sum(amount) AS yen
  FROM lines
  GROUP BY day, shop
)
SELECT *
FROM daily
ORDER BY day, shop;
-- @step 2 店舗別の売上と全店に占める割合を三段階で求める
WITH lines AS (
  SELECT shop, qty * price AS amount
  FROM workspace.bookshop.orders
),
by_shop AS (
  SELECT shop, sum(amount) AS yen
  FROM lines
  GROUP BY shop
),
total AS (
  SELECT sum(yen) AS total_yen
  FROM by_shop
)
SELECT shop, yen, round(yen * 100.0 / total_yen, 1) AS share_pct
FROM by_shop
CROSS JOIN total
ORDER BY shop;

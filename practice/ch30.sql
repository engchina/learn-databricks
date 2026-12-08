-- @step 1 店舗ごとに二つの表の小計を突き合わせる
WITH a AS (
  SELECT shop, sum(qty * price) AS latest_yen
  FROM workspace.bookshop.orders_latest
  GROUP BY shop
),
b AS (
  SELECT shop, sum(qty * price) AS fixed_yen
  FROM workspace.bookshop.orders_fixed
  GROUP BY shop
)
SELECT a.shop, a.latest_yen, b.fixed_yen, a.latest_yen = b.fixed_yen AS matched
FROM a
JOIN b ON a.shop = b.shop
ORDER BY a.shop;

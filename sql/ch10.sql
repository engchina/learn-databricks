-- @step 1 店舗ごとに件数と小計を求める
SELECT shop, count(*) AS orders, sum(qty * price) AS subtotal
FROM workspace.bookshop.orders
GROUP BY shop
ORDER BY shop;
-- @step 2 小計の下に全店の合計行を付ける
SELECT coalesce(shop, '全店') AS shop,
       count(*) AS orders,
       sum(qty * price) AS yen
FROM workspace.bookshop.orders
GROUP BY ROLLUP(shop)
ORDER BY shop = '全店', shop;
-- @step 3 小計の合計と全店合計を突き合わせる
WITH by_shop AS (
  SELECT shop, sum(qty * price) AS subtotal
  FROM workspace.bookshop.orders
  GROUP BY shop
)
SELECT
  (SELECT sum(subtotal) FROM by_shop) AS sum_of_subtotals,
  (SELECT sum(qty * price) FROM workspace.bookshop.orders) AS grand_total,
  (SELECT sum(subtotal) FROM by_shop) = (SELECT sum(qty * price) FROM workspace.bookshop.orders) AS matched;

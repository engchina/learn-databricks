-- @step 1 orders_raw の件数と売上の合計を、店舗ごとに求める
SELECT shop, count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop_flow.orders_raw
GROUP BY shop
ORDER BY shop;

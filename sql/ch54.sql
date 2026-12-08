-- @step 1 原票の表と、帳簿に入れた表の行数を比べる
SELECT 'orders_raw' AS table_name, count(*) AS rows_in FROM workspace.bookshop_flow.orders_raw
UNION ALL
SELECT 'orders_clean', count(*) FROM workspace.bookshop_flow.orders_clean;
-- @step 2 店舗ごとの売上が変わっていないことを確かめる
SELECT * FROM workspace.bookshop_flow.shop_sales ORDER BY shop;
-- @step 3 エクスペクテーションを通す前の orders_raw で、店舗ごとに数える
SELECT shop, count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop_flow.orders_raw
GROUP BY shop
ORDER BY shop;

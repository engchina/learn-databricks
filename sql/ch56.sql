-- @step 1 帳簿と日報の検算（件数、合計、店舗ごと）
SELECT 'orders_current' AS what, count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop_flow.orders_current
UNION ALL
SELECT concat('shop_sales ', shop), orders, yen
FROM workspace.bookshop_flow.shop_sales;
-- @step 2 orders_raw の書き込みの履歴（新しい順に 5 件）
SELECT version, timestamp, operation, operationMetrics['numOutputRows'] AS output_rows
FROM (DESCRIBE HISTORY workspace.bookshop_flow.orders_raw)
ORDER BY version DESC
LIMIT 5;
-- @step 3 完全に更新した後の検算（手順 1 と同じ SQL）
SELECT 'orders_current' AS what, count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop_flow.orders_current
UNION ALL
SELECT concat('shop_sales ', shop), orders, yen
FROM workspace.bookshop_flow.shop_sales;
-- @step 4 完全に更新した後の orders_raw の履歴（手順 2 と同じ SQL）
SELECT version, timestamp, operation, operationMetrics['numOutputRows'] AS output_rows
FROM (DESCRIBE HISTORY workspace.bookshop_flow.orders_raw)
ORDER BY version DESC
LIMIT 5;

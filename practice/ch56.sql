-- @step 1 フルリフレッシュの後の、各表の行数
SELECT 'orders_raw' AS table_name, count(*) AS rows_in FROM workspace.bookshop_flow.orders_raw
UNION ALL SELECT 'orders_clean', count(*) FROM workspace.bookshop_flow.orders_clean
UNION ALL SELECT 'orders_current', count(*) FROM workspace.bookshop_flow.orders_current
ORDER BY rows_in DESC;

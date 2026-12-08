-- @step sql-ch51:3 第51章の状態（orders_raw 版 2）
SELECT * FROM workspace.bookshop_flow.orders_raw VERSION AS OF 2 ORDER BY id;
-- @step practice-ch51:1 第51章の状態（版 2）
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop_flow.orders_raw VERSION AS OF 2;
-- @step sql-ch52:1 第52章の状態（版 4）
SELECT source_file, count(*) AS rows_in, sum(qty * price) AS yen
FROM workspace.bookshop_flow.orders_raw VERSION AS OF 4
GROUP BY source_file
ORDER BY source_file;
-- @step practice-ch52:1 第52章の状態（版 4）
SELECT shop, count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop_flow.orders_raw VERSION AS OF 4
GROUP BY shop
ORDER BY shop;
-- @step sql-ch54:1 第54章の状態（orders_raw 版 5、orders_clean 版 2）
SELECT 'orders_raw' AS table_name, count(*) AS rows_in FROM workspace.bookshop_flow.orders_raw VERSION AS OF 5
UNION ALL
SELECT 'orders_clean', count(*) FROM workspace.bookshop_flow.orders_clean VERSION AS OF 2;
-- @step sql-ch54:3 第54章の状態（orders_raw 版 5）
SELECT shop, count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop_flow.orders_raw VERSION AS OF 5
GROUP BY shop
ORDER BY shop;

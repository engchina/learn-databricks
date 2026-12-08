-- @step sql-ch53:1 第53章の shop_sales の定義を、orders_raw 版 4 に当てる
SELECT shop, count(*) AS orders, sum(qty * price) AS yen FROM workspace.bookshop_flow.orders_raw VERSION AS OF 4 GROUP BY shop ORDER BY shop;
-- @step practice-ch53:1 第53章の day_sales の定義を、orders_raw 版 4 に当てる
SELECT day, count(*) AS orders, sum(qty * price) AS yen FROM workspace.bookshop_flow.orders_raw VERSION AS OF 4 GROUP BY day ORDER BY day;
-- @step sql-ch54:2 第54章の shop_sales の定義を、orders_clean 版 2 に当てる
SELECT shop, count(*) AS orders, sum(qty * price) AS yen FROM workspace.bookshop_flow.orders_clean VERSION AS OF 2 GROUP BY shop ORDER BY shop;

-- @step 1 ジョブを 2 回実行した後の検算
SELECT 'orders_current' AS what, count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop_flow.orders_current
UNION ALL
SELECT concat('shop_sales ', shop), orders, yen
FROM workspace.bookshop_flow.shop_sales;

-- @step 1 上野店だけの売上と件数
SELECT sum(qty * price) AS amount, count(*) AS orders
FROM workspace.bookshop.orders_fixed
WHERE shop = 'Ueno';

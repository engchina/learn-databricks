-- @step 1 1,500 円以上の注文の件数を数える
SELECT count(*) AS orders_1500
FROM workspace.bookshop.orders
WHERE qty * price >= 1500;

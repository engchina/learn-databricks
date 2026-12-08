-- @step 1 カウンター「注文の件数」の数字を SQL で確かめる
SELECT count(*) AS orders
FROM workspace.bookshop.orders_fixed;

-- @step 1 orders_clean には、注文 102 の 2 つの版が残っている
SELECT id, qty, price, rev, source_file
FROM workspace.bookshop_flow.orders_clean
WHERE id = 102
ORDER BY rev;
-- @step 2 orders_current は、注文ごとに最新の版だけ
SELECT id, day, shop, book, qty, price, rev, source_file
FROM workspace.bookshop_flow.orders_current
ORDER BY id;
-- @step 3 店舗ごとの売上
SELECT * FROM workspace.bookshop_flow.shop_sales ORDER BY shop;
-- @step 4 件数と合計の検算
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop_flow.orders_current;
-- @step 5 よくある間違い：orders_clean のまま合計すると、注文 102 を二重に数える
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop_flow.orders_clean;

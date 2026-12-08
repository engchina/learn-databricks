-- @step 1 上野店の帳簿（orders_current）の明細と合計
SELECT id, day, book, qty, price, qty * price AS yen
FROM workspace.bookshop_flow.orders_current
WHERE shop = 'Ueno'
ORDER BY id;
-- @step 2 上野店の帳簿の合計
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop_flow.orders_current
WHERE shop = 'Ueno';

-- @step 1 上野店の店長から、4,500 円という閉店報告が届いた
UPDATE workspace.bookshop_flow.closing SET yen = 4500 WHERE shop = 'Ueno';
-- @step 2 閉店報告を読む
SELECT * FROM workspace.bookshop_flow.closing ORDER BY shop;
-- @step 3 上野店の原票を、届いたままの orders_raw から版ごとに並べる
SELECT id, day, book, qty, price, qty * price AS yen, rev, source_file
FROM workspace.bookshop_flow.orders_raw
WHERE shop = 'Ueno'
ORDER BY id, rev;

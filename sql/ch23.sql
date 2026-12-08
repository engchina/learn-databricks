-- @step 1 orders を丸ごと複製して作業用のテーブルを作る
CREATE OR REPLACE TABLE workspace.bookshop.orders_work
DEEP CLONE workspace.bookshop.orders;
-- @step 2 作業用のテーブルの件数と合計を確かめる
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders_work;
-- @step 3 注文 102 の冊数を 2 に直す
UPDATE workspace.bookshop.orders_work
SET qty = 2
WHERE id = 102;
-- @step 4 直した行を確かめる
SELECT id, shop, qty, price, qty * price AS amount
FROM workspace.bookshop.orders_work
WHERE id = 102;
-- @step 5 店舗別と全店の売上を確かめる
SELECT coalesce(shop, '全店') AS shop, count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders_work
GROUP BY ROLLUP(shop)
ORDER BY shop = '全店', shop;
-- @step 6 元の orders が変わっていないことを確かめる
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders;

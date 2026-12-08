-- @step 1 ダッシュボードのデータセット「訂正後の注文」の SQL
SELECT id, day, shop, book, qty, price, qty * price AS amount
FROM workspace.bookshop.orders_fixed;
-- @step 2 カウンターとグラフの数字を SQL で確かめる
SELECT coalesce(shop, '全店') AS shop, sum(qty * price) AS amount
FROM workspace.bookshop.orders_fixed
GROUP BY ROLLUP(shop)
ORDER BY shop = '全店', shop;

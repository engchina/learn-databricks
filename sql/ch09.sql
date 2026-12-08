-- @step 1 注文ごとの明細金額を求める
SELECT id, day, shop, book, qty, price, qty * price AS amount
FROM workspace.bookshop.orders
ORDER BY id;
-- @step 2 金額の大きい順に上位 3 件を読む
SELECT id, shop, qty * price AS amount
FROM workspace.bookshop.orders
ORDER BY amount DESC, id
LIMIT 3;
-- @step 3 2,000 円以上の注文だけを選ぶ
SELECT id, shop, qty * price AS amount
FROM workspace.bookshop.orders
WHERE qty * price >= 2000
ORDER BY id;

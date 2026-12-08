-- @step 1 一つの営業日の注文を選ぶ
SELECT id, day, shop, book, qty, price
FROM workspace.bookshop.orders
WHERE day = DATE'2026-04-02'
ORDER BY id;
-- @step 2 営業日の範囲で選ぶ
SELECT id, day, shop, qty * price AS amount
FROM workspace.bookshop.orders
WHERE day BETWEEN DATE'2026-04-02' AND DATE'2026-04-03'
ORDER BY id;
-- @step 3 営業日ごとに件数と売上を求める
SELECT day, count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders
GROUP BY day
ORDER BY day;

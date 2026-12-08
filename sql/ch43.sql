-- @step 1 4 月 2 日から 4 月 3 日までの全店の売上と件数
SELECT sum(qty * price) AS amount, count(*) AS orders
FROM workspace.bookshop.orders_fixed
WHERE day BETWEEN DATE'2026-04-02' AND DATE'2026-04-03';
-- @step 2 同じ期間の店舗別の売上
SELECT shop, sum(qty * price) AS amount
FROM workspace.bookshop.orders_fixed
WHERE day BETWEEN DATE'2026-04-02' AND DATE'2026-04-03'
GROUP BY shop
ORDER BY shop;

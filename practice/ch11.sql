-- @step 1 4月1日から2日までの上野店の売上
SELECT sum(qty * price) AS ueno_yen
FROM workspace.bookshop.orders
WHERE shop = 'Ueno'
  AND day BETWEEN DATE'2026-04-01' AND DATE'2026-04-02';
-- @step 2 日付を斜線で書いた場合 @expect-error
SELECT sum(qty * price) AS ueno_yen
FROM workspace.bookshop.orders
WHERE shop = 'Ueno'
  AND day BETWEEN '2026/04/01' AND '2026/04/02';

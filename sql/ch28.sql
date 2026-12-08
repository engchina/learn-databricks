-- @step 1 4月3日の伝票を誤ってもう一度取り込む
INSERT INTO workspace.bookshop.orders_work
SELECT * FROM workspace.bookshop.orders_work
WHERE day = DATE'2026-04-03';
-- @step 2 件数と合計を確かめる
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders_work;
-- @step 3 同じ注文番号が複数ある伝票を探す
SELECT id, count(*) AS copies
FROM workspace.bookshop.orders_work
GROUP BY id
HAVING count(*) > 1
ORDER BY id;
-- @step 4 重複を取り除いて書き直す
INSERT OVERWRITE workspace.bookshop.orders_work
SELECT DISTINCT * FROM workspace.bookshop.orders_work;
-- @step 5 取り除いた後の件数と合計
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders_work;
-- @step 6 重複が残っていないことを確かめる
SELECT id, count(*) AS copies
FROM workspace.bookshop.orders_work
GROUP BY id
HAVING count(*) > 1;

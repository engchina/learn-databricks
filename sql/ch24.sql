-- @step 1 作業用のテーブルの履歴を表示する
DESCRIBE HISTORY workspace.bookshop.orders_work;
-- @step 2 版 0 の注文 102 を読む
SELECT id, qty
FROM workspace.bookshop.orders_work VERSION AS OF 0
WHERE id = 102;
-- @step 3 訂正前と訂正後の合計を並べる
SELECT
  (SELECT sum(qty * price) FROM workspace.bookshop.orders_work VERSION AS OF 0) AS yen_v0,
  (SELECT sum(qty * price) FROM workspace.bookshop.orders_work) AS yen_now;
-- @step 4 版 0 から変わった行だけを取り出す
SELECT * FROM workspace.bookshop.orders_work
EXCEPT
SELECT * FROM workspace.bookshop.orders_work VERSION AS OF 0;

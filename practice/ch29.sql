-- @step 1 RESTORE も履歴に残ることを確かめる
DESCRIBE HISTORY workspace.bookshop.orders_trial LIMIT 1;
-- @step 2 戻した後も、削除した版 1 の中身を読める
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders_trial VERSION AS OF 1;

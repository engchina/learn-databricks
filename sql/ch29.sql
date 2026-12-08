-- @step 1 練習用の表を作り直す準備として、前回の表を削除する
DROP TABLE IF EXISTS workspace.bookshop.orders_trial;
-- @step 2 訂正済みの表を複製して練習用の表を作る
CREATE TABLE workspace.bookshop.orders_trial
DEEP CLONE workspace.bookshop.orders_fixed;
-- @step 3 上野店の伝票を誤って削除する
DELETE FROM workspace.bookshop.orders_trial
WHERE shop = 'Ueno';
-- @step 4 削除した後の件数と合計
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders_trial;
-- @step 5 履歴で削除の前の版を探す
DESCRIBE HISTORY workspace.bookshop.orders_trial;
-- @step 6 版 0 に戻す
RESTORE TABLE workspace.bookshop.orders_trial TO VERSION AS OF 0;
-- @step 7 戻した後の店舗別と全店の売上
SELECT coalesce(shop, '全店') AS shop, count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders_trial
GROUP BY ROLLUP(shop)
ORDER BY shop = '全店', shop;

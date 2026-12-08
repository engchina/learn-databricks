-- @step 1 上野店の店長が数え直し、閉店報告を 4,300 円に訂正する
UPDATE workspace.bookshop_flow.closing SET yen = 4300 WHERE shop = 'Ueno';
-- @step 2 訂正した閉店報告を読む
SELECT * FROM workspace.bookshop_flow.closing ORDER BY shop;
-- @step 3 closing の履歴で、いつ何を変えたかを確かめる
SELECT version, timestamp, operation, operationMetrics['numUpdatedRows'] AS updated_rows,
       operationParameters['auto'] AS auto
FROM (DESCRIBE HISTORY workspace.bookshop_flow.closing)
ORDER BY version;

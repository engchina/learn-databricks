-- @step 1 第58章の再検証の後片付け：閉店報告の上野店を 4,300 円に戻す
UPDATE workspace.bookshop_flow.closing SET yen = 4300 WHERE shop = 'Ueno';
-- @step 2 閉店報告が元に戻ったことを確かめる
SELECT * FROM workspace.bookshop_flow.closing ORDER BY shop;
-- @step 3 閉店報告の最近の書き換えを、履歴で確かめる
SELECT version, timestamp, operation, operationMetrics['numUpdatedRows'] AS updated_rows
FROM (DESCRIBE HISTORY workspace.bookshop_flow.closing)
ORDER BY version DESC
LIMIT 4;

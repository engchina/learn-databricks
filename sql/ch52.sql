-- @step 1 原票のファイルごとに、取り込んだ行を数える
SELECT source_file, count(*) AS rows_in, sum(qty * price) AS yen
FROM workspace.bookshop_flow.orders_raw
GROUP BY source_file
ORDER BY source_file;
-- @step 2 orders_raw の書き込みの履歴を見る
SELECT version, timestamp, operation, operationMetrics['numOutputRows'] AS output_rows
FROM (DESCRIBE HISTORY workspace.bookshop_flow.orders_raw)
ORDER BY version;

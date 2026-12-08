-- @step 1 orders_clean history
SELECT version, timestamp, operation, operationMetrics['numOutputRows'] AS output_rows FROM (DESCRIBE HISTORY workspace.bookshop_flow.orders_clean) ORDER BY version;

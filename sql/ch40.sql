-- @step 1 自分が bookshop に対して実行した SQL を種類ごとに数える
SELECT statement_type, execution_status, count(*) AS statements
FROM system.query.history
WHERE executed_by = current_user()
  AND statement_text ILIKE '%workspace.bookshop.%'
GROUP BY ALL
ORDER BY statements DESC, statement_type, execution_status;
-- @step 2 失敗した SQL のエラーの種類を数える
SELECT regexp_extract(error_message, '\\[([A-Z_.]+)\\]', 1) AS error_class,
       count(*) AS statements
FROM system.query.history
WHERE executed_by = current_user()
  AND execution_status = 'FAILED'
  AND statement_text ILIKE '%workspace.bookshop.%'
GROUP BY ALL
ORDER BY statements DESC, error_class;
-- @step 3 orders_fixed を変更した SQL を時刻の順に並べる
SELECT start_time, statement_type, execution_status, total_duration_ms
FROM system.query.history
WHERE executed_by = current_user()
  AND statement_type IN ('MERGE', 'UPDATE', 'DELETE', 'INSERT')
  AND statement_text ILIKE '%workspace.bookshop.orders_fixed%'
ORDER BY start_time;
-- @step 4 種類が OTHER と null の SQL の中身を確かめる
SELECT statement_type, execution_status, left(statement_text, 50) AS head
FROM system.query.history
WHERE executed_by = current_user()
  AND statement_text ILIKE '%workspace.bookshop.%'
  AND (statement_type = 'OTHER' OR statement_type IS NULL)
ORDER BY start_time;

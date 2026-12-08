-- @step 1 時間のかかった SQL の上位 3 件
SELECT statement_type, total_duration_ms, left(statement_text, 60) AS head
FROM system.query.history
WHERE executed_by = current_user()
  AND statement_text ILIKE '%workspace.bookshop.%'
  AND execution_status = 'FINISHED'
ORDER BY total_duration_ms DESC
LIMIT 3;

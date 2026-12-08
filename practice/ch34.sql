-- @step 1 books を元にして作られた表やビュー
SELECT DISTINCT target_table_full_name AS target, target_type
FROM system.access.table_lineage
WHERE source_table_full_name = 'workspace.bookshop.books'
  AND target_table_full_name IS NOT NULL
ORDER BY target;
-- @step 2 書き込み先のない記録を数える
SELECT count(*) AS read_only_records
FROM system.access.table_lineage
WHERE source_table_full_name = 'workspace.bookshop.books'
  AND target_table_full_name IS NULL;

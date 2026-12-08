-- @step 1 システムテーブルで bookshop の表の由来を一覧する
SELECT coalesce(source_table_full_name, '（ファイル）') AS source,
       target_table_full_name AS target
FROM system.access.table_lineage
WHERE target_table_full_name LIKE 'workspace.bookshop.%'
GROUP BY ALL
ORDER BY target, source;
-- @step 2 ファイルから作られた記録の読み取り元を確かめる
SELECT DISTINCT source_path, source_type, target_table_name
FROM system.access.table_lineage
WHERE source_table_full_name IS NULL
  AND target_table_full_name = 'workspace.bookshop.orders_fixed';

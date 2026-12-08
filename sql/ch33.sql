-- @step 1 表にタグを付ける
ALTER TABLE workspace.bookshop.orders_fixed
SET TAGS ('bookshop_stage' = 'fixed', 'bookshop_report' = 'daily');
-- @step 2 表のタグを確かめる
SELECT tag_name, tag_value
FROM workspace.information_schema.table_tags
WHERE schema_name = 'bookshop' AND table_name = 'orders_fixed'
ORDER BY tag_name;
-- @step 3 列にタグを付ける
ALTER TABLE workspace.bookshop.orders_fixed
ALTER COLUMN shop SET TAGS ('bookshop_kind' = 'store');
-- @step 4 列のタグを確かめる
SELECT column_name, tag_name, tag_value
FROM workspace.information_schema.column_tags
WHERE schema_name = 'bookshop' AND table_name = 'orders_fixed';
-- @step 5 原票の表にも段階のタグを付ける
ALTER TABLE workspace.bookshop.orders
SET TAGS ('bookshop_stage' = 'raw');
-- @step 6 タグで表を探す
SELECT table_name, tag_value AS stage
FROM workspace.information_schema.table_tags
WHERE schema_name = 'bookshop' AND tag_name = 'bookshop_stage'
ORDER BY table_name;

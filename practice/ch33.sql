-- @step 1 タグを一つ外す
ALTER TABLE workspace.bookshop.orders_fixed
UNSET TAGS ('bookshop_report');
-- @step 2 残ったタグを確かめる
SELECT tag_name, tag_value
FROM workspace.information_schema.table_tags
WHERE schema_name = 'bookshop' AND table_name = 'orders_fixed'
ORDER BY tag_name;

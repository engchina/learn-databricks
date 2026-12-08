-- @step 1 bookshop の表とビューを一覧する
SELECT table_name, table_type
FROM workspace.information_schema.tables
WHERE table_schema = 'bookshop'
ORDER BY table_name;
-- @step 2 orders_fixed の列を一覧する
SELECT column_name, data_type, is_nullable
FROM workspace.information_schema.columns
WHERE table_schema = 'bookshop' AND table_name = 'orders_fixed'
ORDER BY ordinal_position;
-- @step 3 bookshop のボリュームを一覧する
SELECT volume_name, volume_type, comment
FROM workspace.information_schema.volumes
WHERE volume_schema = 'bookshop';

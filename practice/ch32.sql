-- @step 1 店舗の列に説明を書く
ALTER TABLE workspace.bookshop.orders_fixed
ALTER COLUMN shop COMMENT '店舗（Kanda は神田店、Ueno は上野店）';
-- @step 2 列の説明を一覧する
SELECT column_name, comment
FROM workspace.information_schema.columns
WHERE table_schema = 'bookshop' AND table_name = 'orders_fixed'
ORDER BY ordinal_position;

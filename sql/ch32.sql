-- @step 1 表の説明を書く
COMMENT ON TABLE workspace.bookshop.orders_fixed
IS '訂正票を MERGE で反映した注文。日報の正式な数字はこの表から作る';
-- @step 2 冊数の列に説明を書く
ALTER TABLE workspace.bookshop.orders_fixed
ALTER COLUMN qty COMMENT '冊数（1 以上）';
-- @step 3 単価の列に説明を書く
ALTER TABLE workspace.bookshop.orders_fixed
ALTER COLUMN price COMMENT '単価（円、1 以上）';
-- @step 4 列の説明を確かめる
DESCRIBE TABLE workspace.bookshop.orders_fixed;
-- @step 5 表の説明を確かめる
SELECT table_name, comment
FROM workspace.information_schema.tables
WHERE table_schema = 'bookshop' AND table_name = 'orders_fixed';

-- @step 1 冊数は 1 以上という制約を付ける
ALTER TABLE workspace.bookshop.orders
ADD CONSTRAINT qty_positive CHECK (qty > 0);
-- @step 2 付けた制約を確かめる
SHOW TBLPROPERTIES workspace.bookshop.orders ('delta.constraints.qty_positive');
-- @step 3 冊数 0 の伝票を追加しようとする @expect-error
INSERT INTO workspace.bookshop.orders
VALUES (107, DATE'2026-04-03', 'Kanda', 'A', 0, 1200);
-- @step 4 失敗した後も表が変わっていないことを確かめる
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders;
-- @step 5 注文番号を必須にする
ALTER TABLE workspace.bookshop.orders
ALTER COLUMN id SET NOT NULL;
-- @step 6 注文番号のない伝票を追加しようとする @expect-error
INSERT INTO workspace.bookshop.orders
VALUES (NULL, DATE'2026-04-03', 'Kanda', 'A', 1, 1200);
-- @step 7 二度の失敗の後も件数と合計が変わらない
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders;

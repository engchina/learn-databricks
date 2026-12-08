-- @step 1 単価は 1 以上という制約を付ける
ALTER TABLE workspace.bookshop.orders
ADD CONSTRAINT price_positive CHECK (price > 0);
-- @step 2 単価 0 の伝票を追加しようとする @expect-error
INSERT INTO workspace.bookshop.orders
VALUES (107, DATE'2026-04-03', 'Ueno', 'B', 1, 0);
-- @step 3 表が変わっていないことを確かめる
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders;

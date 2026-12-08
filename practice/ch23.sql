-- @step 1 冊数 0 への更新を試す @expect-error
UPDATE workspace.bookshop.orders_work
SET qty = 0
WHERE id = 102;
-- @step 2 失敗した後の注文 102 を確かめる
SELECT id, qty
FROM workspace.bookshop.orders_work
WHERE id = 102;

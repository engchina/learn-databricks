-- @step 1 版 0 にあって今はない行
SELECT * FROM workspace.bookshop.orders_work VERSION AS OF 0
EXCEPT
SELECT * FROM workspace.bookshop.orders_work;

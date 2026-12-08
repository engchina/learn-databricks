-- @step 1 行数と注文番号の種類の数を比べる
SELECT count(*) AS rows, count(DISTINCT id) AS distinct_ids
FROM workspace.bookshop.orders_work;

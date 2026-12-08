-- @step 1 注文番号の重複がないか確かめる
SELECT count(*) AS rows, count(DISTINCT id) AS distinct_ids
FROM workspace.bookshop.orders;

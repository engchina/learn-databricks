-- @step 1 orders_raw の件数と売上の合計を求める
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop_flow.orders_raw;

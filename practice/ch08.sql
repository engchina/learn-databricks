-- @step 1 テーブルの件数と売上合計を原票と突き合わせる
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders;

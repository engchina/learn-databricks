-- @step 1 1 から 100 までの個数と合計を求める
SELECT count(*) AS n, sum(id) AS total
FROM range(1, 101);

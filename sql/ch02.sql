-- @step 1 ウェアハウスの版を確かめる
SELECT current_version().dbsql_version AS dbsql_version;
-- @step 2 100 万までの整数を数えて合計する
SELECT count(*) AS n, sum(id) AS total
FROM range(1, 1000001);

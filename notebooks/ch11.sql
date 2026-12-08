-- 欠損を集計する
SELECT count(*) AS total,count(shop) AS named,count_if(shop IS NULL) AS missing FROM bookshop.orders_raw;

-- 章末の練習
SELECT count(qty),count_if(qty=0) FROM VALUES (0),(2),(CAST(NULL AS INT)) AS v(qty);

-- 注文番号の重複を調べる
SELECT id,count(*) AS copies FROM bookshop.orders_raw GROUP BY id HAVING count(*)>1;

-- 章末の練習
WITH sample AS (SELECT id FROM bookshop.orders_raw UNION ALL SELECT 101) SELECT id,count(*) FROM sample GROUP BY id HAVING count(*)>1;

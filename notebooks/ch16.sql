-- 営業日ごとの累計を求める
WITH d AS (SELECT day,sum(qty*price) yen FROM bookshop.latest GROUP BY day) SELECT day,yen,sum(yen) OVER (ORDER BY day) AS running_yen FROM d ORDER BY day;

-- 章末の練習
SELECT day,sum(qty*price) AS yen FROM bookshop.latest GROUP BY day ORDER BY day DESC LIMIT 1;

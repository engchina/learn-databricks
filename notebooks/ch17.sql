-- 日報の粒度を決める
CREATE OR REPLACE TABLE bookshop.daily AS SELECT day,shop,count(*) AS slips,sum(qty*price) AS yen FROM bookshop.latest GROUP BY day,shop;

-- 章末の練習
SELECT sum(slips),sum(yen) FROM bookshop.daily;

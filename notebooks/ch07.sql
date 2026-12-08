-- 店舗別の小計を照合する
SELECT shop,count(*) AS slips,sum(qty*price) AS yen FROM bookshop.orders_raw GROUP BY shop ORDER BY shop;

-- 章末の練習
SELECT sum(qty*price) AS yen FROM bookshop.orders_raw;

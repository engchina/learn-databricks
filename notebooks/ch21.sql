-- 読み取りから集計までの計画を見る
EXPLAIN FORMATTED SELECT shop,sum(yen) FROM bookshop.daily GROUP BY shop;

-- 章末の練習
EXPLAIN FORMATTED SELECT yen FROM bookshop.daily WHERE shop='Ueno';

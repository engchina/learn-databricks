-- ダッシュボードに店舗別売上を載せる
SELECT shop,sum(yen) AS sales_yen FROM bookshop.daily GROUP BY shop ORDER BY shop;

-- 章末の練習
SELECT shop,sum(slips) AS slips FROM bookshop.daily GROUP BY shop ORDER BY shop;

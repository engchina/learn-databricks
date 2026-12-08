-- クエリ履歴で実行を振り返る
SELECT shop,sum(yen) AS yen FROM bookshop.daily GROUP BY shop ORDER BY shop;

-- 章末の練習
SELECT sum(yen) AS bookshop_check_total FROM bookshop.daily;

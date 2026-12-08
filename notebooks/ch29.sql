-- 再実行して二重計上を確かめる
SELECT shop,slips,yen FROM bookshop.pipeline_report ORDER BY shop;

-- 章末の練習
SELECT sum(slips) AS slips,sum(yen) AS yen FROM bookshop.pipeline_report;

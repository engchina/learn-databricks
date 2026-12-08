-- 閉店報告を原票から検算する
WITH original AS (SELECT sum(qty*price) AS yen FROM bookshop.orders_raw), report AS (SELECT sum(slips) AS slips,sum(yen) AS yen FROM bookshop.pipeline_report) SELECT slips,original.yen+800 AS expected,report.yen AS actual FROM original CROSS JOIN report;

-- 章末の練習
SELECT shop,sum(slips) AS slips,sum(yen) AS yen FROM bookshop.daily GROUP BY shop ORDER BY shop;

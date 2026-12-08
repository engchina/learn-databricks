-- 依存する二つの表を更新する
CREATE OR REFRESH MATERIALIZED VIEW pipeline_report AS SELECT shop,count(*) AS slips,sum(yen) AS yen FROM pipeline_lines GROUP BY shop;

-- 章末の練習
SELECT sum(yen) FROM bookshop.pipeline_report;

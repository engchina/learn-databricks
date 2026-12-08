-- 流水線に最初の表を定義する
CREATE OR REFRESH MATERIALIZED VIEW pipeline_lines AS SELECT id,day,shop,qty*price AS yen FROM bookshop.latest;

-- 章末の練習
SELECT count(*) FROM bookshop.pipeline_lines;

-- 品質ルールで異常を数える
CREATE OR REFRESH MATERIALIZED VIEW checked_lines (CONSTRAINT valid_amount EXPECT (yen >= 0)) AS SELECT * FROM pipeline_lines;

-- 章末の練習
SELECT count_if(yen<0) AS invalid FROM bookshop.checked_lines;

-- ジョブで更新と検算をつなぐ
SELECT assert_true(sum(yen)=12100) AS amount_check FROM bookshop.pipeline_report;

-- 章末の練習
SELECT assert_true(sum(slips)=6) AS slips_check FROM bookshop.pipeline_report;

-- 失敗した検算を修復する
SELECT assert_true(sum(yen)=11300) AS old_check FROM bookshop.pipeline_report;

-- 章末の練習
SELECT assert_true(sum(yen)=12100) AS fixed_check FROM bookshop.pipeline_report;

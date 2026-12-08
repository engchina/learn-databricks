-- @step 1 workspace カタログのスキーマを一覧する
SHOW SCHEMAS IN workspace;
-- @step 2 サンプルの tpch スキーマにある表を一覧する
SHOW TABLES IN samples.tpch;
-- @step 3 三つの階層の名前で表を読む
SELECT r_regionkey, r_name
FROM samples.tpch.region
ORDER BY r_regionkey;

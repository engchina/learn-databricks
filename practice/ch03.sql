-- @step 1 nation 表の行数を数える
SELECT count(*) AS nations
FROM samples.tpch.nation;
-- @step 2 よくある間違い：カタログとスキーマを省略する @expect-error
SELECT count(*) AS nations
FROM nation;

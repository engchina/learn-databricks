-- @step 1 最初の計算を実行する
SELECT 1200 * 2 AS yen;
-- @step 2 いまの作業場所を表示する
SELECT current_catalog() AS catalog, current_schema() AS schema;

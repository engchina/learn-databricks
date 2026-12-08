-- @step 1 表ごとの列の数
SELECT table_name, count(*) AS columns
FROM workspace.information_schema.columns
WHERE table_schema = 'bookshop'
GROUP BY table_name
ORDER BY table_name;

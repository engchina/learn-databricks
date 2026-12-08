-- @step 1 原票を 1 行ずつ文字列として読む
SELECT value
FROM read_files('/Volumes/workspace/bookshop/raw/orders.csv', format => 'text');
-- @step 2 1 行目を列名として CSV を読む
SELECT *
FROM read_files(
  '/Volumes/workspace/bookshop/raw/orders.csv',
  format => 'csv',
  header => true
);
-- @step 3 推測された列の型を確かめる
DESCRIBE QUERY
SELECT *
FROM read_files(
  '/Volumes/workspace/bookshop/raw/orders.csv',
  format => 'csv',
  header => true
);

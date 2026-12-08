-- @step 1 原票の行数と売上合計を求める
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM read_files(
  '/Volumes/workspace/bookshop/raw/orders.csv',
  format => 'csv',
  header => true
);
-- @step 2 よくある間違い：ファイル名を打ち間違える @expect-error
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM read_files(
  '/Volumes/workspace/bookshop/raw/order.csv',
  format => 'csv',
  header => true
);
-- @step 3 header を省略したときの列名を確かめる
SELECT *
FROM read_files(
  '/Volumes/workspace/bookshop/raw/orders.csv',
  format => 'csv'
)
LIMIT 1;

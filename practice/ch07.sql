-- @step 1 型を決めて読み、売れた冊数の合計を求める
SELECT sum(qty) AS books
FROM read_files(
  '/Volumes/workspace/bookshop/raw/orders.csv',
  format => 'csv',
  header => true,
  schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT'
);

-- @step 1 型を決めて読んだ原票を Delta テーブルとして保存する
CREATE OR REPLACE TABLE workspace.bookshop.orders
COMMENT '原票 orders.csv を型を決めて読み込んだ注文'
AS
SELECT *
FROM read_files(
  '/Volumes/workspace/bookshop/raw/orders.csv',
  format => 'csv',
  header => true,
  schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT'
);
-- @step 2 テーブルから注文を読む
SELECT *
FROM workspace.bookshop.orders
ORDER BY id;
-- @step 3 テーブルの列と型を確かめる
DESCRIBE TABLE workspace.bookshop.orders;
-- @step 4 スキーマに表が加わったことを確かめる
SHOW TABLES IN workspace.bookshop;
-- @step 5 中身のあるスキーマは DROP SCHEMA で消せないことを確かめる @expect-error
DROP SCHEMA workspace.bookshop;
-- @step 6 失敗の後も表が残っていることを確かめる
SELECT count(*) AS orders
FROM workspace.bookshop.orders;

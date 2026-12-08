-- @step 1 ボリュームに訂正票が届いたことを確かめる
LIST '/Volumes/workspace/bookshop/raw/';
-- @step 2 訂正票を文字列のまま読む
SELECT value
FROM read_files('/Volumes/workspace/bookshop/raw/correction.csv', format => 'text');
-- @step 3 訂正票を型を決めて読む
SELECT *
FROM read_files(
  '/Volumes/workspace/bookshop/raw/correction.csv',
  format => 'csv',
  header => true,
  schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT, rev INT'
);
-- @step 4 訂正前の注文と並べて比べる
SELECT o.id, o.shop, o.qty AS qty_before, c.qty AS qty_after,
       o.qty * o.price AS amount_before, c.qty * c.price AS amount_after
FROM workspace.bookshop.orders AS o
JOIN read_files(
  '/Volumes/workspace/bookshop/raw/correction.csv',
  format => 'csv',
  header => true,
  schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT, rev INT'
) AS c
  ON o.id = c.id;

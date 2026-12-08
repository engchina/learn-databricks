-- @step 1 第25章と同じ MERGE をもう一度実行する
MERGE INTO workspace.bookshop.orders_fixed AS t
USING (
  SELECT *
  FROM read_files(
    '/Volumes/workspace/bookshop/raw/correction.csv',
    format => 'csv',
    header => true,
    schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT, rev INT'
  )
) AS s
ON t.id = s.id
WHEN MATCHED THEN UPDATE SET
  t.day = s.day, t.shop = s.shop, t.book = s.book,
  t.qty = s.qty, t.price = s.price
WHEN NOT MATCHED THEN INSERT (id, day, shop, book, qty, price)
  VALUES (s.id, s.day, s.shop, s.book, s.qty, s.price);
-- @step 2 二度反映した後の件数と合計
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders_fixed;
-- @step 3 値が変わる行だけを更新する MERGE
MERGE INTO workspace.bookshop.orders_fixed AS t
USING (
  SELECT *
  FROM read_files(
    '/Volumes/workspace/bookshop/raw/correction.csv',
    format => 'csv',
    header => true,
    schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT, rev INT'
  )
) AS s
ON t.id = s.id
WHEN MATCHED AND (t.day <> s.day OR t.shop <> s.shop OR t.book <> s.book
                  OR t.qty <> s.qty OR t.price <> s.price) THEN UPDATE SET
  t.day = s.day, t.shop = s.shop, t.book = s.book,
  t.qty = s.qty, t.price = s.price
WHEN NOT MATCHED THEN INSERT (id, day, shop, book, qty, price)
  VALUES (s.id, s.day, s.shop, s.book, s.qty, s.price);
-- @step 4 履歴で MERGE の回数を確かめる
DESCRIBE HISTORY workspace.bookshop.orders_fixed;

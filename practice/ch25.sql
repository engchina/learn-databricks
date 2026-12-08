-- @step 1 orders と orders_fixed で値が違う行
SELECT o.id, o.qty AS qty_orders, f.qty AS qty_fixed
FROM workspace.bookshop.orders AS o
FULL OUTER JOIN workspace.bookshop.orders_fixed AS f
  ON o.id = f.id
WHERE o.id IS NULL OR f.id IS NULL
   OR o.qty <> f.qty OR o.price <> f.price;
-- @step 2 USING に read_files を直接書いた場合 @expect-error
MERGE INTO workspace.bookshop.orders_fixed AS t
USING read_files(
  '/Volumes/workspace/bookshop/raw/correction.csv',
  format => 'csv',
  header => true,
  schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT, rev INT'
) AS s
ON t.id = s.id
WHEN MATCHED AND (t.qty <> s.qty) THEN UPDATE SET t.qty = s.qty;
-- @step 3 失敗した後の件数と合計
SELECT count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders_fixed;

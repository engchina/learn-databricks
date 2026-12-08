-- @step 1 訂正を反映する表を orders から複製して作る
CREATE OR REPLACE TABLE workspace.bookshop.orders_fixed
DEEP CLONE workspace.bookshop.orders;
-- @step 2 訂正票を MERGE で反映する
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
-- @step 3 訂正後の店舗別と全店の売上
SELECT coalesce(shop, '全店') AS shop, count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders_fixed
GROUP BY ROLLUP(shop)
ORDER BY shop = '全店', shop;

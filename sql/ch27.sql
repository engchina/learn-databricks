-- @step 1 原票と訂正票をすべて縦に並べる
WITH slips AS (
  SELECT *, 1 AS rev
  FROM read_files(
    '/Volumes/workspace/bookshop/raw/orders.csv',
    format => 'csv',
    header => true,
    schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT'
  )
  UNION ALL
  SELECT *
  FROM read_files(
    '/Volumes/workspace/bookshop/raw/correction.csv',
    format => 'csv',
    header => true,
    schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT, rev INT'
  )
)
SELECT id, shop, qty, price, rev
FROM slips
ORDER BY id, rev;
-- @step 2 注文ごとに改訂番号の大きい順で番号を振る
WITH slips AS (
  SELECT *, 1 AS rev
  FROM read_files(
    '/Volumes/workspace/bookshop/raw/orders.csv',
    format => 'csv',
    header => true,
    schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT'
  )
  UNION ALL
  SELECT *
  FROM read_files(
    '/Volumes/workspace/bookshop/raw/correction.csv',
    format => 'csv',
    header => true,
    schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT, rev INT'
  )
)
SELECT id, qty, rev,
       row_number() OVER (PARTITION BY id ORDER BY rev DESC) AS rn
FROM slips
WHERE id IN (101, 102)
ORDER BY id, rn;
-- @step 3 番号 1 の行だけを残して集計する
WITH slips AS (
  SELECT *, 1 AS rev
  FROM read_files(
    '/Volumes/workspace/bookshop/raw/orders.csv',
    format => 'csv',
    header => true,
    schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT'
  )
  UNION ALL
  SELECT *
  FROM read_files(
    '/Volumes/workspace/bookshop/raw/correction.csv',
    format => 'csv',
    header => true,
    schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT, rev INT'
  )
),
latest AS (
  SELECT *
  FROM slips
  QUALIFY row_number() OVER (PARTITION BY id ORDER BY rev DESC) = 1
)
SELECT coalesce(shop, '全店') AS shop, count(*) AS orders, sum(qty * price) AS yen
FROM latest
GROUP BY ROLLUP(shop)
ORDER BY shop = '全店', shop;

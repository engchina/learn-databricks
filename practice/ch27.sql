-- @step 1 最新の伝票だけを返すビューを作る
CREATE OR REPLACE VIEW workspace.bookshop.orders_latest
COMMENT '原票と訂正票から、注文ごとに改訂番号の最も大きい伝票を選んだもの'
AS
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
SELECT id, day, shop, book, qty, price, rev
FROM slips
QUALIFY row_number() OVER (PARTITION BY id ORDER BY rev DESC) = 1;
-- @step 2 ビューの件数と合計
SELECT count(*) AS orders, sum(qty * price) AS yen, max(rev) AS max_rev
FROM workspace.bookshop.orders_latest;

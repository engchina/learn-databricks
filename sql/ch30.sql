-- @step 1 原票と訂正票から作った最新の伝票で日報を作る
SELECT coalesce(shop, '全店') AS shop, count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders_latest
GROUP BY ROLLUP(shop)
ORDER BY shop = '全店', shop;
-- @step 2 MERGE で直した表と、行の単位で食い違いを探す
SELECT 'orders_latest だけにある' AS side, *
FROM (
  SELECT id, day, shop, book, qty, price FROM workspace.bookshop.orders_latest
  EXCEPT
  SELECT id, day, shop, book, qty, price FROM workspace.bookshop.orders_fixed
)
UNION ALL
SELECT 'orders_fixed だけにある' AS side, *
FROM (
  SELECT id, day, shop, book, qty, price FROM workspace.bookshop.orders_fixed
  EXCEPT
  SELECT id, day, shop, book, qty, price FROM workspace.bookshop.orders_latest
);
-- @step 3 件数と合計を一行で突き合わせる
SELECT
  (SELECT count(*) FROM workspace.bookshop.orders_latest) AS latest_orders,
  (SELECT count(*) FROM workspace.bookshop.orders_fixed) AS fixed_orders,
  (SELECT sum(qty * price) FROM workspace.bookshop.orders_latest) AS latest_yen,
  (SELECT sum(qty * price) FROM workspace.bookshop.orders_fixed) AS fixed_yen,
  (SELECT sum(qty * price) FROM workspace.bookshop.orders_latest) = 12100
    AND (SELECT sum(qty * price) FROM workspace.bookshop.orders_fixed) = 12100
    AND (SELECT count(*) FROM workspace.bookshop.orders_fixed) = 6 AS closed;

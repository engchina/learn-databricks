-- @step 1 3 つの道筋で作った帳簿と、日報・閉店報告の件数と金額を並べる
SELECT '1 orders_fixed（第3部 MERGE）' AS source, count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders_fixed
UNION ALL
SELECT '2 orders_latest（第3部 ビュー）', count(*), sum(qty * price)
FROM workspace.bookshop.orders_latest
UNION ALL
SELECT '3 orders_current（第6部 パイプライン）', count(*), sum(qty * price)
FROM workspace.bookshop_flow.orders_current
UNION ALL
SELECT '4 shop_sales（日報）', sum(orders), sum(yen)
FROM workspace.bookshop_flow.shop_sales
UNION ALL
SELECT '5 closing（閉店報告）', NULL, sum(yen)
FROM workspace.bookshop_flow.closing
ORDER BY source;
-- @step 2 パイプラインの帳簿と第3部の帳簿を、行の単位で両方向に突き合わせる
SELECT 'orders_current だけにある' AS side, *
FROM (
  SELECT id, day, shop, book, qty, price FROM workspace.bookshop_flow.orders_current
  EXCEPT
  SELECT id, day, shop, book, qty, price FROM workspace.bookshop.orders_fixed
)
UNION ALL
SELECT 'orders_fixed だけにある' AS side, *
FROM (
  SELECT id, day, shop, book, qty, price FROM workspace.bookshop.orders_fixed
  EXCEPT
  SELECT id, day, shop, book, qty, price FROM workspace.bookshop_flow.orders_current
);
-- @step 3 注文 102 が、原票から帳簿までの各段階でどう見えるか
SELECT '1 orders_raw' AS stage, id, qty, price, rev, source_file
FROM workspace.bookshop_flow.orders_raw WHERE id = 102
UNION ALL
SELECT '2 orders_clean', id, qty, price, rev, source_file
FROM workspace.bookshop_flow.orders_clean WHERE id = 102
UNION ALL
SELECT '3 orders_current', id, qty, price, rev, source_file
FROM workspace.bookshop_flow.orders_current WHERE id = 102
UNION ALL
SELECT '4 orders_fixed', id, qty, price, NULL, NULL
FROM workspace.bookshop.orders_fixed WHERE id = 102
ORDER BY stage, rev;

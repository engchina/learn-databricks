-- @step 1 店舗別の集計の実行計画を表示する
EXPLAIN
SELECT shop, sum(qty * price) AS yen
FROM workspace.bookshop.orders_fixed
GROUP BY shop;
-- @step 2 絞り込みを加えた実行計画
EXPLAIN
SELECT shop, sum(qty * price) AS yen
FROM workspace.bookshop.orders_fixed
WHERE day = DATE'2026-04-01'
GROUP BY shop;

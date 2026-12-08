-- @step 1 店舗別の売上を求める（グラフの元になる結果）
SELECT shop, sum(qty * price) AS yen
FROM workspace.bookshop.orders_fixed
GROUP BY shop
ORDER BY shop;

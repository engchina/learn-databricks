-- @step 1 店舗ごとの冊数と全店の冊数を求める
SELECT coalesce(shop, '全店') AS shop, sum(qty) AS books
FROM workspace.bookshop.orders
GROUP BY ROLLUP(shop)
ORDER BY shop = '全店', shop;

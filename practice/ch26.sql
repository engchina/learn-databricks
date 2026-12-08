-- @step 1 三度の MERGE の後の店舗別と全店の売上
SELECT coalesce(shop, '全店') AS shop, count(*) AS orders, sum(qty * price) AS yen
FROM workspace.bookshop.orders_fixed
GROUP BY ROLLUP(shop)
ORDER BY shop = '全店', shop;

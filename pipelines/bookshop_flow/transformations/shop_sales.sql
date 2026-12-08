-- 店舗ごとの売上（第53章、第54章で FROM を orders_clean に変更）
CREATE OR REFRESH MATERIALIZED VIEW shop_sales
COMMENT '店舗ごとの件数と売上'
AS SELECT shop, count(*) AS orders, sum(qty * price) AS yen
FROM orders_clean
GROUP BY shop;

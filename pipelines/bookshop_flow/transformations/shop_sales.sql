-- 店舗ごとの売上（第53章）
CREATE OR REFRESH MATERIALIZED VIEW shop_sales
COMMENT '店舗ごとの件数と売上'
AS SELECT shop, count(*) AS orders, sum(qty * price) AS yen
FROM orders_raw
GROUP BY shop;

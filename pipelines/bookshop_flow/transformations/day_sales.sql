-- 営業日ごとの売上（第53章の章末の練習、第54章で orders_clean、第55章で orders_current に変更）
CREATE OR REFRESH MATERIALIZED VIEW day_sales
COMMENT '営業日ごとの件数と売上'
AS SELECT day, count(*) AS orders, sum(qty * price) AS yen
FROM orders_current
GROUP BY day;

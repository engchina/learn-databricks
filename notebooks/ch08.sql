-- 営業日の範囲を指定する
SELECT day,sum(qty*price) AS yen FROM bookshop.orders_raw GROUP BY day ORDER BY day;

-- 章末の練習
SELECT id FROM bookshop.orders_raw WHERE day=DATE '2026-04-02' ORDER BY id;

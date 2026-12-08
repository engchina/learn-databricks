-- 単価と冊数から明細金額を求める
SELECT id, qty, price, qty * price AS yen FROM bookshop.orders_raw ORDER BY id;

-- 章末の練習
SELECT qty*price AS yen FROM bookshop.orders_raw WHERE id=101;

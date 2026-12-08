-- 繰り返し使う計算に名前を付ける
CREATE OR REPLACE VIEW bookshop.lines AS SELECT *,qty*price AS yen FROM bookshop.orders_raw;
SELECT id,yen FROM bookshop.lines ORDER BY id;

-- 章末の練習
SELECT max(yen) AS yen FROM bookshop.lines;

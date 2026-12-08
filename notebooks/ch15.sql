-- 売上の訂正額を検算する
SELECT sum(qty*price) AS yen FROM bookshop.latest;

-- 章末の練習
SELECT (SELECT sum(qty*price) FROM bookshop.latest)-(SELECT sum(yen) FROM bookshop.lines) AS difference;

-- 改訂番号で最新の伝票を選ぶ
CREATE OR REPLACE VIEW bookshop.latest AS WITH versions AS (SELECT *,1 AS rev FROM bookshop.orders_raw UNION ALL SELECT * FROM bookshop.fixes) SELECT * FROM versions QUALIFY row_number() OVER (PARTITION BY id ORDER BY rev DESC)=1;
SELECT id,qty,rev FROM bookshop.latest WHERE id=102;

-- 章末の練習
SELECT count(*),count(DISTINCT id) FROM bookshop.latest;

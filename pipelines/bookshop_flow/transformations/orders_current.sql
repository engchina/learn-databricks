-- 注文番号ごとに、いちばん新しい版だけを残す（第55章）
CREATE OR REFRESH STREAMING TABLE orders_current
COMMENT '注文ごとの最新の版（訂正を反映した帳簿）';

CREATE FLOW orders_current_cdc AS AUTO CDC INTO orders_current
FROM STREAM(orders_clean)
KEYS (id)
SEQUENCE BY rev
STORED AS SCD TYPE 1;

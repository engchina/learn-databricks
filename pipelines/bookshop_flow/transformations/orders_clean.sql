-- 帳簿に入れてよい原票だけを残す（第54章）
CREATE OR REFRESH STREAMING TABLE orders_clean (
  CONSTRAINT price_present EXPECT (price IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT qty_positive  EXPECT (qty > 0)
)
COMMENT '単価のある原票だけ'
AS SELECT * FROM STREAM(orders_raw);

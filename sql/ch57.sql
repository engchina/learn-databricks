-- @step 1 店長から届いた閉店報告（店舗ごとの売上）の表を作る
CREATE OR REPLACE TABLE workspace.bookshop_flow.closing (
  shop STRING COMMENT '店舗',
  yen  INT    COMMENT '店長が報告した売上'
)
COMMENT '店長から届いた閉店報告（第57章）';
INSERT INTO workspace.bookshop_flow.closing VALUES ('Kanda', 7800), ('Ueno', 4300);
-- @step 2 閉店報告を読む
SELECT * FROM workspace.bookshop_flow.closing ORDER BY shop;

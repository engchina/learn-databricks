-- @step 1 パイプライン用のスキーマと受信箱のボリュームを作る
CREATE SCHEMA IF NOT EXISTS workspace.bookshop_flow
COMMENT 'Lakeflow パイプラインで日報を作る練習用（第6部）';
CREATE VOLUME IF NOT EXISTS workspace.bookshop_flow.inbox
COMMENT '店舗から届いた原票を置く受信箱';
-- @step 2 受信箱に届いた原票を一覧する
LIST '/Volumes/workspace/bookshop_flow/inbox/';
-- @step 3 パイプラインが作った orders_raw を読む
SELECT * FROM workspace.bookshop_flow.orders_raw ORDER BY id;

-- @step 1 作ったスキーマが一覧に出ることを確かめる
SHOW SCHEMAS IN workspace;
-- @step 2 スキーマの説明を読む
DESCRIBE SCHEMA workspace.bookshop;
-- @step 3 同じ名前でもう一度作る @expect-error
CREATE SCHEMA workspace.bookshop;
-- @step 4 すでにあれば何もしない書き方で作る
CREATE SCHEMA IF NOT EXISTS workspace.bookshop
COMMENT '神田店と上野店の日報用';
-- @step 5 失敗の後でも一覧が変わっていないことを確かめる
SHOW SCHEMAS IN workspace LIKE 'book*';

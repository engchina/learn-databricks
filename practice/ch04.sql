-- @step 1 練習用のスキーマを SQL で作る
CREATE SCHEMA IF NOT EXISTS workspace.bookshop_lab
COMMENT '第4章の練習用';
-- @step 2 二つのスキーマが並ぶことを確かめる
SHOW SCHEMAS IN workspace LIKE 'bookshop*';
-- @step 3 練習用のスキーマを削除する
DROP SCHEMA workspace.bookshop_lab;
-- @step 4 削除されたことを確かめる
SHOW SCHEMAS IN workspace LIKE 'bookshop*';

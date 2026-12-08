-- @step 1 第57章〜第60章の再検証の準備：閉店報告の表 closing を削除し、第57章の前の状態に戻す（履歴も消える）
DROP TABLE IF EXISTS workspace.bookshop_flow.closing;
-- @step 2 closing がなくなったことを確かめる
SHOW TABLES IN workspace.bookshop_flow LIKE 'closing';

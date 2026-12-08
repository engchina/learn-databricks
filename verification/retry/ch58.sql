-- @step 1 実験の準備：閉店報告の上野店を 4,500 円にして、検算が失敗する状態にする
UPDATE workspace.bookshop_flow.closing SET yen = 4500 WHERE shop = 'Ueno';
-- @step 2 実験の後片付け：閉店報告の上野店を 4,300 円に戻す
UPDATE workspace.bookshop_flow.closing SET yen = 4300 WHERE shop = 'Ueno';
-- @step 3 閉店報告が元に戻ったことを確かめる
SELECT * FROM workspace.bookshop_flow.closing ORDER BY shop;

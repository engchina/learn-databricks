-- @step 1 ビュー order_lines に読み取り権限を付ける
GRANT SELECT ON VIEW workspace.bookshop.order_lines TO `account users`;
-- @step 2 付いたことを確かめる
SHOW GRANTS `account users` ON VIEW workspace.bookshop.order_lines;
-- @step 3 外す
REVOKE SELECT ON VIEW workspace.bookshop.order_lines FROM `account users`;
-- @step 4 外れたことを確かめる
SELECT count(*) AS grants
FROM workspace.information_schema.table_privileges
WHERE table_schema = 'bookshop' AND table_name = 'order_lines'
  AND grantee = 'account users';

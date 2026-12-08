-- @step 1 アカウントの全ユーザーに付いている権限の数を数える
SELECT count(*) AS grants
FROM workspace.information_schema.table_privileges
WHERE table_schema = 'bookshop' AND table_name = 'orders_fixed'
  AND grantee = 'account users';
-- @step 2 アカウントの全ユーザーに読み取り権限を付ける
GRANT SELECT ON TABLE workspace.bookshop.orders_fixed TO `account users`;
-- @step 3 付けた権限を確かめる
SHOW GRANTS ON TABLE workspace.bookshop.orders_fixed;
-- @step 4 情報スキーマでも数える
SELECT count(*) AS grants
FROM workspace.information_schema.table_privileges
WHERE table_schema = 'bookshop' AND table_name = 'orders_fixed'
  AND grantee = 'account users';
-- @step 5 読み取り権限を外す
REVOKE SELECT ON TABLE workspace.bookshop.orders_fixed FROM `account users`;
-- @step 6 外れたことを確かめる
SELECT count(*) AS grants
FROM workspace.information_schema.table_privileges
WHERE table_schema = 'bookshop' AND table_name = 'orders_fixed'
  AND grantee = 'account users';

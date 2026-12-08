-- 受信箱（ボリューム）に届いた原票を、届いたまま取り込む（第51章）
CREATE OR REFRESH STREAMING TABLE orders_raw
COMMENT '受信箱に届いた原票（届いたまま）'
AS SELECT
  id, day, shop, book, qty, price,
  coalesce(rev, 1) AS rev,
  _metadata.file_name AS source_file
FROM STREAM read_files(
  '/Volumes/workspace/bookshop_flow/inbox/',
  format => 'csv',
  header => true,
  schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT, rev INT'
);

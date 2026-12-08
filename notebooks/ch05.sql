-- 原票を Delta テーブルに保存する
CREATE OR REPLACE TABLE bookshop.orders_raw USING DELTA AS SELECT * FROM read_files('/Volumes/CATALOG_NAME/bookshop/incoming/orders.csv', format => 'csv', header => true, schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT');

-- 章末の練習
SELECT min(id),max(id) FROM bookshop.orders_raw;

-- 注文と訂正を別々に保管する
CREATE OR REPLACE TABLE bookshop.fixes AS SELECT * FROM read_files('/Volumes/CATALOG_NAME/bookshop/incoming/correction.csv', format => 'csv', header => true, schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT, rev INT');

-- 章末の練習
SELECT id,qty*price AS yen FROM bookshop.fixes;

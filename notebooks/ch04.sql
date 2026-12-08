-- CSV の列を決めて読み込む
SELECT * FROM read_files('/Volumes/CATALOG_NAME/bookshop/incoming/orders.csv', format => 'csv', header => true, schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT') ORDER BY id;

-- 章末の練習
SELECT count(*) AS slips FROM (SELECT * FROM read_files('/Volumes/CATALOG_NAME/bookshop/incoming/orders.csv', format => 'csv', header => true, schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT'));

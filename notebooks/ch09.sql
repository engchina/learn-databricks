-- 商品マスターと注文を結ぶ
CREATE OR REPLACE TABLE bookshop.books AS SELECT * FROM VALUES ('A','星の散歩'),('B','海辺の旅'),('C','街の地図') AS m(book,title);
SELECT id,title FROM bookshop.orders_raw JOIN bookshop.books USING(book) ORDER BY id;

-- 章末の練習
SELECT DISTINCT o.book FROM bookshop.orders_raw o LEFT ANTI JOIN bookshop.books m ON o.book=m.book;

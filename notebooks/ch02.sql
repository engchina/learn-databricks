-- カタログの中に書店の作業場所を用意する
CREATE SCHEMA IF NOT EXISTS bookshop;
SHOW SCHEMAS LIKE 'bookshop';

-- 章末の練習
SELECT current_catalog() AS catalog;

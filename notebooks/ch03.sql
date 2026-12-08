-- ボリュームに原票を置く
CREATE VOLUME IF NOT EXISTS bookshop.incoming;
SHOW VOLUMES IN bookshop;

-- 章末の練習
SHOW VOLUMES IN bookshop LIKE 'incoming';

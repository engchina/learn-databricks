-- @step 1 営業日ごとの売上のビューを作る
CREATE OR REPLACE VIEW workspace.bookshop.daily_sales
COMMENT '営業日ごとの件数と売上'
AS
SELECT day, count(*) AS orders, sum(amount) AS yen
FROM workspace.bookshop.order_lines
GROUP BY day;
-- @step 2 作ったビューを読む
SELECT * FROM workspace.bookshop.daily_sales ORDER BY day;

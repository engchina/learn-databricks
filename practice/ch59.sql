-- @step 1 閉店報告と日報が合わない店舗の数
SELECT count(*) AS mismatched
FROM workspace.bookshop_flow.closing AS c
FULL OUTER JOIN workspace.bookshop_flow.shop_sales AS s
  ON c.shop = s.shop
WHERE NOT (c.yen <=> s.yen);
-- @step 2 閉店報告の合計と日報の合計
SELECT (SELECT sum(yen) FROM workspace.bookshop_flow.closing)    AS closing_total,
       (SELECT sum(yen) FROM workspace.bookshop_flow.shop_sales) AS report_total;

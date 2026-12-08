-- @step 1 日報を締めてよいかを、1 行の true / false で判定する
WITH cur AS (SELECT id, day, shop, book, qty, price
             FROM workspace.bookshop_flow.orders_current),
fix AS (SELECT id, day, shop, book, qty, price
        FROM workspace.bookshop.orders_fixed),
diff AS (SELECT * FROM (SELECT * FROM cur EXCEPT SELECT * FROM fix)
         UNION ALL
         SELECT * FROM (SELECT * FROM fix EXCEPT SELECT * FROM cur)),
bad AS (SELECT c.shop FROM workspace.bookshop_flow.closing AS c
        FULL OUTER JOIN workspace.bookshop_flow.shop_sales AS s
          ON c.shop = s.shop
        WHERE NOT (c.yen <=> s.yen))
SELECT (SELECT count(*) FROM diff) AS diff_rows,
       (SELECT count(*) FROM bad) AS mismatched_shops,
       (SELECT count(*) FROM cur) AS orders,
       (SELECT sum(qty * price) FROM cur) AS yen,
       diff_rows = 0 AND mismatched_shops = 0 AND orders = 6 AND yen = 12100 AS closed;

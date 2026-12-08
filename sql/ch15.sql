-- @step 1 原票の欠損と範囲外の値を数える
SELECT count(*) AS rows,
       count_if(id IS NULL) AS null_id,
       count_if(day IS NULL) AS null_day,
       count_if(qty IS NULL OR qty <= 0) AS bad_qty,
       count_if(price IS NULL OR price <= 0) AS bad_price,
       count_if(shop NOT IN ('Kanda', 'Ueno')) AS unknown_shop
FROM workspace.bookshop.orders;
-- @step 2 問題のある伝票を混ぜて同じ集計をする
WITH slips AS (
  SELECT *
  FROM VALUES
    (101, DATE'2026-04-01', 'Kanda', 'A', 2, 1200),
    (107, CAST(NULL AS DATE), 'Kanda', 'A', 1, 1200),
    (108, DATE'2026-04-03', 'Ueno', 'B', 0, 800),
    (109, DATE'2026-04-03', 'Shibuya', 'C', 1, 1500),
    (110, DATE'2026-04-03', 'Kanda', 'A', 1, CAST(NULL AS INT))
    AS t(id, day, shop, book, qty, price)
)
SELECT count(*) AS rows,
       count_if(id IS NULL) AS null_id,
       count_if(day IS NULL) AS null_day,
       count_if(qty IS NULL OR qty <= 0) AS bad_qty,
       count_if(price IS NULL OR price <= 0) AS bad_price,
       count_if(shop NOT IN ('Kanda', 'Ueno')) AS unknown_shop
FROM slips;
-- @step 3 問題のある伝票に理由を付けて一覧する
WITH slips AS (
  SELECT *
  FROM VALUES
    (101, DATE'2026-04-01', 'Kanda', 'A', 2, 1200),
    (107, CAST(NULL AS DATE), 'Kanda', 'A', 1, 1200),
    (108, DATE'2026-04-03', 'Ueno', 'B', 0, 800),
    (109, DATE'2026-04-03', 'Shibuya', 'C', 1, 1500),
    (110, DATE'2026-04-03', 'Kanda', 'A', 1, CAST(NULL AS INT))
    AS t(id, day, shop, book, qty, price)
)
SELECT id,
       concat_ws(' / ',
         CASE WHEN day IS NULL THEN '営業日なし' END,
         CASE WHEN qty IS NULL OR qty <= 0 THEN '冊数が不正' END,
         CASE WHEN price IS NULL OR price <= 0 THEN '単価なし' END,
         CASE WHEN shop NOT IN ('Kanda', 'Ueno') THEN '店舗不明' END
       ) AS reason
FROM slips
WHERE day IS NULL
   OR qty IS NULL OR qty <= 0
   OR price IS NULL OR price <= 0
   OR shop NOT IN ('Kanda', 'Ueno')
ORDER BY id;

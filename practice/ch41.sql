-- @step 1 営業日ごとの売上を求める（折れ線グラフの元になる結果）
SELECT day, sum(qty * price) AS yen
FROM workspace.bookshop.orders_fixed
GROUP BY day
ORDER BY day;

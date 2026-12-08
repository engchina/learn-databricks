-- @step 1 アラート「日報の合計チェック」のクエリー
SELECT sum(qty * price) AS yen
FROM workspace.bookshop.orders_fixed;

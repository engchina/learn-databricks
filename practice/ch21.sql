-- @step 1 訂正を反映した後の全店合計を見積もる
SELECT
  (SELECT sum(qty * price) FROM workspace.bookshop.orders) AS before_yen,
  (SELECT sum(c.qty * c.price - o.qty * o.price)
   FROM workspace.bookshop.orders AS o
   JOIN read_files(
     '/Volumes/workspace/bookshop/raw/correction.csv',
     format => 'csv',
     header => true,
     schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT, rev INT'
   ) AS c
     ON o.id = c.id) AS diff_yen;

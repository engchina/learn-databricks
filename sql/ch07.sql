-- @step 1 列の名前と型を自分で決めて読む
SELECT *
FROM read_files(
  '/Volumes/workspace/bookshop/raw/orders.csv',
  format => 'csv',
  header => true,
  schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT'
);
-- @step 2 決めた型が使われていることを確かめる
SELECT typeof(id) AS id_type, typeof(day) AS day_type, typeof(qty) AS qty_type
FROM read_files(
  '/Volumes/workspace/bookshop/raw/orders.csv',
  format => 'csv',
  header => true,
  schema => 'id INT, day DATE, shop STRING, book STRING, qty INT, price INT'
)
LIMIT 1;
-- @step 3 型を間違えて決めると値はどうなるか
SELECT id, shop
FROM read_files(
  '/Volumes/workspace/bookshop/raw/orders.csv',
  format => 'csv',
  header => true,
  schema => 'id INT, day DATE, shop INT, book STRING, qty INT, price INT'
);
-- @step 4 読めなかった値を退避する列を付けて読む
SELECT id, shop, _rescued_data
FROM read_files(
  '/Volumes/workspace/bookshop/raw/orders.csv',
  format => 'csv',
  header => true,
  schema => 'id INT, day DATE, shop INT, book STRING, qty INT, price INT',
  rescuedDataColumn => '_rescued_data'
);

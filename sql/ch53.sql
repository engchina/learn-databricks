-- @step 1 パイプラインが作った shop_sales を読む
SELECT * FROM workspace.bookshop_flow.shop_sales ORDER BY shop;
-- @step 2 マテリアライズドビューに直接書き込もうとする @expect-error
INSERT INTO workspace.bookshop_flow.shop_sales VALUES ('Kanda', 1, 100);
-- @step 3 shop_sales が変わっていないことを確かめる
SELECT * FROM workspace.bookshop_flow.shop_sales ORDER BY shop;

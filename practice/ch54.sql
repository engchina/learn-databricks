-- @step 1 orders_raw にあって orders_clean にない行を探す
SELECT r.*
FROM workspace.bookshop_flow.orders_raw AS r
LEFT ANTI JOIN workspace.bookshop_flow.orders_clean AS c
  ON r.id = c.id AND r.rev = c.rev;

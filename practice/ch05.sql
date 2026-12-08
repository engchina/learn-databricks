-- @step 1 ファイルを一つだけ指定して一覧する
LIST '/Volumes/workspace/bookshop/raw/orders.csv';
-- @step 2 よくある間違い：/Volumes の後のカタログ名を忘れる @expect-error
LIST '/Volumes/bookshop/raw/';

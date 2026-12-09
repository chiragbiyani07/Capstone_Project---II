-- Before index (expected full scan)
EXPLAIN QUERY PLAN SELECT * FROM weekly_sales WHERE sku_id=13;
-- Expected plan detail before index: SCAN weekly_sales
CREATE INDEX idx_ws_sku ON weekly_sales(sku_id);
-- After index (expected indexed search)
EXPLAIN QUERY PLAN SELECT * FROM weekly_sales WHERE sku_id=13;
-- sku_id is a useful index key because the query filters weekly_sales by sku_id.

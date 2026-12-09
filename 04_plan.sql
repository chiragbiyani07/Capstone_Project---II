-- Part A plan query

WITH pre_festive AS (
 SELECT sku_id,AVG(units_sold) AS pre_avg FROM weekly_sales
 WHERE week_no BETWEEN 25 AND 36 AND stockout_days=0 GROUP BY sku_id
), festive AS (
 SELECT sku_id,AVG(units_sold) AS festive_avg FROM weekly_sales
 WHERE week_no BETWEEN 37 AND 40 AND stockout_days=0 GROUP BY sku_id
), sku_uplift AS (
 SELECT p.sku_id,f.festive_avg/p.pre_avg AS sku_uplift
 FROM pre_festive p JOIN festive f USING(sku_id)
), category_uplift AS (
 SELECT s.category,AVG(u.sku_uplift) AS category_uplift
 FROM sku_uplift u JOIN skus s USING(sku_id) GROUP BY s.category
), current_baseline AS (
 SELECT sku_id,COUNT(*) AS clean_weeks,AVG(units_sold) AS baseline_units
 FROM weekly_sales WHERE week_no BETWEEN 77 AND 88 AND stockout_days=0 GROUP BY sku_id
)
SELECT s.sku_id,s.sku_name,s.category,b.clean_weeks,ROUND(b.baseline_units,2) AS baseline_units,
ROUND(cu.category_uplift,4) AS category_uplift,
ROUND(b.baseline_units*cu.category_uplift,0) AS planned_weekly_units,
co.committed_weekly_units
FROM skus s JOIN current_baseline b USING(sku_id)
JOIN category_uplift cu USING(category) JOIN committed_orders co USING(sku_id)
ORDER BY s.sku_id

-- Export the result above as sku_plan.csv, unedited.
-- Focus weeks export for the eight Focus List SKUs, clean weeks 77-88:
SELECT w.week_no,w.sku_id,s.sku_name,s.category,w.units_sold
FROM weekly_sales w JOIN skus s USING(sku_id)
WHERE w.sku_id IN (1,6,10,11,13,17,19,20) AND w.week_no BETWEEN 77 AND 88 AND w.stockout_days=0
ORDER BY w.sku_id,w.week_no;
-- All-weeks uplift (no stockout_days filter): [('Dry Fruits & Gifting', 2.0073), ('Pooja & Decor', 2.8552), ('Snacks & Beverages', 1.3723), ('Sweets & Mithai', 2.2939)]
WITH pre AS (SELECT sku_id,AVG(units_sold) a FROM weekly_sales WHERE week_no BETWEEN 25 AND 36 GROUP BY sku_id),
fest AS (SELECT sku_id,AVG(units_sold) a FROM weekly_sales WHERE week_no BETWEEN 37 AND 40 GROUP BY sku_id)
SELECT s.category,ROUND(AVG(f.a/p.a),4) AS category_uplift_all_weeks
FROM skus s JOIN pre p USING(sku_id) JOIN fest f USING(sku_id) GROUP BY s.category;
-- All-weeks uplift is lower because stock-out weeks reduce recorded units sold and understate demand.

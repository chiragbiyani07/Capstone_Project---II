-- (a) Focus List: top two SKUs in each category, festive weeks 37-40
WITH festive_totals AS (
 SELECT s.sku_id,s.sku_name,s.category,SUM(ws.units_sold) AS festive_units
 FROM weekly_sales ws JOIN skus s USING(sku_id)
 WHERE ws.week_no BETWEEN 37 AND 40
 GROUP BY s.sku_id,s.sku_name,s.category
), ranked AS (
 SELECT *,ROW_NUMBER() OVER(PARTITION BY category ORDER BY festive_units DESC,sku_id) AS category_rank
 FROM festive_totals
)
SELECT sku_id,sku_name,category,festive_units,category_rank
FROM ranked WHERE category_rank<=2 ORDER BY category,category_rank;
-- (b) Running total: Sweets & Mithai weeks 33-40
WITH weekly AS (
 SELECT ws.week_no,SUM(ws.units_sold) AS units
 FROM weekly_sales ws JOIN skus s USING(sku_id)
 WHERE s.category='Sweets & Mithai' AND ws.week_no BETWEEN 33 AND 40
 GROUP BY ws.week_no
)
SELECT week_no,units,SUM(units) OVER(ORDER BY week_no) AS running_units
FROM weekly ORDER BY week_no;

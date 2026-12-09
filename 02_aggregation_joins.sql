-- (a) INNER JOIN, GROUP BY, HAVING
SELECT s.category,SUM(w.units_sold) AS total_units,SUM(w.stockout_days) AS total_stockout_days
FROM weekly_sales w INNER JOIN skus s ON w.sku_id=s.sku_id
GROUP BY s.category HAVING SUM(w.units_sold)>300000 ORDER BY total_units DESC;
-- (b) LEFT JOIN; count joined-table week_no, not *
SELECT s.sku_id,s.sku_name,COUNT(w.week_no) AS sku_weeks
FROM skus s LEFT JOIN weekly_sales w ON s.sku_id=w.sku_id
GROUP BY s.sku_id,s.sku_name ORDER BY sku_weeks ASC,s.sku_id;
-- (c) Stock-out incidence by season: two CTEs
WITH totals AS (
 SELECT cw.season,COUNT(*) AS total_sku_weeks
 FROM weekly_sales ws JOIN calendar_weeks cw USING(week_no) GROUP BY cw.season
), affected AS (
 SELECT cw.season,COUNT(*) AS affected_sku_weeks
 FROM weekly_sales ws JOIN calendar_weeks cw USING(week_no)
 WHERE ws.stockout_days>0 GROUP BY cw.season
)
SELECT t.season,t.total_sku_weeks,COALESCE(a.affected_sku_weeks,0) AS affected_sku_weeks,
ROUND(COALESCE(a.affected_sku_weeks,0)*100.0/t.total_sku_weeks,2) AS incidence_pct
FROM totals t LEFT JOIN affected a USING(season);

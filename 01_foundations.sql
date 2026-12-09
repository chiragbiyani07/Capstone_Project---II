-- (a) WHERE: SKUs in Pooja & Decor
SELECT * FROM skus WHERE category='Pooja & Decor';
-- (b) DISTINCT: categories
SELECT DISTINCT category FROM skus ORDER BY category;
-- (c) ORDER BY + LIMIT: three highest-priced SKUs
SELECT * FROM skus ORDER BY unit_price_inr DESC LIMIT 3;
-- (d) IN
SELECT * FROM skus WHERE category IN ('Sweets & Mithai','Pooja & Decor');
-- (e) BETWEEN inclusive
SELECT * FROM skus WHERE unit_price_inr BETWEEN 100 AND 300;
-- (f) LIKE
SELECT * FROM skus WHERE sku_name LIKE '%Box%';
-- (g) IS NULL
SELECT * FROM skus WHERE lead_time_days IS NULL;
-- (h) temporary tax column and alias
SELECT sku_name,unit_price_inr,ROUND(unit_price_inr*0.18,2) AS tax_amount FROM skus;

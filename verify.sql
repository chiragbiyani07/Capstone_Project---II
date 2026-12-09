-- Verified counts: {'skus': 21, 'calendar_weeks': 92, 'weekly_sales': 1760, 'committed_orders': 20}; calendar season counts: [('Festive', 8), ('Regular', 84)]
SELECT 'skus' table_name,COUNT(*) row_count FROM skus
UNION ALL SELECT 'calendar_weeks',COUNT(*) FROM calendar_weeks
UNION ALL SELECT 'weekly_sales',COUNT(*) FROM weekly_sales
UNION ALL SELECT 'committed_orders',COUNT(*) FROM committed_orders;
SELECT season,COUNT(*) AS week_count FROM calendar_weeks GROUP BY season;

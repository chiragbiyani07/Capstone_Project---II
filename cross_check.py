import sqlite3

def fetch_rows(sql):
    conn = sqlite3.connect("zepto_festive.db")
    conn.row_factory = sqlite3.Row
    rows = [dict(r) for r in conn.execute(sql).fetchall()]
    conn.close()
    return rows

# ---- write your code below this line ----
rows = fetch_rows("""
SELECT w.week_no,w.sku_id,s.category,w.units_sold,w.stockout_days,c.season
FROM weekly_sales w
JOIN skus s ON w.sku_id=s.sku_id
JOIN calendar_weeks c ON w.week_no=c.week_no
""")

def clean_values(rows, sku_id, first_week, last_week):
    return [r["units_sold"] for r in rows if r["sku_id"]==sku_id and first_week<=r["week_no"]<=last_week and r["stockout_days"]==0]

def mean_of(values):
    return sum(values)/len(values) if values else 0

sku_ids=sorted(set(r["sku_id"] for r in rows))
sku_category={}
for row in rows:
    sku_category[row["sku_id"]]=row["category"]

sql_baselines={r["sku_id"]:r["b"] for r in fetch_rows("""
SELECT sku_id,ROUND(AVG(units_sold),2) AS b FROM weekly_sales
WHERE week_no BETWEEN 77 AND 88 AND stockout_days=0 GROUP BY sku_id
""")}
failures=0
lines=[]
for sku_id in sku_ids:
    values=clean_values(rows,sku_id,77,88)
    py_baseline=round(mean_of(values),2)
    sql_baseline=sql_baselines[sku_id]
    ok=py_baseline==sql_baseline
    if not ok: failures+=1
    lines.append(f"SKU {sku_id} | clean weeks {len(values)} | baseline {py_baseline:.2f} | SQL {sql_baseline:.2f} | {'OK' if ok else 'MISMATCH'}")

season_totals={}
for row in rows:
    season=row["season"]
    if season not in season_totals:
        season_totals[season]={"total":0,"affected":0}
    season_totals[season]["total"]+=1
    if row["stockout_days"]>0:
        season_totals[season]["affected"]+=1
sql_incidence={r["season"]:r["incidence_pct"] for r in fetch_rows("""
WITH total AS (SELECT cw.season,COUNT(*) n FROM weekly_sales ws JOIN calendar_weeks cw USING(week_no) GROUP BY cw.season),
affected AS (SELECT cw.season,COUNT(*) n FROM weekly_sales ws JOIN calendar_weeks cw USING(week_no) WHERE ws.stockout_days>0 GROUP BY cw.season)
SELECT t.season,ROUND(COALESCE(a.n,0)*100.0/t.n,2) incidence_pct
FROM total t LEFT JOIN affected a USING(season)
""")}
for season,data in season_totals.items():
    pct=round(data["affected"]*100/data["total"],2)
    ok=pct==sql_incidence[season]
    if not ok: failures+=1
    lines.append(f"{season} | stock-out incidence {pct:.2f}%")

uplifts_by_category={}
for sku_id in sku_ids:
    pre=clean_values(rows,sku_id,25,36)
    festive=clean_values(rows,sku_id,37,40)
    if pre and festive:
        category=sku_category[sku_id]
        if category not in uplifts_by_category:
            uplifts_by_category[category]=[]
        uplifts_by_category[category].append(mean_of(festive)/mean_of(pre))
python_uplifts={cat:mean_of(vals) for cat,vals in uplifts_by_category.items()}
sql_uplifts={r["category"]:r["u"] for r in fetch_rows("""
WITH bp AS (SELECT sku_id,AVG(units_sold) a FROM weekly_sales WHERE week_no BETWEEN 25 AND 36 AND stockout_days=0 GROUP BY sku_id),
fp AS (SELECT sku_id,AVG(units_sold) a FROM weekly_sales WHERE week_no BETWEEN 37 AND 40 AND stockout_days=0 GROUP BY sku_id)
SELECT s.category,AVG(fp.a/bp.a) u FROM skus s JOIN bp USING(sku_id) JOIN fp USING(sku_id) GROUP BY s.category
""")}
for category,py_uplift in python_uplifts.items():
    sql_uplift=sql_uplifts[category]
    ok=abs(py_uplift-sql_uplift)<0.0001
    if not ok: failures+=1
    lines.append(f"{category} | uplift {py_uplift:.4f} | SQL {sql_uplift:.4f} | {'OK' if ok else 'MISMATCH'}")
lines.append("ALL CHECKS PASSED" if failures==0 else f"CHECKS FAILED: {failures}")
print("\n".join(lines))

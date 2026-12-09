# Zepto Festive Demand Plan

A deterministic simulated festive demand-planning project using SQLite, Python and a spreadsheet stocking-risk review.

## Deliverables
- `zepto_festive.db` and `generate_data.py`
- `verify.sql`, `01_foundations.sql` through `06_index.sql`
- `sku_plan.csv` and `focus_weeks.csv`
- `cross_check.py` and `python_check_output.txt`
- `zepto_festive_risk_review.xlsx` (Plan, Focus Weeks, Category View and Focus Stats)
- `docs/decision_memo.md` and `ai_log.md`

## Reproduce
Run `python3 generate_data.py`, then `python3 cross_check.py`.

All data are simulated for this exercise and do not describe actual Zepto sales.

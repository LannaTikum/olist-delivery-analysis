"""
build_dashboard.py  —  Make the interactive web dashboard (dashboard/index.html)

Kid version: the SQL already built one tidy table (order_facts). This script
asks that table a few small questions (the same ones as sql/04_analysis.sql,
but for every state at once), then pours the answers into a web page with
charts you can hover over and filter by state.

How to run (from the project folder, after sql/01 and sql/02):
    pip install duckdb
    python scripts/build_dashboard.py
Then double-click dashboard/index.html to open it in your browser.
Only small summary numbers go into the page, never the raw data.
"""
import json, os, duckdb

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
con = duckdb.connect(os.path.join(ROOT, 'olist.duckdb'), read_only=True)

def rows(sql):
    cur = con.execute(sql)
    cols = [d[0] for d in cur.description]
    return [dict(zip(cols, r)) for r in cur.fetchall()]

# Each query uses GROUPING SETS so we get every state AND an "All" total in one go.
ST = "coalesce(customer_state, 'ALL')"

kpi = rows(f"""
SELECT {ST} AS st, count(*) AS n, count(*) FILTER (WHERE is_late) AS late,
       round(avg(days_to_deliver), 2) AS days,
       round(avg(review_score) FILTER (WHERE NOT is_late), 3) AS stars_on,
       round(avg(review_score) FILTER (WHERE is_late), 3) AS stars_late
FROM order_facts GROUP BY GROUPING SETS ((customer_state), ())""")

# Months with at least 500 orders overall (the same rule as Q2)
monthly = rows(f"""
WITH ok AS (SELECT purchase_month FROM order_facts GROUP BY 1 HAVING count(*) >= 500)
SELECT {ST} AS st, strftime(purchase_month, '%Y-%m') AS m,
       count(*) AS n, count(*) FILTER (WHERE is_late) AS late
FROM order_facts WHERE purchase_month IN (SELECT purchase_month FROM ok)
GROUP BY GROUPING SETS ((customer_state, purchase_month), (purchase_month))
ORDER BY st, m""")

buckets = rows(f"""
SELECT {ST} AS st,
       CASE WHEN days_late <= 0 THEN 1 WHEN days_late <= 3 THEN 2
            WHEN days_late <= 7 THEN 3 WHEN days_late <= 14 THEN 4 ELSE 5 END AS b,
       count(*) AS n, round(avg(review_score), 3) AS stars
FROM order_facts WHERE review_score IS NOT NULL
GROUP BY GROUPING SETS ((customer_state, b), (b)) ORDER BY st, b""")

handoff = rows(f"""
SELECT {ST} AS st, seller_handed_over_late AS sl,
       count(*) AS n, count(*) FILTER (WHERE is_late) AS late
FROM order_facts WHERE seller_handed_over_late IS NOT NULL
GROUP BY GROUPING SETS ((customer_state, seller_handed_over_late), (seller_handed_over_late))""")

legs = rows(f"""
SELECT {ST} AS st, is_late AS il, count(*) AS n,
       round(avg(days_seller_part), 2) AS shop, round(avg(days_carrier_part), 2) AS road
FROM order_facts WHERE days_seller_part IS NOT NULL AND days_carrier_part >= 0
GROUP BY GROUPING SETS ((customer_state, is_late), (is_late))""")

data = dict(kpi=kpi, monthly=monthly, buckets=buckets, handoff=handoff, legs=legs)
template = open(os.path.join(HERE, 'dashboard_template.html'), encoding='utf-8').read()
html = template.replace('/*__DATA__*/null', json.dumps(data, default=str))
out = os.path.join(ROOT, 'dashboard', 'index.html')
open(out, 'w', encoding='utf-8').write(html)
print('Wrote', out, f'({len(html)//1024} KB)')

# Why are online deliveries late, and does it hurt reviews?

Analysis of ~100,000 real e-commerce orders from Brazil (Olist, 2016 to 2018)
using SQL (DuckDB) and an interactive web dashboard (Plotly).

**Question:** what share of orders arrive after the promised date, where and
why it happens, and whether late delivery lowers customer review scores.

## Key findings

Based on 96,470 delivered orders bought between September 2016 and August 2018.

1. **6.8% of delivered orders arrived after the promised day** (6,534 orders). The average order took 12.5 days to arrive.
2. **Late delivery costs reviews.** Late orders averaged **2.27 stars against 4.29** for on-time orders, and 62.4% of late orders got 1 or 2 stars, against 9.2% of on-time orders. Stars drop with every extra day: 3.29 at 1 to 3 days late, 2.11 at 4 to 7 days, 1.67 at 8 to 14 days.
3. **Most of the delay happens on the road.** Late parcels spent 27.9 days with the carrier against 7.9 for on-time parcels, but only 6.0 days with the seller against 3.0.
4. **Late seller hand-offs nearly quadruple the risk.** When the seller handed the parcel to the carrier after its deadline (9% of orders), 20.8% arrived late, against 5.4% otherwise. Still, only 27.8% of late orders had a late hand-off.
5. **Distance and peak months matter.** Orders crossing a state line were late 8.1% of the time against 4.6% within the same state. Alagoas (AL) had the highest late rate (21.4%, 24.5 days on average), São Paulo one of the lowest (4.5%, 8.7 days). The worst months were March 2018 (19.0% late), February 2018 (14.1%) and November 2017 (12.4%), the busiest month in the data.

![Late deliveries by month](docs/charts/late-rate-by-month.png)
![Stars by lateness](docs/charts/stars-by-lateness.png)
![Shop vs road](docs/charts/shop-vs-road.png)

**What I'd tell the business:** fix the carrier leg first, especially for cross-state routes in the north-east, and track each seller's on-time hand-off rate.

## Dashboard

An interactive web dashboard in two parts, with a state filter and hover details:
**[Open the live dashboard](https://lannatikum.github.io/olist-delivery-analysis/dashboard/)**. The source file is [dashboard/index.html](dashboard/index.html).

1. **How often are parcels late?** Delivered orders, on-time rate, late rate and average days; late rate by month; late rate by state.
2. **Why, and does it hurt reviews?** Average stars for on-time and late orders; stars by days late; late seller hand-offs; days at the shop against days on the road.

It is built with Plotly.js by `scripts/build_dashboard.py`, which reads the same `order_facts` table as the SQL.
Only summary numbers are inside the page, not the raw data.
A Power BI version can be built from `output/order_facts.csv` with the measures in `docs/powerbi-guide.md`.

## Data

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle).
The raw files are not in this repository; see the dataset page for its licence.

How the tables connect:

![Tables](docs/tables.svg)

## Method

1. `sql/01_load.sql` loads the 5 CSV files the analysis needs into DuckDB
   (`sql/01b_load_extra.sql` loads the other 4, optional).
2. `sql/02_prepare.sql` builds `order_facts`: one row per delivered order, joining
   orders, customers, items, sellers and reviews, with days late, an on-time flag,
   the seller's hand-off to the carrier, and the review score.
3. `sql/03_explore.sql` checks row counts, date range and missing values.
4. `sql/04_analysis.sql` answers 8 business questions (late rate overall, by month,
   by state; reviews for late vs on-time orders; seller hand-off; shop vs carrier time;
   same-state vs cross-state).
5. `sql/05_export.sql` exports `order_facts` as a CSV (for Power BI or Excel).
6. `scripts/build_dashboard.py` builds the dashboard page from `order_facts`.

**Definitions:** an order is *late* when the delivery date is after the estimated
delivery date shown to the customer (compared by day). Only orders with status
`delivered` and a delivery date are included.

![Parcel timeline](docs/parcel-timeline.svg)

## How to reproduce

1. Install [DuckDB](https://duckdb.org/docs/2.0/installation).
2. Download the dataset and put the CSV files in `data/` (see `data/README.md`).
3. In a terminal in this folder:
   ```
   duckdb olist.duckdb
   .read sql/01_load.sql
   .read sql/02_prepare.sql
   .read sql/04_analysis.sql
   .read sql/05_export.sql
   ```
4. Build the dashboard: `pip install duckdb`, then `python scripts/build_dashboard.py`, then open `dashboard/index.html`.

## Tools

SQL (DuckDB) · Python (to build the dashboard page) · Plotly.js

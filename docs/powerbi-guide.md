# Power BI dashboard guide

Everything Power BI needs is in one file: `output/order_facts.csv`
(made by `sql/05_export.sql`). One row = one delivered parcel.

Power BI Desktop is free and runs on Windows. On a Mac, use Tableau Public;
the measures below become "calculated fields" with the same logic.

## 1. Load the data (2 minutes)

1. Open Power BI Desktop > **Get data** > **Text/CSV** > pick `output/order_facts.csv` > **Load**.
2. In the **Data** view, check these column types (click the column, then the type at the top):
   - `purchase_month`, `promised_date` → **Date**
   - `purchased_at`, `delivered_at`, `handed_to_carrier_at`, `ship_by_deadline` → **Date/Time**
   - `is_late`, `seller_handed_over_late`, `same_state` → **True/False**
   - `review_score`, `days_*`, `items_value`, `freight_value` → **Decimal number**
3. Rename the table from `order_facts` to **Orders** (right-click > Rename). The measures below use that name.

## 2. Add the measures (copy and paste)

Click **New measure** on the Home ribbon, paste one line, press Enter. Repeat for each.

```DAX
Orders = COUNTROWS ( Orders )
```

```DAX
Late Orders = CALCULATE ( [Orders], Orders[is_late] = TRUE () )
```

```DAX
Late Rate = DIVIDE ( [Late Orders], [Orders] )
```

```DAX
On-time Rate = 1 - [Late Rate]
```

```DAX
Avg Days to Deliver = AVERAGE ( Orders[days_to_deliver] )
```

```DAX
Avg Stars = AVERAGE ( Orders[review_score] )
```

```DAX
Avg Stars On Time = CALCULATE ( [Avg Stars], Orders[is_late] = FALSE () )
```

```DAX
Avg Stars Late = CALCULATE ( [Avg Stars], Orders[is_late] = TRUE () )
```

```DAX
Star Gap = [Avg Stars On Time] - [Avg Stars Late]
```

```DAX
Late Rate When Seller Late = CALCULATE ( [Late Rate], Orders[seller_handed_over_late] = TRUE () )
```

```DAX
Late Rate When Seller On Time = CALCULATE ( [Late Rate], Orders[seller_handed_over_late] = FALSE () )
```

Format `Late Rate`, `On-time Rate`, and both seller late-rate measures as **Percentage** with 1 decimal
(select the measure > Measure tools > %). Format `Avg Stars` measures with 2 decimals.

Add one grouping column for the "how late" chart: **New column** (not measure):

```DAX
Lateness Bucket =
SWITCH (
    TRUE (),
    Orders[days_late] <= 0, "1. On time or early",
    Orders[days_late] <= 3, "2. 1 to 3 days late",
    Orders[days_late] <= 7, "3. 4 to 7 days late",
    Orders[days_late] <= 14, "4. 8 to 14 days late",
    "5. More than 14 days late"
)
```

## 3. Page 1: "How often are parcels late?"

Layout, top to bottom (picture it like a phone screen turned sideways):

| Where | Visual | Fields |
|---|---|---|
| Top row, left to right | 4 **Card** visuals | `Orders`, `On-time Rate`, `Late Rate`, `Avg Days to Deliver` |
| Middle, full width | **Line chart** | X-axis `purchase_month`, Y-axis `Late Rate` |
| Bottom left | **Bar chart** (horizontal) | Y-axis `customer_state`, X-axis `Late Rate`, sort by Late Rate, descending |
| Bottom right | **Bar chart** | Y-axis `customer_state`, X-axis `Avg Days to Deliver` |

Tips:
- On the line chart, hide the tiny months at the start and end of the data:
  drag the `Orders` measure into "Filters on this visual" and set it to
  **is greater than or equal to 500**.
- Title: "Late deliveries, 2017 to 2018".

## 4. Page 2: "Why are they late, and does it hurt reviews?"

| Where | Visual | Fields |
|---|---|---|
| Top row | 3 **Card** visuals | `Avg Stars On Time`, `Avg Stars Late`, `Star Gap` |
| Middle left | **Column chart** | X-axis `Lateness Bucket`, Y-axis `Avg Stars` |
| Middle right | **Clustered bar chart** | Y-axis `seller_handed_over_late`, X-axis `Late Rate` (rename the axis values to "Seller late" / "Seller on time" in the visual's format pane, or make a column for it) |
| Bottom | **Slicer** | `customer_state` (so you can click a state and the whole page changes) |

Title: "Late parcels get worse reviews".

## 5. Make it look clean
- **View** > Themes > pick one simple theme and use it on both pages.
- Use one colour for "late" (for example red-orange) everywhere, and grey for "on time".
- Put the source line at the bottom of each page: "Data: Olist Brazilian E-Commerce dataset (Kaggle)".

## 6. Save
- Save as `dashboard/olist-delivery.pbix`.
- Take a screenshot of each page and save them as `dashboard/page1.png` and `dashboard/page2.png`.

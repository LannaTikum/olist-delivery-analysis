# The data goes here

1. Open the dataset page: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
2. Sign in with your free Kaggle account and press **Download** (you get one zip file).
3. Unzip it and put the CSV files straight into this `data/` folder.

**The 5 files the analysis needs:**

| File | What it is |
|---|---|
| olist_orders_dataset.csv | One row per order, with the promised and actual delivery dates |
| olist_customers_dataset.csv | The customer's city and state |
| olist_order_items_dataset.csv | The items in each order, the seller, and the "ship by" deadline |
| olist_sellers_dataset.csv | The seller's city and state |
| olist_order_reviews_dataset.csv | The 1 to 5 star review |

**Optional** (only for `sql/01b_load_extra.sql`):

| File | What it is |
|---|---|
| olist_order_payments_dataset.csv | How the order was paid |
| olist_products_dataset.csv | Product category, weight and size |
| product_category_name_translation.csv | Category names in English |
| olist_geolocation_dataset.csv | Map points for zip codes |

The CSV files are not uploaded to GitHub (the `.gitignore` file keeps them out).

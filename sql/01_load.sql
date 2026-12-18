-- =====================================================================
-- 01_load.sql  —  Put the 5 Olist CSV files we need into the database
-- =====================================================================
-- Kid version: each CSV file is a notebook. This file copies every
-- notebook onto its own shelf in one big cupboard (olist.duckdb), so we
-- can ask questions across all of them at once.
--
-- How to run (from inside the project folder, in a terminal):
--     duckdb olist.duckdb
--     .read sql/01_load.sql
--
-- These 5 CSV files must be in the data/ folder first (see data/README.md).
-- The other 4 files are optional: see 01b_load_extra.sql.
-- read_csv() looks at each file and works out the column types by itself
-- (text, number, date and time).

-- The main table: one row per order (one row per parcel).
CREATE OR REPLACE TABLE orders AS
SELECT * FROM read_csv('data/olist_orders_dataset.csv', header = true);

-- Who bought it, and where they live (city and state).
CREATE OR REPLACE TABLE customers AS
SELECT * FROM read_csv('data/olist_customers_dataset.csv', header = true);

-- What was inside each order. One order can have several items,
-- so one order_id can appear on several rows here.
CREATE OR REPLACE TABLE order_items AS
SELECT * FROM read_csv('data/olist_order_items_dataset.csv', header = true);

-- The shops (sellers) that sold the items, and where they are.
CREATE OR REPLACE TABLE sellers AS
SELECT * FROM read_csv('data/olist_sellers_dataset.csv', header = true);

-- The star rating (1 to 5) the customer gave after delivery.
-- Comments can run over several lines, so we tell DuckDB to expect that.
CREATE OR REPLACE TABLE order_reviews AS
SELECT * FROM read_csv('data/olist_order_reviews_dataset.csv',
                       header = true, quote = '"', escape = '"');

-- Quick check: how many rows landed on each shelf?
SELECT 'orders' AS table_name, count(*) AS row_count FROM orders
UNION ALL SELECT 'customers',            count(*) FROM customers
UNION ALL SELECT 'order_items',          count(*) FROM order_items
UNION ALL SELECT 'sellers',              count(*) FROM sellers
UNION ALL SELECT 'order_reviews',        count(*) FROM order_reviews;

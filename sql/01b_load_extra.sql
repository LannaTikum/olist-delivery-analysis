-- =====================================================================
-- 01b_load_extra.sql  —  OPTIONAL: the 4 tables the main questions don't use
-- =====================================================================
-- Payments, products, category names and map points. Load these only if
-- you want to explore further (for example: are heavy products late more?).
--
--     .read sql/01b_load_extra.sql

-- How each order was paid (card, boleto, voucher...).
CREATE OR REPLACE TABLE order_payments AS
SELECT * FROM read_csv('data/olist_order_payments_dataset.csv', header = true);

-- Product details (category, weight, size).
CREATE OR REPLACE TABLE products AS
SELECT * FROM read_csv('data/olist_products_dataset.csv', header = true);

-- Category names in Portuguese with their English translation.
CREATE OR REPLACE TABLE category_translation AS
SELECT * FROM read_csv('data/product_category_name_translation.csv', header = true);

-- Map points for zip code prefixes. Big file. We don't need it for the
-- main questions, but it is here if you want a map later.
CREATE OR REPLACE TABLE geolocation AS
SELECT * FROM read_csv('data/olist_geolocation_dataset.csv', header = true);

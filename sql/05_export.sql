-- =====================================================================
-- 05_export.sql  —  Week 3: save the tidy table for Power BI
-- =====================================================================
-- Kid version: Power BI can't open our cupboard (olist.duckdb), so we
-- photocopy the one big page (order_facts) into a CSV file it can read.
--
-- How to run:
--     .read sql/05_export.sql
-- Then in Power BI: Get data > Text/CSV > output/order_facts.csv

COPY order_facts TO 'output/order_facts.csv' (HEADER, DELIMITER ',');

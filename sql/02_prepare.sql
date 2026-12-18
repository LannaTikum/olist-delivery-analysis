-- =====================================================================
-- 02_prepare.sql  —  Build ONE tidy table with a row for every parcel
-- =====================================================================
-- Kid version: the facts about one parcel are spread over five notebooks
-- (orders, customers, items, sellers, reviews). Here we write them all
-- onto one big page, one line per parcel, so every question after this
-- only has to look at ONE table: order_facts.
--
-- How to run (after 01_load.sql):
--     .read sql/02_prepare.sql
--
-- Choices we made (be ready to explain these in an interview):
--  * Only orders with status 'delivered' AND a real delivery date count.
--    Cancelled or lost orders have no delivery date, so "late" means
--    nothing for them.
--  * "Late" = the day the customer got it is AFTER the promised day.
--    We compare whole days (dates), not hours, because the promised date
--    in the data is always a day with no real time (00:00:00).
--  * An order can have several items from different sellers. For the
--    seller questions we use the LATEST "ship by" deadline of the order.
--  * An order can (rarely) have more than one review. We take the average.

CREATE OR REPLACE TABLE order_facts AS
WITH
-- Step 1: one review score per order
review_per_order AS (
    SELECT order_id,
           avg(review_score) AS review_score
    FROM order_reviews
    GROUP BY order_id
),
-- Step 2: one line per order about its items and sellers
items_per_order AS (
    SELECT order_id,
           count(*)                   AS item_count,
           count(DISTINCT seller_id)  AS seller_count,
           any_value(seller_id)       AS seller_id,        -- a seller of the order
           max(shipping_limit_date)   AS ship_by_deadline, -- seller must hand to carrier by this
           sum(price)                 AS items_value,
           sum(freight_value)         AS freight_value
    FROM order_items
    GROUP BY order_id
)
-- Step 3: put everything on one line per parcel
SELECT
    o.order_id,
    o.customer_id,
    c.customer_state,
    c.customer_city,
    s.seller_state,
    i.seller_id,
    i.seller_count,
    i.item_count,
    i.items_value,
    i.freight_value,

    -- the dates in the parcel's life
    o.order_purchase_timestamp                         AS purchased_at,
    date_trunc('month', o.order_purchase_timestamp)    AS purchase_month,
    i.ship_by_deadline,
    o.order_delivered_carrier_date                     AS handed_to_carrier_at,
    o.order_delivered_customer_date                    AS delivered_at,
    CAST(o.order_estimated_delivery_date AS DATE)      AS promised_date,

    -- how long things took, in days
    date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date)
        AS days_to_deliver,
    date_diff('day', o.order_purchase_timestamp, o.order_delivered_carrier_date)
        AS days_seller_part,        -- shop: from purchase until the carrier has it
    date_diff('day', o.order_delivered_carrier_date, o.order_delivered_customer_date)
        AS days_carrier_part,       -- road: from carrier pickup to the customer's door
    date_diff('day', CAST(o.order_estimated_delivery_date AS DATE),
                     CAST(o.order_delivered_customer_date AS DATE))
        AS days_late,               -- negative = early, 0 = on the day, positive = late

    -- yes/no flags
    CAST(o.order_delivered_customer_date AS DATE)
        > CAST(o.order_estimated_delivery_date AS DATE)      AS is_late,
    o.order_delivered_carrier_date > i.ship_by_deadline      AS seller_handed_over_late,
    s.seller_state = c.customer_state                        AS same_state,

    -- what the customer thought
    r.review_score
FROM orders o
JOIN customers c             ON c.customer_id = o.customer_id
LEFT JOIN items_per_order i  ON i.order_id    = o.order_id
LEFT JOIN sellers s          ON s.seller_id   = i.seller_id
LEFT JOIN review_per_order r ON r.order_id    = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;

-- Quick check: how many parcels are in our tidy table?
SELECT count(*) AS delivered_orders,
       count(*) FILTER (WHERE is_late) AS late_orders
FROM order_facts;

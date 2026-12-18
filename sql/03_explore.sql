-- =====================================================================
-- 03_explore.sql  —  Week 1: look around before asking big questions
-- =====================================================================
-- Kid version: before you count parcels, open the notebook and flip
-- through it. How many pages? What dates? Anything missing?
--
-- Run these ONE AT A TIME (copy one query, run it, look at the answer,
-- write what you see in docs/my-notes.md).

-- E1. How many orders are there in total?
SELECT count(*) AS total_orders FROM orders;

-- E2. What happened to the orders? (delivered, shipped, canceled ...)
--     Most should be 'delivered'. The others are why we filter later.
SELECT order_status,
       count(*) AS orders,
       round(100.0 * count(*) / sum(count(*)) OVER (), 1) AS pct_of_all
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- E3. What dates does the data cover?
SELECT min(order_purchase_timestamp) AS first_order,
       max(order_purchase_timestamp) AS last_order
FROM orders;

-- E4. How many orders per month? Look for months with very few orders
--     (the start and end of the data). Those months can give strange
--     percentages, so we may leave them out of the month chart.
SELECT date_trunc('month', order_purchase_timestamp) AS month,
       count(*) AS orders
FROM orders
GROUP BY month
ORDER BY month;

-- E5. Missing delivery dates: which kinds of orders have no delivery date?
SELECT order_status,
       count(*) AS orders,
       count(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS no_delivery_date
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- E6. A peek at 10 delivered orders: purchase, promised and delivered dates
--     side by side. Can you spot one that arrived after its promised date?
SELECT order_id,
       order_purchase_timestamp,
       order_estimated_delivery_date,
       order_delivered_customer_date
FROM orders
WHERE order_status = 'delivered'
LIMIT 10;

-- E7. How are the review stars spread out (1 to 5)?
SELECT review_score,
       count(*) AS reviews
FROM order_reviews
GROUP BY review_score
ORDER BY review_score;

-- E8. Do some orders have more than one review? (That is why we average.)
SELECT count(*) AS orders_with_more_than_one_review
FROM (SELECT order_id FROM order_reviews GROUP BY order_id HAVING count(*) > 1);

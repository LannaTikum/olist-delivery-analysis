-- =====================================================================
-- 04_analysis.sql  —  Week 2: answer the business questions
-- =====================================================================
-- Every query reads the tidy table order_facts (built in 02_prepare.sql).
-- One line per delivered parcel. Plain-language notes for each query are
-- in docs/query-notes.md.
--
-- Run ONE query at a time and copy the key number into docs/my-notes.md.

-- ---------------------------------------------------------------------
-- Q1. What share of delivered orders arrived late?
-- ---------------------------------------------------------------------
SELECT count(*)                                         AS delivered_orders,
       count(*) FILTER (WHERE is_late)                  AS late_orders,
       round(100.0 * avg(CASE WHEN is_late THEN 1 ELSE 0 END), 1) AS pct_late,
       round(100.0 - 100.0 * avg(CASE WHEN is_late THEN 1 ELSE 0 END), 1) AS pct_on_time,
       round(avg(days_to_deliver), 1)                   AS avg_days_to_deliver
FROM order_facts;

-- ---------------------------------------------------------------------
-- Q2. Is it getting better or worse? Late rate by month.
--     We keep only months with at least 500 orders, so a tiny month
--     can't make the line jump.
-- ---------------------------------------------------------------------
SELECT purchase_month,
       count(*)                                          AS orders,
       round(100.0 * avg(CASE WHEN is_late THEN 1 ELSE 0 END), 1) AS pct_late
FROM order_facts
GROUP BY purchase_month
HAVING count(*) >= 500
ORDER BY purchase_month;

-- ---------------------------------------------------------------------
-- Q3. Which customer states wait longest, and where are parcels late most?
--     States with fewer than 300 orders are left out (too few to trust).
-- ---------------------------------------------------------------------
SELECT customer_state,
       count(*)                                          AS orders,
       round(avg(days_to_deliver), 1)                    AS avg_days_to_deliver,
       round(100.0 * avg(CASE WHEN is_late THEN 1 ELSE 0 END), 1) AS pct_late
FROM order_facts
GROUP BY customer_state
HAVING count(*) >= 300
ORDER BY pct_late DESC;

-- ---------------------------------------------------------------------
-- Q4. Do late orders get worse reviews?
-- ---------------------------------------------------------------------
SELECT CASE WHEN is_late THEN 'Late' ELSE 'On time' END AS delivery,
       count(*)                                          AS orders,
       round(avg(review_score), 2)                       AS avg_stars,
       round(100.0 * avg(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END), 1) AS pct_1_or_2_stars
FROM order_facts
WHERE review_score IS NOT NULL
GROUP BY delivery
ORDER BY delivery;

-- ---------------------------------------------------------------------
-- Q5. Does a BIGGER delay mean an even worse review?
--     We put each parcel in a "how late" bucket and average the stars.
-- ---------------------------------------------------------------------
SELECT CASE
           WHEN days_late <= 0  THEN '1. On time or early'
           WHEN days_late <= 3  THEN '2. 1 to 3 days late'
           WHEN days_late <= 7  THEN '3. 4 to 7 days late'
           WHEN days_late <= 14 THEN '4. 8 to 14 days late'
           ELSE                      '5. More than 14 days late'
       END                                               AS lateness,
       count(*)                                          AS orders,
       round(avg(review_score), 2)                       AS avg_stars
FROM order_facts
WHERE review_score IS NOT NULL
GROUP BY lateness
ORDER BY lateness;

-- ---------------------------------------------------------------------
-- Q6. When the SELLER hands the parcel to the carrier late, does the
--     customer get it late more often?
--     (Only orders where we know the carrier pickup date.)
-- ---------------------------------------------------------------------
SELECT CASE WHEN seller_handed_over_late THEN 'Seller handed over late'
            ELSE 'Seller handed over on time' END    AS seller_handoff,
       count(*)                                      AS orders,
       round(100.0 * avg(CASE WHEN is_late THEN 1 ELSE 0 END), 1) AS pct_late_to_customer
FROM order_facts
WHERE seller_handed_over_late IS NOT NULL
GROUP BY seller_handoff
ORDER BY seller_handoff;

-- ---------------------------------------------------------------------
-- Q7. Where does the time go: the shop or the road?
--     Average days in the seller part and the carrier part,
--     for late parcels compared with on-time parcels.
-- ---------------------------------------------------------------------
SELECT CASE WHEN is_late THEN 'Late' ELSE 'On time' END AS delivery,
       count(*)                                      AS orders,
       round(avg(days_seller_part), 1)               AS avg_days_shop,
       round(avg(days_carrier_part), 1)              AS avg_days_road,
       round(avg(days_to_deliver), 1)                AS avg_days_total
FROM order_facts
WHERE days_seller_part IS NOT NULL
  AND days_carrier_part >= 0          -- leave out a few rows with impossible dates
GROUP BY delivery
ORDER BY delivery;

-- ---------------------------------------------------------------------
-- Q8. Is a parcel more likely to be late when the seller is in a
--     different state from the customer?
--     (Only orders with one seller, so "the seller's state" is clear.)
-- ---------------------------------------------------------------------
SELECT CASE WHEN same_state THEN 'Same state' ELSE 'Different state' END AS route,
       count(*)                                      AS orders,
       round(avg(days_to_deliver), 1)                AS avg_days_to_deliver,
       round(100.0 * avg(CASE WHEN is_late THEN 1 ELSE 0 END), 1) AS pct_late
FROM order_facts
WHERE seller_count = 1
  AND same_state IS NOT NULL
GROUP BY route
ORDER BY route;

-- Project 1: E-commerce Sales Dashboard (Olist)
-- Every block starting with "-- name:" is one query.
-- Olist is split into many tables, like a real company database:
--   orders -> order_items (what was bought) -> products -> category translation
--   orders -> payments, reviews, customers
-- setup_ joins them into two easy tables: order_facts (one row per order) and item_facts.

-- name: setup_1_item_facts
CREATE TABLE item_facts AS
SELECT
    i.order_id,
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
    i.price,
    i.freight_value
FROM read_csv('data/olist_order_items_dataset.csv') i
LEFT JOIN read_csv('data/olist_products_dataset.csv') p USING (product_id)
LEFT JOIN read_csv('data/product_category_name_translation.csv') t USING (product_category_name);

-- name: setup_2_order_facts
-- Delivered orders only, Jan 2017 to Aug 2018 (the months with full data).
CREATE TABLE order_facts AS
WITH items AS (
    SELECT order_id, SUM(price) AS product_revenue, SUM(freight_value) AS freight, COUNT(*) AS items
    FROM item_facts
    GROUP BY order_id
),
reviews AS (
    SELECT order_id, AVG(review_score) AS review_score
    FROM read_csv('data/olist_order_reviews_dataset.csv')
    GROUP BY order_id
),
payments AS (
    SELECT order_id, ARG_MAX(payment_type, payment_value) AS payment_type
    FROM read_csv('data/olist_order_payments_dataset.csv')
    GROUP BY order_id
)
SELECT
    o.order_id,
    c.customer_unique_id                                      AS customer,
    c.customer_state                                          AS state,
    o.order_purchase_timestamp                                AS ordered_at,
    DATE_TRUNC('month', o.order_purchase_timestamp)           AS month,
    i.product_revenue,
    i.freight,
    i.items,
    p.payment_type,
    r.review_score,
    DATE_DIFF('day', o.order_purchase_timestamp, o.order_delivered_customer_date) AS delivery_days,
    CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END AS is_late
FROM read_csv('data/olist_orders_dataset.csv') o
JOIN read_csv('data/olist_customers_dataset.csv') c USING (customer_id)
JOIN items i USING (order_id)
LEFT JOIN payments p USING (order_id)
LEFT JOIN reviews r USING (order_id)
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';

-- name: kpis
-- Step 1: the KPI cards at the top of the dashboard.
SELECT
    COUNT(*)                                  AS orders,
    COUNT(DISTINCT customer)                  AS customers,
    ROUND(SUM(product_revenue), 0)            AS revenue,
    ROUND(AVG(product_revenue), 2)            AS avg_order_value,
    ROUND(AVG(review_score), 2)               AS avg_review,
    ROUND(AVG(is_late) * 100, 1)              AS late_delivery_pct
FROM order_facts;

-- name: monthly_revenue
-- Step 2: revenue by month, with month-over-month growth using LAG.
WITH m AS (
    SELECT month, COUNT(*) AS orders, SUM(product_revenue) AS revenue
    FROM order_facts
    GROUP BY month
)
SELECT
    month,
    orders,
    ROUND(revenue, 0)                                                    AS revenue,
    ROUND((revenue - LAG(revenue) OVER (ORDER BY month))
          * 100.0 / LAG(revenue) OVER (ORDER BY month), 1)               AS mom_growth_pct
FROM m
ORDER BY month;

-- name: top_categories
-- Step 3: which product categories bring in the most money?
SELECT
    category,
    COUNT(*)                                                   AS items_sold,
    ROUND(SUM(price), 0)                                       AS revenue,
    ROUND(SUM(price) * 100.0 / SUM(SUM(price)) OVER (), 1)     AS pct_of_revenue,
    ROUND(AVG(price), 2)                                       AS avg_price
FROM item_facts
WHERE order_id IN (SELECT order_id FROM order_facts)
GROUP BY category
ORDER BY revenue DESC
LIMIT 15;

-- name: revenue_by_state
-- Step 4: where are the customers? SP is Sao Paulo, the biggest state in Brazil.
SELECT
    state,
    COUNT(*)                                  AS orders,
    ROUND(SUM(product_revenue), 0)            AS revenue,
    ROUND(AVG(product_revenue), 2)            AS avg_order_value,
    ROUND(AVG(delivery_days), 1)              AS avg_delivery_days
FROM order_facts
GROUP BY state
ORDER BY revenue DESC;

-- name: delivery_vs_review
-- Step 5: does late delivery hurt reviews? This is the insight to lead with in an interview.
SELECT
    CASE WHEN is_late = 1 THEN 'Late' ELSE 'On time' END    AS delivery,
    COUNT(*)                                                AS orders,
    ROUND(AVG(review_score), 2)                             AS avg_review,
    ROUND(AVG(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END) * 100, 1) AS pct_bad_reviews
FROM order_facts
GROUP BY delivery;

-- name: review_by_delivery_days
-- Step 6: the same idea by how long delivery took.
SELECT
    CASE
        WHEN delivery_days <= 7  THEN '1. within a week'
        WHEN delivery_days <= 14 THEN '2. 1-2 weeks'
        WHEN delivery_days <= 21 THEN '3. 2-3 weeks'
        WHEN delivery_days <= 30 THEN '4. 3-4 weeks'
        ELSE                          '5. over a month'
    END                                     AS delivery_time,
    COUNT(*)                                AS orders,
    ROUND(AVG(review_score), 2)             AS avg_review
FROM order_facts
GROUP BY delivery_time
ORDER BY delivery_time;

-- name: payment_mix
-- Step 7: how do customers pay?
SELECT
    payment_type,
    COUNT(*)                                                AS orders,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1)      AS pct_of_orders,
    ROUND(AVG(product_revenue), 2)                          AS avg_order_value
FROM order_facts
WHERE payment_type IS NOT NULL
GROUP BY payment_type
ORDER BY orders DESC;

-- Project 3: Cohort Retention Analysis (Olist e-commerce)
-- Every block starting with "-- name:" is one query.
-- A cohort = all customers whose FIRST order was in the same month.
-- Retention = what % of a cohort ordered again 1, 2, 3... months later.
--
-- Watch out: Olist gives a new customer_id for every order.
-- The real person is customer_unique_id, so we join the customers table to get it.

-- name: setup_1_customer_orders
CREATE TABLE customer_orders AS
SELECT
    c.customer_unique_id                         AS customer,
    c.customer_state                             AS state,
    o.order_id,
    o.order_purchase_timestamp                   AS ordered_at,
    DATE_TRUNC('month', o.order_purchase_timestamp) AS order_month
FROM read_csv('data/olist_orders_dataset.csv') o
JOIN read_csv('data/olist_customers_dataset.csv') c ON o.customer_id = c.customer_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  -- the first and last few months only have a handful of orders
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';

-- name: setup_2_cohorts
-- Each customer's cohort is the month of their first order.
-- month_number = how many months after that first month an order happened (0 = same month).
CREATE TABLE cohort_activity AS
WITH first_month AS (
    SELECT customer, MIN(order_month) AS cohort_month
    FROM customer_orders
    GROUP BY customer
)
SELECT
    co.customer,
    f.cohort_month,
    co.order_month,
    DATE_DIFF('month', f.cohort_month, co.order_month) AS month_number
FROM customer_orders co
JOIN first_month f USING (customer);

-- name: repeat_rate
-- Step 1: before any cohorts, how many customers ever come back?
WITH per_customer AS (
    SELECT customer, COUNT(DISTINCT order_id) AS orders
    FROM customer_orders
    GROUP BY customer
)
SELECT
    COUNT(*)                                            AS customers,
    SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END)        AS repeat_customers,
    ROUND(AVG(CASE WHEN orders >= 2 THEN 1 ELSE 0 END) * 100, 2) AS repeat_rate_pct
FROM per_customer;

-- name: cohort_sizes
-- Step 2: how many new customers did each month bring in?
SELECT
    cohort_month,
    COUNT(DISTINCT customer) AS new_customers
FROM cohort_activity
GROUP BY cohort_month
ORDER BY cohort_month;

-- name: retention_table
-- Step 3: the classic cohort table, in long format (one row per cohort x month).
-- The dashboard pivots this into a heatmap.
WITH sizes AS (
    SELECT cohort_month, COUNT(DISTINCT customer) AS cohort_size
    FROM cohort_activity
    GROUP BY cohort_month
),
active AS (
    SELECT cohort_month, month_number, COUNT(DISTINCT customer) AS active_customers
    FROM cohort_activity
    WHERE month_number BETWEEN 1 AND 12
    GROUP BY cohort_month, month_number
)
SELECT
    STRFTIME(a.cohort_month, '%Y-%m')              AS cohort,
    a.month_number,
    s.cohort_size,
    a.active_customers,
    ROUND(a.active_customers * 100.0 / s.cohort_size, 2) AS retention_pct
FROM active a
JOIN sizes s USING (cohort_month)
ORDER BY cohort, month_number;

-- name: average_retention_curve
-- Step 4: average retention across all cohorts for month 1, 2, 3...
-- Only cohorts old enough to have reached that month are counted.
WITH sizes AS (
    SELECT cohort_month, COUNT(DISTINCT customer) AS cohort_size
    FROM cohort_activity
    GROUP BY cohort_month
),
months AS (
    SELECT s.cohort_month, s.cohort_size, m.month_number
    FROM sizes s
    CROSS JOIN range(1, 13) AS m(month_number)
    WHERE s.cohort_month + TO_MONTHS(CAST(m.month_number AS INTEGER)) <= DATE '2018-08-01'
),
active AS (
    SELECT cohort_month, month_number, COUNT(DISTINCT customer) AS active_customers
    FROM cohort_activity
    GROUP BY cohort_month, month_number
)
SELECT
    m.month_number,
    COUNT(*)                                                            AS cohorts_counted,
    ROUND(SUM(COALESCE(a.active_customers, 0)) * 100.0 / SUM(m.cohort_size), 2) AS avg_retention_pct
FROM months m
LEFT JOIN active a USING (cohort_month, month_number)
GROUP BY m.month_number
ORDER BY m.month_number;

-- name: days_to_second_order
-- Step 5: for people who do come back, how long does it take?
WITH numbered AS (
    SELECT
        customer,
        ordered_at,
        ROW_NUMBER() OVER (PARTITION BY customer ORDER BY ordered_at) AS order_number
    FROM customer_orders
),
gaps AS (
    SELECT
        f.customer,
        DATE_DIFF('day', f.ordered_at, s.ordered_at) AS days_between
    FROM numbered f
    JOIN numbered s ON f.customer = s.customer AND f.order_number = 1 AND s.order_number = 2
)
SELECT
    COUNT(*)                                       AS customers_with_2nd_order,
    SUM(CASE WHEN days_between = 0 THEN 1 ELSE 0 END) AS same_day,
    MEDIAN(days_between)                           AS median_days,
    ROUND(AVG(days_between), 0)                    AS avg_days,
    SUM(CASE WHEN days_between <= 30 THEN 1 ELSE 0 END) AS within_30_days
FROM gaps;

-- name: repeat_rate_by_state
-- Step 6: do some states come back more? (states with 1,000+ customers)
WITH per_customer AS (
    SELECT customer, ANY_VALUE(state) AS state, COUNT(DISTINCT order_id) AS orders
    FROM customer_orders
    GROUP BY customer
)
SELECT
    state,
    COUNT(*)                                                     AS customers,
    ROUND(AVG(CASE WHEN orders >= 2 THEN 1 ELSE 0 END) * 100, 2) AS repeat_rate_pct
FROM per_customer
GROUP BY state
HAVING COUNT(*) >= 1000
ORDER BY repeat_rate_pct DESC;

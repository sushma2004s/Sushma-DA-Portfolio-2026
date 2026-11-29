-- Project 4: Customer Segmentation with RFM
-- Every block starting with "-- name:" is one query.
-- RFM scores every customer on three things:
--   Recency   = days since their last order (lower is better)
--   Frequency = how many orders they placed
--   Monetary  = how much they spent in total

-- name: setup_1_load_raw
CREATE TABLE raw_sales AS
SELECT *
FROM read_csv('data/data.csv', types = {'CustomerID': 'VARCHAR', 'InvoiceNo': 'VARCHAR'});

-- name: setup_2_clean_sales
-- Keep real purchases only:
--   no CustomerID      -> we can't segment someone we can't identify
--   InvoiceNo 'C...'   -> cancellations
--   Quantity or price <= 0 -> returns and adjustments
CREATE TABLE sales AS
SELECT
    InvoiceNo                                       AS invoice_no,
    CustomerID                                      AS customer_id,
    Country                                         AS country,
    strptime(InvoiceDate, '%m/%d/%Y %H:%M')         AS invoice_date,
    Quantity * UnitPrice                            AS line_total
FROM raw_sales
WHERE CustomerID IS NOT NULL
  AND InvoiceNo NOT LIKE 'C%'
  AND Quantity > 0
  AND UnitPrice > 0;

-- name: setup_3_rfm
-- One row per customer with R, F and M, then a 1-5 score for each using NTILE.
-- NTILE(5) splits customers into 5 equal groups. 5 = best.
-- customer_id is a tie-breaker so you get the same answer every run.
CREATE TABLE rfm AS
WITH per_customer AS (
    SELECT
        customer_id,
        ANY_VALUE(country)                                              AS country,
        DATE_DIFF('day', MAX(invoice_date), (SELECT MAX(invoice_date) FROM sales)) AS recency_days,
        COUNT(DISTINCT invoice_no)                                      AS frequency,
        ROUND(SUM(line_total), 2)                                       AS monetary
    FROM sales
    GROUP BY customer_id
),
scored AS (
    SELECT
        *,
        NTILE(5) OVER (ORDER BY recency_days DESC, customer_id) AS r_score,  -- most recent get 5
        NTILE(5) OVER (ORDER BY frequency, customer_id)        AS f_score,
        NTILE(5) OVER (ORDER BY monetary, customer_id)         AS m_score
    FROM per_customer
)
SELECT
    *,
    CASE
        WHEN r_score >= 4 AND f_score >= 4                  THEN '1. Champions'
        WHEN f_score >= 4                                   THEN '2. Loyal but slipping'
        WHEN r_score >= 4 AND f_score <= 2                  THEN '3. New customers'
        WHEN r_score >= 3                                   THEN '4. Need attention'
        WHEN r_score <= 2 AND m_score >= 4                  THEN '5. Big spenders at risk'
        ELSE                                                     '6. Lost'
    END AS segment
FROM scored;

-- name: cleaning_check
-- Step 1: how much did the cleaning rules remove? Always report this.
SELECT
    (SELECT COUNT(*) FROM raw_sales)                                AS raw_rows,
    (SELECT COUNT(*) FROM raw_sales WHERE CustomerID IS NULL)       AS no_customer_id,
    (SELECT COUNT(*) FROM raw_sales WHERE InvoiceNo LIKE 'C%')      AS cancellations,
    (SELECT COUNT(*) FROM sales)                                    AS clean_rows,
    (SELECT COUNT(DISTINCT customer_id) FROM sales)                 AS customers,
    (SELECT MIN(invoice_date)::DATE FROM sales)                     AS first_day,
    (SELECT MAX(invoice_date)::DATE FROM sales)                     AS last_day;

-- name: rfm_sample
-- Step 2: what the RFM table looks like for the top spenders.
SELECT customer_id, country, recency_days, frequency, monetary, r_score, f_score, m_score, segment
FROM rfm
ORDER BY monetary DESC
LIMIT 10;

-- name: segment_summary
-- Step 3: the slide your manager wants. How big is each segment and how much is it worth?
SELECT
    segment,
    COUNT(*)                                                   AS customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1)         AS pct_of_customers,
    ROUND(SUM(monetary), 0)                                    AS revenue,
    ROUND(SUM(monetary) * 100.0 / SUM(SUM(monetary)) OVER (), 1) AS pct_of_revenue,
    ROUND(AVG(recency_days), 0)                                AS avg_days_since_last_order,
    ROUND(AVG(frequency), 1)                                   AS avg_orders
FROM rfm
GROUP BY segment
ORDER BY segment;

-- name: pareto_check
-- Step 4: do the top 20% of customers bring in 80% of revenue?
WITH ranked AS (
    SELECT monetary, NTILE(5) OVER (ORDER BY monetary DESC, customer_id) AS spend_group
    FROM rfm
)
SELECT
    spend_group                                                AS spend_group_1_is_top_20pct,
    COUNT(*)                                                   AS customers,
    ROUND(SUM(monetary) * 100.0 / SUM(SUM(monetary)) OVER (), 1) AS pct_of_revenue
FROM ranked
GROUP BY spend_group
ORDER BY spend_group;

-- name: segments_by_country
-- Step 5: outside the UK, which countries have the most Champions?
SELECT
    country,
    COUNT(*)                                                   AS customers,
    SUM(CASE WHEN segment = '1. Champions' THEN 1 ELSE 0 END)  AS champions,
    ROUND(SUM(monetary), 0)                                    AS revenue
FROM rfm
WHERE country <> 'United Kingdom'
GROUP BY country
ORDER BY revenue DESC
LIMIT 10;

-- name: at_risk_customers
-- Step 6: the list marketing would actually use. Big spenders who've gone quiet.
SELECT customer_id, country, recency_days, frequency, monetary
FROM rfm
WHERE segment = '5. Big spenders at risk'
ORDER BY monetary DESC
LIMIT 20;

-- Project 9: End-to-End Data Cleaning (Cafe Sales)
-- Every block starting with "-- name:" is one query.
-- The setup_ queries run in order and build three tables:
--   raw_sales   -> the file exactly as it came, every column as text
--   typed_sales -> text turned into numbers and dates, junk values turned into NULL
--   filled_sales -> missing values filled in where we can work them out
--   clean_sales -> only the rows that are now complete

-- name: setup_1_load_raw
-- Load everything as text (all_varchar) so nothing gets silently dropped or guessed.
CREATE TABLE raw_sales AS
SELECT *
FROM read_csv('data/dirty_cafe_sales.csv', all_varchar = true);

-- name: setup_2_typed
-- NULLIF turns placeholder junk ('ERROR', 'UNKNOWN', '') into a real NULL.
-- TRY_CAST returns NULL instead of crashing when a value can't be converted.
CREATE TABLE typed_sales AS
SELECT
    "Transaction ID"                                                    AS transaction_id,
    NULLIF(NULLIF(NULLIF(TRIM(Item), 'ERROR'), 'UNKNOWN'), '')          AS item,
    TRY_CAST(Quantity AS INTEGER)                                       AS quantity,
    TRY_CAST("Price Per Unit" AS DOUBLE)                                AS unit_price,
    TRY_CAST("Total Spent" AS DOUBLE)                                   AS total_spent,
    NULLIF(NULLIF(NULLIF(TRIM("Payment Method"), 'ERROR'), 'UNKNOWN'), '') AS payment_method,
    NULLIF(NULLIF(NULLIF(TRIM(Location), 'ERROR'), 'UNKNOWN'), '')      AS location,
    TRY_CAST("Transaction Date" AS DATE)                                AS sale_date
FROM raw_sales;

-- name: setup_3_menu
-- Each item always sells at one price, so we can build a menu from the good rows.
-- MODE picks the most common price for each item.
CREATE TABLE menu AS
SELECT
    item,
    MODE(unit_price)            AS menu_price,
    COUNT(DISTINCT unit_price)  AS prices_seen
FROM typed_sales
WHERE item IS NOT NULL AND unit_price IS NOT NULL
GROUP BY item;

-- name: setup_4_filled
-- Fill gaps using simple maths: total = quantity x price.
-- Item is only filled from price when exactly one menu item has that price.
CREATE TABLE filled_sales AS
WITH unique_prices AS (
    SELECT menu_price, ANY_VALUE(item) AS item
    FROM menu
    GROUP BY menu_price
    HAVING COUNT(*) = 1
),
step1 AS (
    SELECT
        t.transaction_id,
        t.item,
        t.quantity,
        COALESCE(t.unit_price, m.menu_price, t.total_spent / NULLIF(t.quantity, 0)) AS unit_price,
        t.total_spent,
        t.payment_method,
        t.location,
        t.sale_date
    FROM typed_sales t
    LEFT JOIN menu m ON t.item = m.item
),
step2 AS (
    SELECT
        transaction_id,
        COALESCE(s.item, u.item)                                        AS item,
        COALESCE(quantity, CAST(ROUND(total_spent / NULLIF(s.unit_price, 0)) AS INTEGER)) AS quantity,
        s.unit_price,
        COALESCE(total_spent, quantity * s.unit_price)                  AS total_spent,
        COALESCE(payment_method, 'Not recorded')                        AS payment_method,
        COALESCE(location, 'Not recorded')                              AS location,
        sale_date
    FROM step1 s
    LEFT JOIN unique_prices u ON s.unit_price = u.menu_price
)
SELECT * FROM step2;

-- name: setup_5_clean
-- Keep only rows where every important field is now known.
CREATE TABLE clean_sales AS
SELECT *
FROM filled_sales
WHERE item IS NOT NULL
  AND quantity IS NOT NULL
  AND unit_price IS NOT NULL
  AND total_spent IS NOT NULL
  AND sale_date IS NOT NULL;

-- name: raw_problems_by_column
-- Step 1: profile the raw file. How many values are missing or junk in each column?
-- UNPIVOT turns columns into rows so one GROUP BY can check all of them.
-- COALESCE(..., '') first, because UNPIVOT skips NULLs and we want to count them.
SELECT
    column_name,
    SUM(CASE WHEN TRIM(val) = '' THEN 1 ELSE 0 END)                AS blank,
    SUM(CASE WHEN val = 'ERROR' THEN 1 ELSE 0 END)                 AS error_text,
    SUM(CASE WHEN val = 'UNKNOWN' THEN 1 ELSE 0 END)               AS unknown_text,
    ROUND(SUM(CASE WHEN TRIM(val) IN ('', 'ERROR', 'UNKNOWN') THEN 1 ELSE 0 END)
          * 100.0 / COUNT(*), 1)                                   AS pct_bad
FROM (
    UNPIVOT (SELECT COALESCE(COLUMNS(*), '') FROM raw_sales)
    ON COLUMNS(*) INTO NAME column_name VALUE val
)
GROUP BY column_name
ORDER BY pct_bad DESC;

-- name: duplicate_ids
-- Step 2: is every transaction ID unique?
SELECT
    COUNT(*)                                    AS rows,
    COUNT(DISTINCT "Transaction ID")            AS unique_ids,
    COUNT(*) - COUNT(DISTINCT "Transaction ID") AS duplicates
FROM raw_sales;

-- name: menu_prices
-- Step 3: confirm each item has a single price. This is what lets us fill gaps.
SELECT item, menu_price, prices_seen
FROM menu
ORDER BY menu_price DESC;

-- name: cleaning_summary
-- Step 4: how many rows did we keep after cleaning?
SELECT
    (SELECT COUNT(*) FROM raw_sales)                                    AS raw_rows,
    (SELECT COUNT(*) FROM clean_sales)                                  AS clean_rows,
    (SELECT COUNT(*) FROM raw_sales) - (SELECT COUNT(*) FROM clean_sales) AS dropped_rows,
    ROUND((SELECT COUNT(*) FROM clean_sales) * 100.0 / (SELECT COUNT(*) FROM raw_sales), 1) AS pct_kept;

-- name: before_after
-- Step 5: missing values per column, before and after filling the gaps.
-- Rows still missing something after filling are the ones we drop.
WITH before AS (
    SELECT
        SUM(CASE WHEN item IS NULL THEN 1 ELSE 0 END)        AS item,
        SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END)    AS quantity,
        SUM(CASE WHEN unit_price IS NULL THEN 1 ELSE 0 END)  AS unit_price,
        SUM(CASE WHEN total_spent IS NULL THEN 1 ELSE 0 END) AS total_spent,
        SUM(CASE WHEN sale_date IS NULL THEN 1 ELSE 0 END)   AS sale_date
    FROM typed_sales
),
after AS (
    SELECT
        SUM(CASE WHEN item IS NULL THEN 1 ELSE 0 END)        AS item,
        SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END)    AS quantity,
        SUM(CASE WHEN unit_price IS NULL THEN 1 ELSE 0 END)  AS unit_price,
        SUM(CASE WHEN total_spent IS NULL THEN 1 ELSE 0 END) AS total_spent,
        SUM(CASE WHEN sale_date IS NULL THEN 1 ELSE 0 END)   AS sale_date
    FROM filled_sales
)
SELECT b.column_name, b.missing AS missing_before, a.missing AS missing_after
FROM (UNPIVOT before ON COLUMNS(*) INTO NAME column_name VALUE missing) b
JOIN (UNPIVOT after  ON COLUMNS(*) INTO NAME column_name VALUE missing) a USING (column_name)
ORDER BY missing_before DESC;

-- name: revenue_by_item
-- Step 6: now the data can be trusted, answer a business question.
SELECT
    item,
    SUM(quantity)               AS units_sold,
    ROUND(SUM(total_spent), 0)  AS revenue,
    ROUND(SUM(total_spent) * 100.0 / SUM(SUM(total_spent)) OVER (), 1) AS pct_of_revenue
FROM clean_sales
GROUP BY item
ORDER BY revenue DESC;

-- name: revenue_by_month
SELECT
    DATE_TRUNC('month', sale_date)  AS month,
    COUNT(*)                        AS transactions,
    ROUND(SUM(total_spent), 0)      AS revenue
FROM clean_sales
GROUP BY month
ORDER BY month;

-- name: payment_and_location
-- How do people pay, and where do they eat? 'Not recorded' shows how much is still unknown.
SELECT
    payment_method,
    location,
    COUNT(*) AS transactions
FROM clean_sales
GROUP BY payment_method, location
ORDER BY transactions DESC;

-- name: clean_rows
-- The finished, clean table. The dashboard lets you download this as a CSV.
SELECT *
FROM clean_sales
ORDER BY sale_date, transaction_id;

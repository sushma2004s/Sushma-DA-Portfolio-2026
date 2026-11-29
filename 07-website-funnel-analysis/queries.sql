-- Project 7: Website Funnel Analysis
-- Every block starting with "-- name:" is one query.
-- The data comes as 5 files: one list of users, and one list per page they reached.
-- setup_ builds one row per user with a 1/0 flag for each funnel step.

-- name: setup_load_funnel
CREATE TABLE funnel AS
SELECT
    u.user_id,
    u.date                                         AS visit_date,
    u.device,
    u.sex,
    CASE WHEN h.user_id IS NOT NULL THEN 1 ELSE 0 END AS reached_home,
    CASE WHEN s.user_id IS NOT NULL THEN 1 ELSE 0 END AS reached_search,
    CASE WHEN p.user_id IS NOT NULL THEN 1 ELSE 0 END AS reached_payment,
    CASE WHEN c.user_id IS NOT NULL THEN 1 ELSE 0 END AS purchased
FROM read_csv('data/user_table.csv') u
LEFT JOIN read_csv('data/home_page_table.csv') h                 ON u.user_id = h.user_id
LEFT JOIN read_csv('data/search_page_table.csv') s               ON u.user_id = s.user_id
LEFT JOIN read_csv('data/payment_page_table.csv') p              ON u.user_id = p.user_id
LEFT JOIN read_csv('data/payment_confirmation_table.csv') c      ON u.user_id = c.user_id;

-- name: funnel_overview
-- Step 1: how many users reach each step, and what % move on from the step before?
WITH steps AS (
    SELECT 1 AS step, 'Home page' AS page,    SUM(reached_home)    AS users FROM funnel
    UNION ALL SELECT 2, 'Search page',         SUM(reached_search)          FROM funnel
    UNION ALL SELECT 3, 'Payment page',        SUM(reached_payment)         FROM funnel
    UNION ALL SELECT 4, 'Purchase confirmed',  SUM(purchased)               FROM funnel
)
SELECT
    step,
    page,
    users,
    ROUND(users * 100.0 / LAG(users) OVER (ORDER BY step), 1)         AS pct_from_previous_step,
    ROUND(users * 100.0 / FIRST_VALUE(users) OVER (ORDER BY step), 2) AS pct_of_all_visitors
FROM steps
ORDER BY step;

-- name: biggest_drop
-- Step 2: which step loses the most people? LAG compares each step with the one before.
WITH steps AS (
    SELECT 1 AS step, 'Home page' AS page,    SUM(reached_home)    AS users FROM funnel
    UNION ALL SELECT 2, 'Search page',         SUM(reached_search)          FROM funnel
    UNION ALL SELECT 3, 'Payment page',        SUM(reached_payment)         FROM funnel
    UNION ALL SELECT 4, 'Purchase confirmed',  SUM(purchased)               FROM funnel
)
SELECT
    LAG(page) OVER (ORDER BY step) || ' -> ' || page   AS transition,
    LAG(users) OVER (ORDER BY step) - users            AS users_lost
FROM steps
QUALIFY users_lost IS NOT NULL
ORDER BY users_lost DESC;

-- name: funnel_by_device
-- Step 3: is the funnel different on desktop and mobile?
SELECT
    device,
    COUNT(*)                                                           AS visitors,
    ROUND(SUM(reached_search)  * 100.0 / SUM(reached_home), 1)         AS home_to_search_pct,
    ROUND(SUM(reached_payment) * 100.0 / SUM(reached_search), 1)       AS search_to_payment_pct,
    ROUND(SUM(purchased)       * 100.0 / SUM(reached_payment), 1)      AS payment_to_purchase_pct,
    ROUND(SUM(purchased)       * 100.0 / COUNT(*), 2)                  AS overall_conversion_pct
FROM funnel
GROUP BY device
ORDER BY overall_conversion_pct DESC;

-- name: funnel_by_sex
SELECT
    sex,
    COUNT(*)                                                           AS visitors,
    ROUND(SUM(reached_search)  * 100.0 / SUM(reached_home), 1)         AS home_to_search_pct,
    ROUND(SUM(reached_payment) * 100.0 / SUM(reached_search), 1)       AS search_to_payment_pct,
    ROUND(SUM(purchased)       * 100.0 / SUM(reached_payment), 1)      AS payment_to_purchase_pct,
    ROUND(SUM(purchased)       * 100.0 / COUNT(*), 2)                  AS overall_conversion_pct
FROM funnel
GROUP BY sex
ORDER BY overall_conversion_pct DESC;

-- name: funnel_by_month
-- Step 4: did something change over time? Watch the search step.
SELECT
    DATE_TRUNC('month', visit_date)                                    AS month,
    COUNT(*)                                                           AS visitors,
    ROUND(SUM(reached_search)  * 100.0 / COUNT(*), 1)                  AS home_to_search_pct,
    ROUND(SUM(reached_payment) * 100.0 / SUM(reached_search), 1)       AS search_to_payment_pct,
    ROUND(SUM(purchased)       * 100.0 / COUNT(*), 2)                  AS overall_conversion_pct
FROM funnel
GROUP BY month
ORDER BY month;

-- name: monthly_by_device
-- Step 5: split the monthly trend by device to find where the change came from.
SELECT
    DATE_TRUNC('month', visit_date)                                    AS month,
    device,
    ROUND(SUM(reached_search)  * 100.0 / COUNT(*), 1)                  AS home_to_search_pct,
    ROUND(SUM(reached_payment) * 100.0 / SUM(reached_search), 1)       AS search_to_payment_pct
FROM funnel
GROUP BY month, device
ORDER BY device, month;

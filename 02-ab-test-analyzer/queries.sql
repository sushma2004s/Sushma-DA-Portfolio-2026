-- Project 2: A/B Test Results Analyzer
-- Every block starting with "-- name:" is one query.
-- The test: a company showed real ads to most users ("ad" group) and a public service
-- announcement to a small control group ("psa"). Did the ads make more people buy?

-- name: setup_load_test
CREATE TABLE ab_test AS
SELECT
    "user id"          AS user_id,
    "test group"       AS test_group,
    CASE WHEN converted THEN 1 ELSE 0 END AS converted,   -- 1 = bought, 0 = didn't
    "total ads"        AS ads_seen,
    "most ads day"     AS most_ads_day,
    "most ads hour"    AS most_ads_hour
FROM read_csv('data/marketing_AB.csv');

-- name: sanity_checks
-- Step 1: check the test before reading results.
-- Any user in both groups? How big is each group? (A 96/4 split is on purpose here.)
SELECT
    COUNT(*)                                                     AS rows,
    COUNT(DISTINCT user_id)                                      AS unique_users,
    (SELECT COUNT(*) FROM (SELECT user_id FROM ab_test GROUP BY user_id
                           HAVING COUNT(DISTINCT test_group) > 1)) AS users_in_both_groups,
    ROUND(AVG(CASE WHEN test_group = 'ad' THEN 1 ELSE 0 END) * 100, 1) AS pct_in_ad_group
FROM ab_test;

-- name: results
-- Step 2: conversion rate in each group.
SELECT
    test_group,
    COUNT(*)                            AS users,
    SUM(converted)                      AS conversions,
    ROUND(AVG(converted) * 100, 3)      AS conversion_rate_pct
FROM ab_test
GROUP BY test_group
ORDER BY test_group;

-- name: significance_test
-- Step 3: is the difference real or luck? A two-proportion z-test, written in plain SQL.
--   pooled rate = conversions in both groups / users in both groups
--   standard error = SQRT(p x (1 - p) x (1/n_ad + 1/n_psa))
--   z = (rate_ad - rate_psa) / standard error
-- Rule of thumb: |z| above 1.96 means significant at 95% confidence. The dashboard adds the p-value.
WITH g AS (
    SELECT
        SUM(CASE WHEN test_group = 'ad'  THEN 1 ELSE 0 END)          AS n_ad,
        SUM(CASE WHEN test_group = 'psa' THEN 1 ELSE 0 END)          AS n_psa,
        SUM(CASE WHEN test_group = 'ad'  THEN converted ELSE 0 END)  AS conv_ad,
        SUM(CASE WHEN test_group = 'psa' THEN converted ELSE 0 END)  AS conv_psa
    FROM ab_test
),
rates AS (
    SELECT *,
        conv_ad  * 1.0 / n_ad                    AS rate_ad,
        conv_psa * 1.0 / n_psa                   AS rate_psa,
        (conv_ad + conv_psa) * 1.0 / (n_ad + n_psa) AS pooled_rate
    FROM g
)
SELECT
    ROUND(rate_ad * 100, 3)                                   AS ad_rate_pct,
    ROUND(rate_psa * 100, 3)                                  AS psa_rate_pct,
    ROUND((rate_ad - rate_psa) / rate_psa * 100, 1)           AS relative_lift_pct,
    ROUND((rate_ad - rate_psa)
          / SQRT(pooled_rate * (1 - pooled_rate) * (1.0 / n_ad + 1.0 / n_psa)), 2) AS z_score,
    ROUND((rate_ad - rate_psa) * n_ad, 0)                     AS extra_conversions_from_ads
FROM rates;

-- name: by_day
-- Step 4: does the effect depend on the day users saw the most ads?
SELECT
    most_ads_day,
    ROUND(AVG(CASE WHEN test_group = 'ad'  THEN converted END) * 100, 2) AS ad_rate_pct,
    ROUND(AVG(CASE WHEN test_group = 'psa' THEN converted END) * 100, 2) AS psa_rate_pct,
    COUNT(*)                                                           AS users
FROM ab_test
GROUP BY most_ads_day
ORDER BY CASE most_ads_day WHEN 'Monday' THEN 1 WHEN 'Tuesday' THEN 2 WHEN 'Wednesday' THEN 3
         WHEN 'Thursday' THEN 4 WHEN 'Friday' THEN 5 WHEN 'Saturday' THEN 6 ELSE 7 END;

-- name: by_hour
-- Step 5: what hour of the day converts best? (ad group only)
SELECT
    most_ads_hour                       AS hour,
    COUNT(*)                            AS users,
    ROUND(AVG(converted) * 100, 2)      AS conversion_rate_pct
FROM ab_test
WHERE test_group = 'ad'
GROUP BY most_ads_hour
ORDER BY most_ads_hour;

-- name: by_ads_seen
-- Step 6: do more ads mean more sales? Compare both groups at each exposure level.
SELECT
    CASE
        WHEN ads_seen < 10  THEN '1. under 10'
        WHEN ads_seen < 50  THEN '2. 10-49'
        WHEN ads_seen < 100 THEN '3. 50-99'
        WHEN ads_seen < 200 THEN '4. 100-199'
        ELSE                     '5. 200+'
    END                                                               AS ads_seen_band,
    ROUND(AVG(CASE WHEN test_group = 'ad'  THEN converted END) * 100, 2) AS ad_rate_pct,
    ROUND(AVG(CASE WHEN test_group = 'psa' THEN converted END) * 100, 2) AS psa_rate_pct,
    COUNT(*)                                                          AS users
FROM ab_test
GROUP BY ads_seen_band
ORDER BY ads_seen_band;

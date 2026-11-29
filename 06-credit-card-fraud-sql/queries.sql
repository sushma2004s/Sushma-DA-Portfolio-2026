-- Project 6: Credit Card Fraud Detection in SQL
-- Every block starting with "-- name:" is one query.
-- About the data: 284,807 card transactions over 2 days. Class = 1 means fraud.
-- V1 to V28 are hidden features (the bank anonymised them), so we can't know what they mean,
-- but we can still measure which ones separate fraud from normal transactions.

-- name: setup_load_transactions
CREATE TABLE transactions AS
SELECT
    *,
    -- Time is seconds since the first transaction, so this is hours from the start, wrapped to 0-23.
    -- It's close to time of day but hour 0 is not exactly midnight.
    CAST(FLOOR(Time / 3600) % 24 AS INTEGER) AS hour_of_day
FROM read_csv('data/creditcard.csv');

-- name: setup_score_transactions
-- A simple points system: one point for each warning sign. 2 or more points = flagged.
-- The thresholds come from the signal_strength query below. Try changing them.
CREATE TABLE scored AS
SELECT
    *,
    (CASE WHEN V14 < -4 THEN 1 ELSE 0 END)
  + (CASE WHEN V12 < -4 THEN 1 ELSE 0 END)
  + (CASE WHEN V10 < -3 THEN 1 ELSE 0 END)
  + (CASE WHEN V17 < -3 THEN 1 ELSE 0 END) AS risk_points
FROM transactions;

-- name: overview
-- Step 1: how rare is fraud? This is why "accuracy" is a useless metric here.
SELECT
    COUNT(*)                                AS transactions,
    SUM(Class)                              AS fraud_transactions,
    ROUND(AVG(Class) * 100, 3)              AS fraud_rate_pct,
    ROUND(SUM(CASE WHEN Class = 1 THEN Amount ELSE 0 END), 0) AS fraud_amount
FROM transactions;

-- name: amount_by_class
-- Step 2: are fraud transactions bigger or smaller than normal ones?
SELECT
    CASE WHEN Class = 1 THEN 'Fraud' ELSE 'Normal' END AS transaction_type,
    COUNT(*)                                AS transactions,
    ROUND(AVG(Amount), 2)                   AS avg_amount,
    ROUND(MEDIAN(Amount), 2)                AS median_amount,
    MAX(Amount)                             AS max_amount
FROM transactions
GROUP BY transaction_type;

-- name: fraud_by_amount_band
-- Step 3: fraud rate inside each amount band.
SELECT
    CASE
        WHEN Amount < 1    THEN '1. under $1'
        WHEN Amount < 10   THEN '2. $1-9'
        WHEN Amount < 100  THEN '3. $10-99'
        WHEN Amount < 500  THEN '4. $100-499'
        ELSE                    '5. $500+'
    END                                     AS amount_band,
    COUNT(*)                                AS transactions,
    SUM(Class)                              AS fraud_transactions,
    ROUND(AVG(Class) * 100, 3)              AS fraud_rate_pct
FROM transactions
GROUP BY amount_band
ORDER BY amount_band;

-- name: fraud_by_hour
-- Step 4: when does fraud happen? Normal shopping drops overnight, fraud doesn't.
SELECT
    hour_of_day,
    COUNT(*)                                AS transactions,
    SUM(Class)                              AS fraud_transactions,
    ROUND(AVG(Class) * 100, 3)              AS fraud_rate_pct
FROM transactions
GROUP BY hour_of_day
ORDER BY hour_of_day;

-- name: signal_strength
-- Step 5: which hidden features look most different for fraud?
-- A big gap between the two averages means a useful warning sign.
SELECT 'V14' AS feature,
       ROUND(AVG(CASE WHEN Class = 1 THEN V14 END), 2) AS avg_fraud,
       ROUND(AVG(CASE WHEN Class = 0 THEN V14 END), 2) AS avg_normal
FROM transactions
UNION ALL SELECT 'V12', ROUND(AVG(CASE WHEN Class = 1 THEN V12 END), 2), ROUND(AVG(CASE WHEN Class = 0 THEN V12 END), 2) FROM transactions
UNION ALL SELECT 'V10', ROUND(AVG(CASE WHEN Class = 1 THEN V10 END), 2), ROUND(AVG(CASE WHEN Class = 0 THEN V10 END), 2) FROM transactions
UNION ALL SELECT 'V17', ROUND(AVG(CASE WHEN Class = 1 THEN V17 END), 2), ROUND(AVG(CASE WHEN Class = 0 THEN V17 END), 2) FROM transactions
UNION ALL SELECT 'V4',  ROUND(AVG(CASE WHEN Class = 1 THEN V4  END), 2), ROUND(AVG(CASE WHEN Class = 0 THEN V4  END), 2) FROM transactions
UNION ALL SELECT 'V1',  ROUND(AVG(CASE WHEN Class = 1 THEN V1  END), 2), ROUND(AVG(CASE WHEN Class = 0 THEN V1  END), 2) FROM transactions
ORDER BY ABS(avg_fraud - avg_normal) DESC;

-- name: risk_points_breakdown
-- Step 6: how many transactions get 0, 1, 2, 3 or 4 points, and how many of them are fraud?
SELECT
    risk_points,
    COUNT(*)                                AS transactions,
    SUM(Class)                              AS fraud_transactions,
    ROUND(AVG(Class) * 100, 2)              AS fraud_rate_pct
FROM scored
GROUP BY risk_points
ORDER BY risk_points;

-- name: confusion_matrix
-- Step 7: grade the rule (flag when risk_points >= 2) like a real model.
--   caught     = fraud we flagged (true positive)
--   missed     = fraud we let through (false negative)
--   false alarm = normal transactions we flagged (false positive)
SELECT
    SUM(CASE WHEN risk_points >= 2 AND Class = 1 THEN 1 ELSE 0 END) AS caught,
    SUM(CASE WHEN risk_points <  2 AND Class = 1 THEN 1 ELSE 0 END) AS missed,
    SUM(CASE WHEN risk_points >= 2 AND Class = 0 THEN 1 ELSE 0 END) AS false_alarms,
    SUM(CASE WHEN risk_points <  2 AND Class = 0 THEN 1 ELSE 0 END) AS correctly_ignored
FROM scored;

-- name: rule_scorecard
-- Step 8: precision = of everything flagged, how much was really fraud?
--         recall    = of all fraud, how much did we catch?
WITH m AS (
    SELECT
        SUM(CASE WHEN risk_points >= 2 AND Class = 1 THEN 1 ELSE 0 END) AS tp,
        SUM(CASE WHEN risk_points <  2 AND Class = 1 THEN 1 ELSE 0 END) AS fn,
        SUM(CASE WHEN risk_points >= 2 AND Class = 0 THEN 1 ELSE 0 END) AS fp,
        SUM(CASE WHEN risk_points >= 2 AND Class = 1 THEN Amount ELSE 0 END) AS amount_caught,
        SUM(CASE WHEN Class = 1 THEN Amount ELSE 0 END)                   AS amount_total
    FROM scored
)
SELECT
    ROUND(tp * 100.0 / (tp + fp), 1)        AS precision_pct,
    ROUND(tp * 100.0 / (tp + fn), 1)        AS recall_pct,
    ROUND(amount_caught * 100.0 / amount_total, 1) AS fraud_amount_caught_pct
FROM m;

-- Project 8: HR Attrition Driver Dashboard
-- Every block starting with "-- name:" is one query.
-- Attrition and OverTime load as TRUE/FALSE, so AVG(Attrition::INT) gives the attrition rate.

-- name: setup_load_employees
CREATE TABLE employees AS
SELECT *
FROM read_csv('data/WA_Fn-UseC_-HR-Employee-Attrition.csv');

-- name: overview
-- Step 1: the headline number every HR leader asks for first.
SELECT
    COUNT(*)                                   AS employees,
    SUM(Attrition::INT)                        AS left_company,
    ROUND(AVG(Attrition::INT) * 100, 1)        AS attrition_rate_pct,
    ROUND(AVG(MonthlyIncome), 0)               AS avg_monthly_income,
    ROUND(AVG(YearsAtCompany), 1)              AS avg_years_at_company
FROM employees;

-- name: by_department
-- Step 2: which department loses the most people?
SELECT
    Department                                 AS department,
    COUNT(*)                                   AS employees,
    SUM(Attrition::INT)                        AS left_company,
    ROUND(AVG(Attrition::INT) * 100, 1)        AS attrition_rate_pct
FROM employees
GROUP BY Department
ORDER BY attrition_rate_pct DESC;

-- name: by_job_role
-- Step 3: zoom in to job roles. This is where the real story usually is.
SELECT
    JobRole                                    AS job_role,
    Department                                 AS department,
    COUNT(*)                                   AS employees,
    ROUND(AVG(Attrition::INT) * 100, 1)        AS attrition_rate_pct,
    ROUND(AVG(MonthlyIncome), 0)               AS avg_monthly_income
FROM employees
GROUP BY JobRole, Department
ORDER BY attrition_rate_pct DESC;

-- name: by_overtime
-- Step 4: does working overtime push people out?
SELECT
    CASE WHEN OverTime THEN 'Works overtime' ELSE 'No overtime' END AS overtime,
    COUNT(*)                                   AS employees,
    ROUND(AVG(Attrition::INT) * 100, 1)        AS attrition_rate_pct
FROM employees
GROUP BY overtime
ORDER BY attrition_rate_pct DESC;

-- name: by_tenure
-- Step 5: when in their time at the company do people leave?
SELECT
    CASE
        WHEN YearsAtCompany <= 1  THEN '1. 0-1 years'
        WHEN YearsAtCompany <= 3  THEN '2. 2-3 years'
        WHEN YearsAtCompany <= 5  THEN '3. 4-5 years'
        WHEN YearsAtCompany <= 10 THEN '4. 6-10 years'
        ELSE                           '5. 10+ years'
    END                                        AS tenure_band,
    COUNT(*)                                   AS employees,
    ROUND(AVG(Attrition::INT) * 100, 1)        AS attrition_rate_pct
FROM employees
GROUP BY tenure_band
ORDER BY tenure_band;

-- name: by_income_band
-- Step 6: split employees into 4 equal groups by pay with NTILE, then compare.
WITH banded AS (
    SELECT *, NTILE(4) OVER (ORDER BY MonthlyIncome, EmployeeNumber) AS income_quartile
    FROM employees
)
SELECT
    income_quartile,
    MIN(MonthlyIncome)                         AS min_income,
    MAX(MonthlyIncome)                         AS max_income,
    ROUND(AVG(Attrition::INT) * 100, 1)        AS attrition_rate_pct
FROM banded
GROUP BY income_quartile
ORDER BY income_quartile;

-- name: by_job_satisfaction
-- Step 7: 1 = low satisfaction, 4 = very high.
SELECT
    JobSatisfaction                            AS job_satisfaction,
    COUNT(*)                                   AS employees,
    ROUND(AVG(Attrition::INT) * 100, 1)        AS attrition_rate_pct
FROM employees
GROUP BY JobSatisfaction
ORDER BY JobSatisfaction;

-- name: high_risk_group
-- Step 8: combine the strongest signals. Young, overtime, low pay.
SELECT
    CASE WHEN Age < 30 AND OverTime AND MonthlyIncome < 3000
         THEN 'Under 30 + overtime + under 3k income'
         ELSE 'Everyone else' END              AS employee_group,
    COUNT(*)                                   AS employees,
    ROUND(AVG(Attrition::INT) * 100, 1)        AS attrition_rate_pct
FROM employees
GROUP BY employee_group
ORDER BY attrition_rate_pct DESC;

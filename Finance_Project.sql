/* =====================================================================
   Finance Investor Analysis (SQL Server)
   Dataset : 40 investors, 24 columns (age, gender, objective, avenue, ...)
   Table   : FINANCE  (imported from Finance_data.csv using Import Flat File)
   Levels  : Basic (10) | Intermediate (10) | Advanced (6)
   ===================================================================== */

-- CREATE DATABASE FINANCE;   -- run once, then keep commented
USE FINANCE;
GO

-- Quick look at the data
SELECT TOP 5 * FROM FINANCE;


/* =====================================================================
   BASIC
   ===================================================================== */

-- B1. Count total records in the dataset
SELECT COUNT(*) AS total_records
FROM FINANCE;

-- B2. Find distinct investment avenues
SELECT DISTINCT Avenue
FROM FINANCE;

-- B3. Calculate average age by gender
-- (age * 1.0 avoids integer rounding)
SELECT gender, AVG(age * 1.0) AS avg_age
FROM FINANCE
GROUP BY gender;

-- B4. Count number of investors for each avenue
SELECT Avenue, COUNT(*) AS no_of_investors
FROM FINANCE
GROUP BY Avenue;

-- B5. Find most preferred investment option
SELECT TOP 1 Avenue, COUNT(*) AS no_of_investors
FROM FINANCE
GROUP BY Avenue
ORDER BY COUNT(*) DESC;

-- B6. Retrieve records where age < 30
SELECT *
FROM FINANCE
WHERE age < 30;

-- B7. Count investors whose objective is 'Safety'
-- NOTE: the Objective column only has Capital Appreciation, Growth and Income,
--       so this correctly returns 0.
SELECT COUNT(*) AS safety_investors
FROM FINANCE
WHERE Objective = 'Safety';

-- B8. Display top 5 most common savings objectives
-- (only 3 distinct values exist, so 3 rows are returned)
SELECT TOP 5 Savings_objectives, COUNT(*) AS cnt
FROM FINANCE
GROUP BY Savings_objectives
ORDER BY COUNT(*) DESC;

-- B9. Find number of investors choosing Fixed Deposits
SELECT COUNT(*) AS fd_investors
FROM FINANCE
WHERE Avenue = 'Fixed Deposits';

-- B10. Group investors by source of information
SELECT Source, COUNT(*) AS no_of_investors
FROM FINANCE
GROUP BY Source;


/* =====================================================================
   INTERMEDIATE
   ===================================================================== */

-- I1. Group investors by age range and investment avenue
SELECT
    CASE
        WHEN age BETWEEN 20 AND 25 THEN '20-25'
        WHEN age BETWEEN 26 AND 30 THEN '26-30'
        ELSE '31-35'
    END AS age_range,
    Avenue,
    COUNT(*) AS no_of_investors
FROM FINANCE
GROUP BY
    CASE
        WHEN age BETWEEN 20 AND 25 THEN '20-25'
        WHEN age BETWEEN 26 AND 30 THEN '26-30'
        ELSE '31-35'
    END,
    Avenue;

-- I2. Calculate percentage contribution of each avenue
SELECT Avenue,
       COUNT(*) AS no_of_investors,
       COUNT(*) * 100.0 / (SELECT COUNT(*) FROM FINANCE) AS percentage
FROM FINANCE
GROUP BY Avenue;

-- I3. Compare average age for Equity vs Fixed Deposit investors
SELECT Avenue, AVG(age * 1.0) AS avg_age
FROM FINANCE
WHERE Avenue IN ('Equity', 'Fixed Deposits')
GROUP BY Avenue;

-- I4. Identify dominant factor influencing investment decisions
SELECT TOP 1 Factor, COUNT(*) AS no_of_investors
FROM FINANCE
GROUP BY Factor
ORDER BY COUNT(*) DESC;

-- I5. Analyse purpose vs duration of investment
SELECT Purpose, Duration, COUNT(*) AS no_of_investors
FROM FINANCE
GROUP BY Purpose, Duration
ORDER BY Purpose, Duration;

-- I6. Rank investment avenues by popularity
SELECT Avenue,
       COUNT(*) AS no_of_investors,
       RANK() OVER (ORDER BY COUNT(*) DESC) AS popularity_rank
FROM FINANCE
GROUP BY Avenue
ORDER BY popularity_rank;

-- I7. Count investors monitoring investments frequently
-- Assumption: "frequently" = Weekly or Daily
SELECT COUNT(*) AS frequent_monitors
FROM FINANCE
WHERE Invest_Monitor IN ('Weekly', 'Daily');

-- I8. Relationship between objective and avenue (cross-tab counts)
SELECT Objective, Avenue, COUNT(*) AS no_of_investors
FROM FINANCE
GROUP BY Objective, Avenue
ORDER BY Objective, no_of_investors DESC;

-- I9. Identify top reason for Mutual Fund investment
SELECT TOP 1 Reason_Mutual, COUNT(*) AS no_of_investors
FROM FINANCE
GROUP BY Reason_Mutual
ORDER BY COUNT(*) DESC;
GO

-- I10. Create a view for long-term investors
-- Assumption: long-term = 3-5 years or More than 5 years
CREATE OR ALTER VIEW long_term_investors AS
SELECT *
FROM FINANCE
WHERE Duration IN ('3-5 years', 'More than 5 years');
GO

SELECT * FROM long_term_investors;
GO


/* =====================================================================
   ADVANCED
   ===================================================================== */

-- A1. CTE for investor segmentation (Young / Mid / Senior by age)
WITH segmented AS (
    SELECT *,
        CASE
            WHEN age <= 25 THEN 'Young'
            WHEN age BETWEEN 26 AND 30 THEN 'Mid'
            ELSE 'Senior'
        END AS segment
    FROM FINANCE
)
SELECT segment, COUNT(*) AS no_of_investors
FROM segmented
GROUP BY segment;

-- A2. Rank investors based on risk appetite
-- Assumption: no direct risk column, so Expect (expected return) is the proxy.
--             Higher expected return = higher risk appetite.
WITH risk AS (
    SELECT gender, age, Expect,
        CASE
            WHEN Expect = '30%-40%' THEN 3
            WHEN Expect = '20%-30%' THEN 2
            ELSE 1
        END AS risk_score
    FROM FINANCE
)
SELECT *,
       RANK() OVER (ORDER BY risk_score DESC) AS risk_rank
FROM risk;

-- A3. Hidden trends using window functions
-- Each investor's age compared with the average age of their avenue
SELECT gender, age, Avenue,
       AVG(age * 1.0) OVER (PARTITION BY Avenue) AS avenue_avg_age,
       age - AVG(age * 1.0) OVER (PARTITION BY Avenue) AS diff_from_avg
FROM FINANCE;
GO

-- A4. View for fast reporting
CREATE OR ALTER VIEW avenue_report AS
SELECT Avenue,
       COUNT(*) AS no_of_investors,
       AVG(age * 1.0) AS avg_age,
       COUNT(*) * 100.0 / (SELECT COUNT(*) FROM FINANCE) AS percentage
FROM FINANCE
GROUP BY Avenue;
GO

SELECT * FROM avenue_report;
GO

-- A5. Detect inconsistencies between objective and avenue
-- Assumptions:
--   (1) Capital Appreciation goal but chose Fixed Deposits / PPF (low growth)
--   (2) Income goal but chose Equity (income not assured, high risk)
SELECT *
FROM FINANCE
WHERE (Objective = 'Capital Appreciation' AND Avenue IN ('Fixed Deposits', 'Public Provident Fund'))
   OR (Objective = 'Income' AND Avenue = 'Equity');

-- A6. Cohort analysis based on age
-- Share of each avenue within every age cohort
WITH cohorts AS (
    SELECT *,
        CASE
            WHEN age <= 25 THEN 'Young'
            WHEN age BETWEEN 26 AND 30 THEN 'Mid'
            ELSE 'Senior'
        END AS cohort
    FROM FINANCE
)
SELECT cohort, Avenue,
       COUNT(*) AS no_of_investors,
       COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY cohort) AS pct_in_cohort
FROM cohorts
GROUP BY cohort, Avenue
ORDER BY cohort, no_of_investors DESC;

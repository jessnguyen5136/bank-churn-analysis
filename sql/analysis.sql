-- Bank Customer Churn Analysis: SQL queries
-- Table `churn` = data/churn_clean.csv (registered in the notebook with DuckDB).
-- Run in any SQL engine after loading the CSV as a table named `churn`.

-- name: q1_overall
-- Q1. Overall churn rate and deposits lost
SELECT COUNT(*)                                            AS customers,
       SUM(Exited)                                         AS churned,
       ROUND(AVG(Exited) * 100, 1)                         AS churn_rate_pct,
       ROUND(SUM(CASE WHEN Exited = 1 THEN Balance END) / 1e6, 1) AS lost_balance_m,
       ROUND(SUM(CASE WHEN Exited = 1 THEN Balance END) * 100.0 / SUM(Balance), 1) AS pct_balance_lost
FROM churn;

-- name: q2_geography
-- Q2. Churn and lost deposits by country, ranked
SELECT Geography,
       COUNT(*)                                            AS customers,
       ROUND(AVG(Exited) * 100, 1)                         AS churn_rate_pct,
       ROUND(SUM(CASE WHEN Exited = 1 THEN Balance END) / 1e6, 1) AS lost_balance_m,
       ROUND(SUM(CASE WHEN Exited = 1 THEN Balance END) * 100.0
             / SUM(SUM(CASE WHEN Exited = 1 THEN Balance END)) OVER (), 1) AS share_of_lost_pct,
       RANK() OVER (ORDER BY AVG(Exited) DESC)             AS churn_rank
FROM churn
GROUP BY Geography
ORDER BY churn_rank;

-- name: q3_age
-- Q3. Churn by age group, with share of all lost deposits
SELECT AgeGroup,
       COUNT(*)                                            AS customers,
       ROUND(AVG(Exited) * 100, 1)                         AS churn_rate_pct,
       ROUND(SUM(CASE WHEN Exited = 1 THEN Balance END) / 1e6, 1) AS lost_balance_m,
       ROUND(SUM(CASE WHEN Exited = 1 THEN Balance END) * 100.0
             / SUM(SUM(CASE WHEN Exited = 1 THEN Balance END)) OVER (), 1) AS share_of_lost_pct
FROM churn
GROUP BY AgeGroup
ORDER BY AgeGroup;

-- name: q4_products_activity
-- Q4. Churn by number of products x activity status
SELECT NumOfProducts,
       CASE WHEN IsActiveMember = 1 THEN 'Active' ELSE 'Inactive' END AS activity,
       COUNT(*)                                            AS customers,
       ROUND(AVG(Exited) * 100, 1)                         AS churn_rate_pct
FROM churn
GROUP BY 1, 2
ORDER BY 1, 2;

-- name: q5_gender_geo
-- Q5. Churn by country and gender, compared with the country average
WITH g AS (
    SELECT Geography, Gender, COUNT(*) AS customers, AVG(Exited) AS churn_rate
    FROM churn
    GROUP BY 1, 2
)
SELECT Geography, Gender, customers,
       ROUND(churn_rate * 100, 1)                          AS churn_rate_pct,
       ROUND((churn_rate - AVG(churn_rate) OVER (PARTITION BY Geography)) * 100, 1) AS vs_country_avg_pp
FROM g
ORDER BY Geography, Gender;

-- name: q6_risk_segments
-- Q6. Rule-based retention segments: size, churn and deposits at stake
WITH seg AS (
    SELECT *,
           CASE
               WHEN (Age BETWEEN 41 AND 60 AND IsActiveMember = 0) OR NumOfProducts >= 3 THEN '1. High risk'
               WHEN NumOfProducts = 2 AND IsActiveMember = 1                            THEN '3. Low risk'
               ELSE '2. Medium risk'
           END AS segment
    FROM churn
)
SELECT segment,
       COUNT(*)                                            AS customers,
       ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1)  AS share_of_customers_pct,
       ROUND(AVG(Exited) * 100, 1)                         AS churn_rate_pct,
       ROUND(SUM(CASE WHEN Exited = 1 THEN Balance END) / 1e6, 1) AS lost_balance_m,
       ROUND(SUM(CASE WHEN Exited = 1 THEN Balance END) * 100.0
             / SUM(SUM(CASE WHEN Exited = 1 THEN Balance END)) OVER (), 1) AS share_of_lost_pct,
       ROUND(SUM(CASE WHEN Exited = 0 THEN Balance END) / 1e6, 1) AS retained_balance_at_risk_m
FROM seg
GROUP BY segment
ORDER BY segment;

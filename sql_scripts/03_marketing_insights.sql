-- ==============================================================
-- FILE 3: MARKETING PERFORMANCE METRICS
-- ==============================================================
USE marketing_analytics;

-- 1. CHURN ANALYSIS (Recency-Based)
-- Categorized customers based on 'Recency' to identify retention risks.
-- Provides visibility on 'At Risk' users to facilitate targeted retention campaigns.
SELECT 
    CASE 
        WHEN recency <= 30 THEN 'Active (0-30 Days)'
        WHEN recency <= 60 THEN 'At Risk (31-60 Days)'
        ELSE 'Churned (61+ Days)'
    END AS customer_status,
    COUNT(customer_id) AS total_customers,
    CONCAT('$', FORMAT(AVG(income), 0)) AS avg_income,
    CONCAT('$', FORMAT(AVG(mnt_wines + mnt_fruits + mnt_meat_products + mnt_fish_products + mnt_sweet_products + mnt_gold_prods), 0)) AS avg_total_spend
FROM customers
GROUP BY customer_status
ORDER BY avg_total_spend DESC;

-- 2. DEMOGRAPHIC PROFITABILITY
-- Analyzed spending habits across education levels to determine the highest value demographic.
SELECT 
    e.education_level,
    CONCAT('$', FORMAT(AVG(c.mnt_wines), 0)) AS avg_wine_spend,
    CONCAT('$', FORMAT(AVG(c.mnt_gold_prods), 0)) AS avg_gold_spend,
    CONCAT('$', FORMAT(AVG(c.income), 0)) AS avg_income
FROM customers c
JOIN education_lookup e ON c.education_id = e.education_id
GROUP BY e.education_level
ORDER BY AVG(c.income) DESC;

-- 3. CAMPAIGN ENGAGEMENT
-- Evaluated the correlation between recent purchase activity and campaign acceptance rates.
SELECT 
    response AS accepted_last_campaign,
    COUNT(*) AS customer_count,
    ROUND(AVG(recency), 0) AS avg_days_since_last_buy
FROM customers
GROUP BY response;
-- ==============================================================
-- FILE 4: ADVANCED CUSTOMER SEGMENTATION (RFM)
-- ==============================================================
USE marketing_analytics;

-- 1. RFM ANALYSIS (Recency, Frequency, Monetary)
-- Implemented an RFM model to segment customers into actionable personas.
-- Utilized NTILE window functions to score users from 1 (Lowest) to 4 (Highest) across three metrics.

WITH rfm_base AS (
    SELECT 
        customer_id,
        recency,
        (num_web_purchases + num_catalog_purchases + num_store_purchases) AS frequency,
        (mnt_wines + mnt_fruits + mnt_meat_products + mnt_fish_products + mnt_sweet_products + mnt_gold_prods) AS monetary
    FROM customers
),
rfm_scores AS (
    SELECT 
        customer_id,
        NTILE(4) OVER (ORDER BY recency DESC) AS r_score,   -- 4 = Bought recently
        NTILE(4) OVER (ORDER BY frequency ASC) AS f_score,  -- 4 = Buys often
        NTILE(4) OVER (ORDER BY monetary ASC) AS m_score    -- 4 = Spends a lot
    FROM rfm_base
)
SELECT 
    CONCAT(r_score, f_score, m_score) AS rfm_cell,
    CASE 
        WHEN (r_score = 4 AND f_score = 4 AND m_score = 4) THEN 'Champions (VIP)'
        WHEN (r_score = 1) THEN 'Lost Customers'
        WHEN (f_score = 4 AND m_score = 4) THEN 'Loyal Big Spenders'
        WHEN (r_score = 4 AND m_score = 1) THEN 'New Customers'
        ELSE 'Regular Customers'
    END AS customer_segment,
    COUNT(customer_id) AS total_users
FROM rfm_scores
GROUP BY rfm_cell, customer_segment
ORDER BY total_users DESC;

-- 2. CHANNEL OPTIMIZATION
-- Compared aggregate performance of sales channels to advise on budget allocation.
SELECT 
    'Web' AS channel, SUM(num_web_purchases) AS total_sales FROM customers
UNION ALL
SELECT 
    'Store' AS channel, SUM(num_store_purchases) AS total_sales FROM customers
UNION ALL
SELECT 
    'Catalog' AS channel, SUM(num_catalog_purchases) AS total_sales FROM customers
ORDER BY total_sales DESC;

-- 3. HIGH-VALUE CUSTOMER IDENTIFICATION
-- Generated a target list of the top 5 customers by lifetime value for immediate VIP outreach.
SELECT 
    c.customer_id,
    m.status_name,
    CONCAT('$', FORMAT(c.income, 0)) as income,
    (c.mnt_wines + c.mnt_fruits + c.mnt_meat_products + c.mnt_fish_products + c.mnt_sweet_products + c.mnt_gold_prods) AS total_lifetime_value
FROM customers c
JOIN marital_status_lookup m ON c.marital_status_id = m.status_id
ORDER BY total_lifetime_value DESC
LIMIT 5;
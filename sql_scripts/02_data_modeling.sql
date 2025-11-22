-- ==============================================================
-- FILE 2: DATA CLEANING & MODELING (3NF)
-- ==============================================================
USE marketing_analytics;

-- 1. SCHEMA DESIGN (Normalization)
-- Normalized the schema to reduce data redundancy and improve integrity 
-- by extracting categorical variables into separate lookup tables.

CREATE TABLE education_lookup (
    education_id INT AUTO_INCREMENT PRIMARY KEY,
    education_level VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE marital_status_lookup (
    status_id INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(50) UNIQUE NOT NULL
);

-- Designed the main customer table with Foreign Keys to enforce referential integrity.
-- Set Foreign Key IDs to NOT NULL to guarantee every customer maps to a valid demographic.
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    year_birth INT,
    education_id INT NOT NULL,      -- Foreign Key
    marital_status_id INT NOT NULL, -- Foreign Key
    income DECIMAL(10,2),
    kidhome INT,
    teenhome INT,
    dt_customer DATE,
    recency INT,
    mnt_wines INT,
    mnt_fruits INT,
    mnt_meat_products INT,
    mnt_fish_products INT,
    mnt_sweet_products INT,
    mnt_gold_prods INT,
    num_deals_purchases INT,
    num_web_purchases INT,
    num_catalog_purchases INT,
    num_store_purchases INT,
    num_web_visits_month INT,
    response INT,
    complain INT,
    -- Constraints
    CONSTRAINT fk_education FOREIGN KEY (education_id) REFERENCES education_lookup(education_id),
    CONSTRAINT fk_marital FOREIGN KEY (marital_status_id) REFERENCES marital_status_lookup(status_id)
);

-- 2. POPULATING LOOKUP TABLES
-- Extracted unique values from the staging area. Applied TRIM() to handle 
-- "dirty" data where hidden whitespace might create duplicate categories.
INSERT IGNORE INTO education_lookup (education_level)
SELECT DISTINCT TRIM(Education) FROM staging_data WHERE Education <> '';

INSERT IGNORE INTO marital_status_lookup (status_name)
SELECT DISTINCT TRIM(Marital_Status) FROM staging_data WHERE Marital_Status <> '';

-- 3. TRANSFORMATION & LOADING
-- Performed the final load with the following cleaning logic:
-- 1. Converted income strings to DECIMAL, handling empty values as NULL.
-- 2. Parsed 'MM/DD/YYYY' string dates into standard SQL DATE format.
-- 3. Mapped text categories to their new IDs using INNER JOINs.
-- 4. Grouped by ID to deduplicate records resulting from overlapping CSV batches.

INSERT IGNORE INTO customers
SELECT 
    s.Id, 
    s.Year_Birth, 
    e.education_id,
    m.status_id,
    CAST(NULLIF(s.Income, '') AS DECIMAL(10,2)), 
    s.Kidhome, 
    s.Teenhome, 
    STR_TO_DATE(s.Dt_Customer, '%m/%d/%Y'), 
    s.Recency, 
    s.MntWines, 
    s.MntFruits, 
    s.MntMeatProducts, 
    s.MntFishProducts, 
    s.MntSweetProducts, 
    s.MntGoldProds, 
    s.NumDealsPurchases, 
    s.NumWebPurchases, 
    s.NumCatalogPurchases, 
    s.NumStorePurchases, 
    s.NumWebVisitsMonth, 
    s.Response, 
    s.Complain
FROM staging_data s
JOIN education_lookup e ON TRIM(s.Education) = e.education_level
JOIN marital_status_lookup m ON TRIM(s.Marital_Status) = m.status_name
GROUP BY s.Id; 

-- 4. CLEANUP
-- Removed the staging table as data is now secured in the production schema.
DROP TABLE staging_data;
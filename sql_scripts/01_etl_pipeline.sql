-- ==============================================================
-- FILE 1: ETL INGESTION LAYER
-- DESCRIPTION: Environment setup and raw data staging
-- ==============================================================

-- 1. DATABASE INITIALIZATION
-- Ensured a clean workspace to avoid conflicts with previous execution runs.
DROP DATABASE IF EXISTS marketing_analytics;
CREATE DATABASE marketing_analytics;
USE marketing_analytics;

-- 2. STAGING AREA CONFIGURATION
-- Created a staging table mirroring the raw CSV structure.
-- Utilized VARCHAR(50) for most columns to prevent import failures caused by 
-- format mismatches (e.g., date strings) or empty values, which are cleaned downstream.
CREATE TABLE staging_data (
    Id INT,
    Year_Birth INT,
    Education VARCHAR(50),
    Marital_Status VARCHAR(50),
    Income VARCHAR(50),      -- Imported as text to safely handle NULLs/empty strings
    Kidhome INT,
    Teenhome INT,
    Dt_Customer VARCHAR(50), -- Dates are strings in CSV; conversion handled in transformation step
    Recency INT,
    MntWines INT,
    MntFruits INT,
    MntMeatProducts INT,
    MntFishProducts INT,
    MntSweetProducts INT,
    MntGoldProds INT,
    NumDealsPurchases INT,
    NumWebPurchases INT,
    NumCatalogPurchases INT,
    NumStorePurchases INT,
    NumWebVisitsMonth INT,
    Response INT,
    Complain INT
);

-- ==============================================================
-- NOTE ON DATA LOADING STRATEGY
-- ==============================================================
-- The source data consists of two separate CSV files (partitioned data).
-- Utilized an "Append" loading strategy to consolidate records:
-- 1. Loaded the first CSV into 'staging_data'.
-- 2. Loaded the second CSV into the same 'staging_data' table without truncating.
-- This allows for cleaning and transforming the full dataset in a single pass.
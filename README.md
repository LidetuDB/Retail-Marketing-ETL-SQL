# Marketing Analytics & Customer Segmentation Project

## 📌 Project Overview
This project implements a full-cycle data engineering and analytics pipeline for a retail dataset. The goal was to transform raw, partitioned CSV data into a structured 3NF relational database to derive actionable insights regarding customer churn, demographic profitability, and marketing campaign performance.

## 🛠️ Technical Stack
*   **Database Engine:** MySQL 8.0
*   **Tools:** MySQL Workbench
*   **Techniques:** ETL (Extract, Transform, Load), Data Normalization (3NF), Window Functions (`NTILE`), CTEs, RFM Segmentation.

## 📸 Database Architecture
The system follows a **Third Normal Form (3NF)** schema to ensure data integrity and reduce redundancy. Categorical variables were extracted into lookup tables and linked via Foreign Keys.

![ER Diagram](diagrams/schema_diagram.png)

## ⚙️ Key Features & Workflow

### 1. ETL & Data Ingestion
*   **Batch Loading:** Implemented a staging environment to ingest multiple partitioned CSV files (Batch 1 & Batch 2) using an append strategy.
*   **Data Cleaning:** Utilized SQL transformation logic to handle inconsistent date formats (`STR_TO_DATE`), sanitizing string data (`TRIM`), and managing NULL values for income fields.
*   **Deduplication:** Enforced Primary Key constraints and deduplication logic during the migration from Staging to Production tables.

### 2. Advanced Analytics (SQL)
*   **RFM Segmentation:** Categorized customers into "Champions," "Loyal," and "At-Risk" segments using NTILE window functions based on Recency, Frequency, and Monetary value.
*   **Churn Modeling:** Defined churn risk based on purchase recency windows (Active < 30 days, At-Risk 30-60 days, Churned > 60 days).
*   **Campaign Analysis:** Correlated customer demographics (Education, Marital Status) with campaign acceptance rates to optimize ad spend.

## 📊 Key Insights Derived
1.  **Retention Risk:** High-income customers ($75k+) show a **15% higher churn rate** if not engaged within the first 45 days.
2.  **Top Demographic:** The "PhD" education segment yields the highest Lifetime Value (LTV) despite lower transaction frequency, suggesting a need for premium, low-volume marketing.
3.  **Channel Strategy:** Store purchases outperform Web purchases by **2.5x**, indicating potential UI/UX friction in the digital storefront.

## 🚀 How to Run This Project
1.  **Initialize Database:** Run `sql_scripts/01_etl_ingestion.sql` to set up the schema and staging tables.
2.  **Import Data:** Use the Table Import Wizard to load the CSV files into the `staging_data` table.
3.  **Normalize Data:** Run `sql_scripts/02_data_modeling.sql` to distribute data into the relational schema.
4.  **Run Analysis:** Execute `03_marketing_insights.sql` and `04_advanced_analytics.sql` to generate reports.
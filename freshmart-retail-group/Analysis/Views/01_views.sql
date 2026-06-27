/*=============================================================================
  File: 01_views.sql
  Purpose: Create Views for business reports

  Views:
    1. vw_WeeklySales        - Weekly sales summary
    2. vw_MonthlySales       - Monthly sales with YoY
    3. vw_ABCProducts        - Products with ABC classification
    4. vw_RFMCustomers       - Customers with RFM scores
    5. vw_ProductPairs       - Top 100 product pairs (market basket)
    6. vw_SalesTrends        - Monthly sales trends
    7. vw_StorePerformance   - Store performance by year
    8. vw_HolidaySales       - Sales during holiday periods
    9. vw_ChurnedCustomers   - Churned customers (no purchase 3+ months)
   10. vw_CategorySales      - Sales by category per month
=============================================================================*/

USE Freshmart_retail_Project;
GO

-- ============================================================
-- VIEW 1: Weekly Sales
-- ============================================================
CREATE OR ALTER VIEW report.vw_WeeklySales
AS
SELECT
    dt.year,
    DATEPART(WEEK, dt.date) AS week_number,
    MIN(dt.date) AS start_date,
    MAX(dt.date) AS end_date,
    SUM(fs.total_amount) AS total_sales,
    COUNT(*) AS transaction_count,
    CAST(AVG(fs.total_amount) AS DECIMAL(18,2)) AS avg_transaction,
    COUNT(DISTINCT fs.customer_id) AS unique_customers
FROM fact.FactSales fs
INNER JOIN dim.DimDate dt ON fs.date_id = dt.date_id
GROUP BY dt.year, DATEPART(WEEK, dt.date);
GO


-- ============================================================
-- VIEW 2: Monthly Sales with YoY
-- ============================================================
CREATE OR ALTER VIEW report.vw_MonthlySales
AS
WITH MonthlySales AS (
    SELECT
        dt.year, dt.month, dt.month_name,
        SUM(fs.total_amount) AS total_sales,
        COUNT(*) AS transaction_count,
        COUNT(DISTINCT fs.customer_id) AS unique_customers
    FROM fact.FactSales fs
    INNER JOIN dim.DimDate dt ON fs.date_id = dt.date_id
    GROUP BY dt.year, dt.month, dt.month_name
)
SELECT
    m1.year, m1.month, m1.month_name,
    m1.total_sales, m1.transaction_count, m1.unique_customers,
    m2.total_sales AS previous_year_sales,
    CASE
        WHEN m2.total_sales IS NULL OR m2.total_sales = 0 THEN NULL
        ELSE CAST(
            (m1.total_sales - m2.total_sales) * 100.0 / m2.total_sales
        AS DECIMAL(10,2))
    END AS yoy_pct
FROM MonthlySales m1
LEFT JOIN MonthlySales m2 ON m1.month = m2.month AND m2.year = m1.year - 1;


-- ============================================================
-- VIEW 3: Sales Trends
-- ============================================================
CREATE OR ALTER VIEW report.vw_SalesTrends
AS
SELECT
    dt.year, dt.month, dt.month_name,
    SUM(fs.total_amount) AS total_sales,
    COUNT(*) AS transaction_count,
    COUNT(DISTINCT fs.customer_id) AS unique_customers,
    SUM(fs.quantity) AS units_sold
FROM fact.FactSales fs
INNER JOIN dim.DimDate dt ON fs.date_id = dt.date_id
GROUP BY dt.year, dt.month, dt.month_name;


-- ============================================================
-- VIEW 4: Store Performance
-- ============================================================
CREATE OR ALTER VIEW report.vw_StorePerformance
AS
SELECT
    dt.year,
    ds.store_id, ds.store_name, ds.region, ds.manager,
    SUM(fs.total_amount) AS total_sales,
    COUNT(*) AS transaction_count,
    COUNT(DISTINCT fs.customer_id) AS unique_customers,
    CAST(AVG(fs.total_amount) AS DECIMAL(18,2)) AS avg_transaction,
    ROW_NUMBER() OVER (PARTITION BY dt.year ORDER BY SUM(fs.total_amount) DESC) AS rank_by_year
FROM fact.FactSales fs
INNER JOIN dim.DimDate dt ON fs.date_id = dt.date_id
INNER JOIN dim.DimStore ds ON fs.store_id = ds.store_id
GROUP BY dt.year, ds.store_id, ds.store_name, ds.region, ds.manager;


-- ============================================================
-- VIEW 5: Holiday Sales
-- ============================================================
CREATE OR ALTER VIEW report.vw_HolidaySales
AS
SELECT
    dt.year,
    CASE
        WHEN dt.month = 12 AND dt.day BETWEEN 15 AND 31 THEN 'Christmas (Dec 15-31)'
        WHEN dt.month = 4 AND dt.day BETWEEN 1 AND 14 THEN 'Easter (Apr 1-14)'
        WHEN dt.month = 8 AND dt.day BETWEEN 1 AND 21 THEN 'Eid (Aug 1-21)'
        WHEN dt.month = 1 AND dt.day BETWEEN 1 AND 14 THEN 'New Year (Jan 1-14)'
        ELSE 'Regular days'
    END AS period,
    SUM(fs.total_amount) AS total_sales,
    COUNT(*) AS transaction_count,
    COUNT(DISTINCT dt.date) AS day_count,
    CAST(SUM(fs.total_amount) / COUNT(DISTINCT dt.date) AS DECIMAL(18,2)) AS sales_per_day
FROM fact.FactSales fs
INNER JOIN dim.DimDate dt ON fs.date_id = dt.date_id
GROUP BY dt.year, CASE
        WHEN dt.month = 12 AND dt.day BETWEEN 15 AND 31 THEN 'Christmas (Dec 15-31)'
        WHEN dt.month = 4 AND dt.day BETWEEN 1 AND 14 THEN 'Easter (Apr 1-14)'
        WHEN dt.month = 8 AND dt.day BETWEEN 1 AND 21 THEN 'Eid (Aug 1-21)'
        WHEN dt.month = 1 AND dt.day BETWEEN 1 AND 14 THEN 'New Year (Jan 1-14)'
        ELSE 'Regular days'
    END;


-- ============================================================
-- VIEW 6: Churned Customers
-- ============================================================
CREATE OR ALTER VIEW report.vw_ChurnedCustomers
AS
SELECT
    c.customer_id, c.name, c.phone, c.region, c.customer_type,
    MAX(dt.date) AS last_purchase_date,
    DATEDIFF(DAY, MAX(dt.date), '2024-12-31') AS days_since_last,
    COUNT(*) AS total_transactions,
    SUM(fs.total_amount) AS total_spent
FROM fact.FactSales fs
INNER JOIN dim.DimCustomer c ON fs.customer_id = c.customer_id
INNER JOIN dim.DimDate dt ON fs.date_id = dt.date_id
GROUP BY c.customer_id, c.name, c.phone, c.region, c.customer_type
HAVING MAX(dt.date) < DATEADD(MONTH, -3, '2024-12-31');


-- ============================================================
-- VIEW 7: Category Sales
-- ============================================================
CREATE OR ALTER VIEW report.vw_CategorySales
AS
SELECT
    dt.year, dt.month, dt.month_name,
    dc.category_name,
    SUM(fs.total_amount) AS total_sales,
    COUNT(*) AS transaction_count,
    SUM(fs.quantity) AS units_sold
FROM fact.FactSales fs
INNER JOIN dim.DimDate dt ON fs.date_id = dt.date_id
INNER JOIN dim.DimProduct dp ON fs.product_id = dp.product_id
INNER JOIN dim.DimCategory dc ON dp.category_id = dc.category_id
GROUP BY dt.year, dt.month, dt.month_name, dc.category_name;

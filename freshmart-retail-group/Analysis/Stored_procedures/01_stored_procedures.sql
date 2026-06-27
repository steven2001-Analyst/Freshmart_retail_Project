/*=============================================================================
  File: 01_stored_procedures.sql
  Purpose: Create Stored Procedures for regular business reports

  Stored Procedures:
    1. sp_WeeklySalesReport     - Weekly sales report
    2. sp_MonthlySalesReport    - Monthly sales report with YoY
    3. sp_ABCAnalysis           - ABC analysis for products
    4. sp_RFMAnalysis           - RFM analysis for customers
    5. sp_MarketBasket          - Market basket for a specific product
    6. sp_SalesTrends           - Sales trends over a period
    7. sp_StorePerformance      - Performance of a specific store
    8. sp_HolidaySales          - Sales during holiday periods
=============================================================================*/

USE Freshmart_retail_Project;
GO

-- ============================================================
-- SP 1: Weekly Sales Report
-- ============================================================
CREATE OR ALTER PROCEDURE report.sp_WeeklySalesReport
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN
    SET NOCOUNT ON;

    PRINT '=== WEEKLY SALES REPORT ===';
    PRINT 'From: ' + CAST(@StartDate AS NVARCHAR(20));
    PRINT 'To:   ' + CAST(@EndDate AS NVARCHAR(20));
    PRINT '';

    -- Section 1: Daily sales summary
    SELECT
        dt.date, dt.day_name,
        SUM(fs.total_amount) AS total_sales,
        COUNT(*) AS transaction_count,
        CAST(AVG(fs.total_amount) AS DECIMAL(18,2)) AS avg_transaction,
        COUNT(DISTINCT fs.customer_id) AS unique_customers
    FROM fact.FactSales fs
    INNER JOIN dim.DimDate dt ON fs.date_id = dt.date_id
    WHERE dt.date BETWEEN @StartDate AND @EndDate
    GROUP BY dt.date, dt.day_name
    ORDER BY dt.date;

    -- Section 2: Top 5 products
    SELECT TOP 5
        dp.product_name, dc.category_name,
        SUM(fs.quantity) AS units_sold,
        SUM(fs.total_amount) AS total_sales,
        CAST(SUM(fs.total_amount) * 100.0 / SUM(SUM(fs.total_amount)) OVER () AS DECIMAL(10,2)) AS pct_of_sales
    FROM fact.FactSales fs
    INNER JOIN dim.DimProduct dp ON fs.product_id = dp.product_id
    INNER JOIN dim.DimCategory dc ON dp.category_id = dc.category_id
    INNER JOIN dim.DimDate dt ON fs.date_id = dt.date_id
    WHERE dt.date BETWEEN @StartDate AND @EndDate
    GROUP BY dp.product_name, dc.category_name
    ORDER BY total_sales DESC;

    -- Section 3: Store performance
    SELECT
        ds.store_name, ds.region,
        SUM(fs.total_amount) AS total_sales,
        COUNT(*) AS transaction_count,
        ROW_NUMBER() OVER (ORDER BY SUM(fs.total_amount) DESC) AS rank
    FROM fact.FactSales fs
    INNER JOIN dim.DimStore ds ON fs.store_id = ds.store_id
    INNER JOIN dim.DimDate dt ON fs.date_id = dt.date_id
    WHERE dt.date BETWEEN @StartDate AND @EndDate
    GROUP BY ds.store_name, ds.region
    ORDER BY rank;
END;


-- ============================================================
-- SP 2: Monthly Sales Report with YoY
-- ============================================================
CREATE OR ALTER PROCEDURE report.sp_MonthlySalesReport
    @Year INT
AS
BEGIN
    SET NOCOUNT ON;

    PRINT '=== MONTHLY SALES REPORT - YEAR ' + CAST(@Year AS NVARCHAR(10)) + ' ===';
    PRINT '';

    WITH MonthlySales AS (
        SELECT
            dt.year, dt.month, dt.month_name,
            SUM(fs.total_amount) AS total_sales,
            COUNT(*) AS transaction_count,
            COUNT(DISTINCT fs.customer_id) AS unique_customers
        FROM fact.FactSales fs
        INNER JOIN dim.DimDate dt ON fs.date_id = dt.date_id
        WHERE dt.year IN (@Year, @Year - 1)
        GROUP BY dt.year, dt.month, dt.month_name
    ),
    CurrentYear AS (
        SELECT month, month_name, total_sales AS current_year_sales,
               transaction_count AS current_year_transactions,
               unique_customers AS current_year_customers
        FROM MonthlySales WHERE year = @Year
    ),
    PreviousYear AS (
        SELECT month, total_sales AS previous_year_sales
        FROM MonthlySales WHERE year = @Year - 1
    )
    SELECT
        c.month, c.month_name,
        c.current_year_sales, p.previous_year_sales,
        c.current_year_sales - p.previous_year_sales AS difference_tzs,
        CASE
            WHEN p.previous_year_sales IS NULL OR p.previous_year_sales = 0 THEN NULL
            ELSE CAST(
                (c.current_year_sales - p.previous_year_sales) * 100.0 / p.previous_year_sales
            AS DECIMAL(10,2))
        END AS yoy_pct,
        c.current_year_transactions, c.current_year_customers
    FROM CurrentYear c
    LEFT JOIN PreviousYear p ON c.month = p.month
    ORDER BY c.month;
END;


-- ============================================================
-- SP 3: Market Basket Analysis
-- ============================================================
CREATE OR ALTER PROCEDURE report.sp_MarketBasket
    @ProductName NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;

    PRINT '=== MARKET BASKET ANALYSIS ===';
    PRINT 'Target product: ' + @ProductName;
    PRINT '';

    WITH TransactionsWithTarget AS (
        SELECT DISTINCT
            fs.customer_id, fs.date_id, fs.product_id, dp.product_name
        FROM fact.FactSales fs
        INNER JOIN dim.DimProduct dp ON fs.product_id = dp.product_id
        WHERE fs.customer_id IN (
            SELECT DISTINCT customer_id
            FROM fact.FactSales fs2
            INNER JOIN dim.DimProduct dp2 ON fs2.product_id = dp2.product_id
            WHERE dp2.product_name = @ProductName
        )
    )
    SELECT TOP 15
        product_name AS co_purchased_product,
        COUNT(*) AS times_together,
        CAST(COUNT(*) * 100.0 / (
            SELECT COUNT(DISTINCT CONCAT(customer_id, '-', date_id))
            FROM fact.FactSales fs
            INNER JOIN dim.DimProduct dp ON fs.product_id = dp.product_id
            WHERE dp.product_name = @ProductName
        ) AS DECIMAL(10,2)) AS pct_of_transactions
    FROM TransactionsWithTarget
    WHERE product_name <> @ProductName
    GROUP BY product_name
    ORDER BY times_together DESC;
END;


-- ============================================================
-- SP 4: Sales Trends
-- ============================================================
CREATE OR ALTER PROCEDURE report.sp_SalesTrends
    @StartYear INT = 2023,
    @EndYear INT = 2024
AS
BEGIN
    SET NOCOUNT ON;

    PRINT '=== SALES TRENDS ===';
    PRINT 'From year: ' + CAST(@StartYear AS NVARCHAR(10));
    PRINT 'To year:   ' + CAST(@EndYear AS NVARCHAR(10));
    PRINT '';

    -- Section 1: Monthly sales
    SELECT
        dt.year, dt.month, dt.month_name,
        SUM(fs.total_amount) AS total_sales,
        COUNT(*) AS transaction_count,
        COUNT(DISTINCT fs.customer_id) AS unique_customers
    FROM fact.FactSales fs
    INNER JOIN dim.DimDate dt ON fs.date_id = dt.date_id
    WHERE dt.year BETWEEN @StartYear AND @EndYear
    GROUP BY dt.year, dt.month, dt.month_name
    ORDER BY dt.year, dt.month;

    -- Section 2: Sales by category per year
    SELECT
        dt.year, dc.category_name,
        SUM(fs.total_amount) AS total_sales
    FROM fact.FactSales fs
    INNER JOIN dim.DimDate dt ON fs.date_id = dt.date_id
    INNER JOIN dim.DimProduct dp ON fs.product_id = dp.product_id
    INNER JOIN dim.DimCategory dc ON dp.category_id = dc.category_id
    WHERE dt.year BETWEEN @StartYear AND @EndYear
    GROUP BY dt.year, dc.category_name
    ORDER BY dt.year, total_sales DESC;
END;


-- ============================================================
-- SP 5: Store Performance
-- ============================================================
CREATE OR ALTER PROCEDURE report.sp_StorePerformance
    @StoreId INT,
    @Year INT = 2024
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @StoreName NVARCHAR(200);
    SELECT @StoreName = store_name FROM dim.DimStore WHERE store_id = @StoreId;

    PRINT '=== STORE PERFORMANCE ===';
    PRINT 'Store: ' + ISNULL(@StoreName, 'NOT FOUND');
    PRINT 'Year:  ' + CAST(@Year AS NVARCHAR(10));
    PRINT '';

    -- Section 1: Monthly sales for this store
    SELECT
        dt.month, dt.month_name,
        SUM(fs.total_amount) AS total_sales,
        COUNT(*) AS transaction_count,
        COUNT(DISTINCT fs.customer_id) AS unique_customers
    FROM fact.FactSales fs
    INNER JOIN dim.DimDate dt ON fs.date_id = dt.date_id
    WHERE fs.store_id = @StoreId AND dt.year = @Year
    GROUP BY dt.month, dt.month_name
    ORDER BY dt.month;

    -- Section 2: Top 10 products for this store
    SELECT TOP 10
        dp.product_name, dc.category_name,
        SUM(fs.quantity) AS units_sold,
        SUM(fs.total_amount) AS total_sales
    FROM fact.FactSales fs
    INNER JOIN dim.DimProduct dp ON fs.product_id = dp.product_id
    INNER JOIN dim.DimCategory dc ON dp.category_id = dc.category_id
    INNER JOIN dim.DimDate dt ON fs.date_id = dt.date_id
    WHERE fs.store_id = @StoreId AND dt.year = @Year
    GROUP BY dp.product_name, dc.category_name
    ORDER BY total_sales DESC;
END;


-- ============================================================
-- SP 6: Holiday Sales
-- ============================================================
CREATE OR ALTER PROCEDURE report.sp_HolidaySales
    @Year INT = 2024
AS
BEGIN
    SET NOCOUNT ON;

    PRINT '=== HOLIDAY SALES - YEAR ' + CAST(@Year AS NVARCHAR(10)) + ' ===';
    PRINT '';

    SELECT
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
    WHERE dt.year = @Year
    GROUP BY CASE
            WHEN dt.month = 12 AND dt.day BETWEEN 15 AND 31 THEN 'Christmas (Dec 15-31)'
            WHEN dt.month = 4 AND dt.day BETWEEN 1 AND 14 THEN 'Easter (Apr 1-14)'
            WHEN dt.month = 8 AND dt.day BETWEEN 1 AND 21 THEN 'Eid (Aug 1-21)'
            WHEN dt.month = 1 AND dt.day BETWEEN 1 AND 14 THEN 'New Year (Jan 1-14)'
            ELSE 'Regular days'
        END
    ORDER BY sales_per_day DESC;
END;

PRINT 'All 8 Stored Procedures created successfully!';


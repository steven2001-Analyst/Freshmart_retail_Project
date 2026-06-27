--Purpose: Sales trend analysis - seasonality, holidays, growth


USE Freshmart_retail_Project;
GO

-- Q3.1 What does the quarterly sales trend look like — `total_amount`, transaction count, avg transaction, unique customers per quarter?

SELECT
    d.year, 
    d.quarter, 
    COUNT (*) AS Transaction_count,
    COUNT (DISTINCT f.customer_id) AS Unique_customers,
    SUM (f.sales_amount) AS Total_sales,
    ROUND (AVG (f.sales_amount),2) AS Avg_transaction
FROM Fact_Sales f
INNER JOIN Dim_Date d ON f.date_id = d.date_id
GROUP BY d.year, d.quarter
ORDER BY d.year, d.quarter;


--Q3.2 Which days of the week (`day_name`) have the highest `total_amount`, and what is the average sales per day for each weekday?

SELECT
    d.Month_name,
    d.day,
    day_of_week, 
    SUM (f.sales_amount) AS Total_sales,
    COUNT(*) AS Transaction_count,
    AVG (f.sales_amount) AS Avg_transaction,
    CAST(SUM(f.sales_amount) / COUNT(DISTINCT d.date) AS DECIMAL(18,2)) AS sales_per_day
FROM Fact_Sales f
INNER JOIN Dim_Date d ON f.date_id = d.date_id
GROUP BY d.Month_name,d.day,d.day_of_week
ORDER BY d.day_of_week;

--Q3.3 How do holiday period sales (Christmas Dec 15-31, Easter Apr 1-14, Eid Aug 1-21, New Year Jan 1-14) compare to regular days in daily `total_amount`?

WITH PeriodSales AS (
    SELECT
        CASE
            WHEN d.month = 12 AND d.day BETWEEN 15 AND 31 THEN 'Christmas (Dec 15-31)'
            WHEN d.month = 4 AND d.day BETWEEN 1 AND 14 THEN 'Easter (Apr 1-14)'
            WHEN d.month = 8 AND d.day BETWEEN 1 AND 21 THEN 'Eid (Aug 1-21)'
            WHEN d.month = 1 AND d.day BETWEEN 1 AND 14 THEN 'New Year (Jan 1-14)'
            ELSE 'Regular days'
        END AS Period,
        SUM(f.sales_amount) AS Total_sales,
        COUNT(*) AS Transaction_count,
        COUNT(DISTINCT d.date) AS day_count,
        CAST(SUM(f.sales_amount) / COUNT(DISTINCT d.date) AS DECIMAL(18,2)) AS sales_per_day
    FROM Fact_Sales f
    INNER JOIN Dim_Date d ON f.date_id = d.date_id
    GROUP BY CASE
            WHEN d.month = 12 AND d.day BETWEEN 15 AND 31 THEN 'Christmas (Dec 15-31)'
            WHEN d.month = 4 AND d.day BETWEEN 1 AND 14 THEN 'Easter (Apr 1-14)'
            WHEN d.month = 8 AND d.day BETWEEN 1 AND 21 THEN 'Eid (Aug 1-21)'
            WHEN d.month = 1 AND d.day BETWEEN 1 AND 14 THEN 'New Year (Jan 1-14)'
            ELSE 'Regular days'
        END
)
SELECT
    Period,
    Total_sales, Transaction_count, Day_count, Sales_per_day,
    RANK() OVER (ORDER BY sales_per_day DESC) AS Rank_by_daily_sales,
    CAST(sales_per_day * 100.0 / (
        SELECT sales_per_day FROM PeriodSales WHERE period = 'Regular days'
    ) - 100 AS DECIMAL(10,2)) AS Pct_diff_vs_regular
FROM PeriodSales
ORDER BY sales_per_day DESC;


--Q6.4 What is the YoY growth rate of `total_amount` between 2023 and 2024?

WITH YearlySales AS (
    SELECT
        d.year,
        SUM(f.sales_amount) AS total_sales
    FROM Fact_Sales f
    INNER JOIN Dim_date d ON f.date_id = d.date_id
    GROUP BY d.year
)
SELECT
    year, total_sales,
    LAG(total_sales) OVER (ORDER BY year) AS previous_year_sales,
    CASE
        WHEN LAG(total_sales) OVER (ORDER BY year) IS NULL THEN NULL
        ELSE CAST(
            (total_sales - LAG(total_sales) OVER (ORDER BY year))
            * 100.0 / LAG(total_sales) OVER (ORDER BY year)
        AS DECIMAL(10,2))
    END AS yoy_growth_pct
FROM YearlySales
ORDER BY year;
GO

--Q3.5 What is the regional monthly sales trend over 24 months — which regions are growing, which are flat?

SELECT
    s.region, 
    d.year, 
    d.month, 
    d.month_name,
    SUM(f.sales_amount) AS total_sales,
    COUNT(*) AS transaction_count
FROM Fact_Sales f
INNER JOIN Dim_Date d ON f.date_id = d.date_id
INNER JOIN Dim_Store s ON f.store_id = s.store_id
GROUP BY s.region, d.year, d.month, d.month_name
ORDER BY s.region, d.year, d.month;

--Q6.6 Which 10 products had the highest sales growth (2023 vs 2024) in both absolute TZS and percentage?

WITH YearlyProductSales AS (
    SELECT
        p.product_id, 
        p.product_name, 
        d.year,
        SUM(f.sales_amount) AS Total_sales
    FROM Fact_sales f
    INNER JOIN Dim_Date d ON f.date_id = d.date_id
    INNER JOIN Dim_Product p ON f.product_id = p.product_id
    GROUP BY p.product_id, p.product_name, d.year
),
SalesPivot AS (
    SELECT
        product_id, product_name,
        SUM(CASE WHEN year = 2023 THEN total_sales ELSE 0 END) AS sales_2023,
        SUM(CASE WHEN year = 2024 THEN total_sales ELSE 0 END) AS sales_2024
    FROM YearlyProductSales
    GROUP BY product_id, product_name
)
SELECT TOP 10
    product_name, sales_2023, sales_2024,
    sales_2024 - sales_2023 AS difference_tzs,
    CAST((sales_2024 - sales_2023) * 100.0 / NULLIF(sales_2023, 0) AS DECIMAL(10,2)) AS growth_pct
FROM SalesPivot
WHERE sales_2023 > 0
ORDER BY growth_pct DESC;


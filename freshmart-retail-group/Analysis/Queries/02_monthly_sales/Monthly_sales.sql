--Monthly sales analysis with YoY and MoM comparisons

USE Freshmart_retail_Project;
GO

--Q2.1 What are the total sales, transaction count, average transaction, unique customers, and units sold per month for 2022-2024?

SELECT
	d.Year,
	DATEPART(Week,d.Date) AS Week_number,
	d.month_name,
	COUNT(f.Sale_id) AS Transaction_count,
	COUNT(DISTINCT f.customer_id) AS Unique_customers,
	SUM (f.Quantity) AS Quantity_sold,
	SUM (f.sales_amount) AS Total_sales,
	ROUND (AVG (f.sales_amount),2) AS Average_sales
FROM Fact_sales AS f
LEFT JOIN Dim_date AS d ON f.date_id = d.Date_id
GROUP BY d.Year,DATEPART(Week,d.Date),d.month_name
ORDER BY d.Year,DATEPART(Week,d.Date),d.month_name
;

--Q2.2 What is the MoM (Month-over-Month) percentage change in `total_amount`, and is it up, down, or flat?

WITH MonthlySales AS (
    SELECT
        d.year, 
		d.month, 
		d.month_name,
        SUM(f.sales_amount) AS total_sales
    FROM fact_Sales f
    INNER JOIN dim_Date d ON f.date_id = d.date_id
    GROUP BY d.year, d.month, d.month_name
)
SELECT Year, Month, Month_name,
    Total_sales AS This_month_sales,
    LAG (Total_sales) OVER (ORDER BY year, month) AS Previous_month_sales,
	CASE
        WHEN LAG (Total_sales) OVER (ORDER BY year, month) IS NULL 
                OR LAG (Total_sales) OVER (ORDER BY year, month) = 0 THEN NULL
        ELSE CAST(
            (Total_sales - LAG (Total_sales) OVER (ORDER BY year, month))
            * 100.0 / LAG(Total_sales) OVER (ORDER BY year, month)
        AS DECIMAL(10,2))
    END AS Mom_pct_change,
        CASE
            WHEN total_sales > LAG(Total_sales) OVER (ORDER BY year, month) THEN 'UP'
            WHEN total_sales < LAG(Total_sales) OVER (ORDER BY year, month) THEN 'DOWN'
            ELSE 'FLAT'
    END AS direction
FROM MonthlySales
ORDER BY year, month;


--Q2.3 Did each month of 2024 grow compared to the same month in 2023 (YoY%), and by how much in TZS?

WITH MonthlySales AS (
    SELECT
        d.year, 
        d.month, 
        d.month_name,
        SUM(f.Sales_amount) AS Total_sales
    FROM Fact_sales f
    INNER JOIN Dim_Date d ON f.date_id = d.date_id
    GROUP BY d.year, d.month, d.month_name
),
Sales2022 AS (
    SELECT month, month_name, total_sales AS sales_2022
    FROM MonthlySales WHERE year = 2022
),
Sales2023 AS (
    SELECT month, month_name, total_sales AS sales_2023
    FROM MonthlySales WHERE year = 2023
),
Sales2024 AS (
    SELECT month, month_name, total_sales AS sales_2024
    FROM MonthlySales WHERE year = 2024
)
SELECT
    s24.month, s23.month_name,
    s23.sales_2023, s24.sales_2024,
    s24.sales_2024 - s23.sales_2023 AS difference_tzs,
    CASE
        WHEN s23.sales_2023 IS NULL OR s23.sales_2023 = 0 THEN NULL
        ELSE CAST(
            (s24.sales_2024 - s23.sales_2023) * 100.0 / s23.sales_2023
        AS DECIMAL(10,2))
    END AS yoy_pct_change,
    CASE
        WHEN s24.sales_2024 > s23.sales_2023 THEN 'GROWTH'
        WHEN s24.sales_2024 < s23.sales_2023 THEN 'DECLINE'
        ELSE 'NO CHANGE'
    END AS direction
FROM Sales2024 s24
INNER JOIN Sales2023 s23 ON s24.month = s23.month
ORDER BY s24.month;


--Q2.4 Which 3 months had the highest `total_amount` for each year, and what was the rank?

WITH MonthlySales AS (
    SELECT
        d.year, 
        d.month, 
        d.month_name,
        SUM(f.Sales_amount) AS Total_sales,
        ROW_NUMBER() OVER (PARTITION BY d.year ORDER BY SUM(f.sales_amount) DESC) AS rank
    FROM Fact_sales  f
    INNER JOIN Dim_date d ON f.date_id = d.date_id
    GROUP BY d.year, d.month, d.month_name
)
SELECT 
    Year,
    Rank,
    Month_name, 
    Total_sales
FROM MonthlySales
WHERE rank <= 3
ORDER BY year, rank;


--Q2.5 Which 5 stores led in `total_amount` for December 2024, and what was each store's average transaction and unique customer count?

WITH StoreSales AS (
    SELECT
        s.store_name, 
        s.region,
        SUM (f.sales_amount) AS Total_sales,
        COUNT (DISTINCT f.customer_id) AS Unique_customers,
        COUNT (*) AS Transaction_count
    FROM Fact_sales f
    INNER JOIN Dim_date d ON f.date_id = d.date_id
    INNER JOIN Dim_Store s ON f.store_id = s.store_id
    WHERE d.year = 2024 AND d.month = 12
    GROUP BY s.store_name, s.region
)
SELECT TOP 5
    ROW_NUMBER() OVER (ORDER BY Total_sales DESC) AS Rank,
    Store_name, Region, Total_sales, Unique_customers, Transaction_count,
    CAST(Total_sales / Transaction_count AS DECIMAL(18,2)) AS Avg_per_transaction
FROM StoreSales
ORDER BY total_sales DESC;



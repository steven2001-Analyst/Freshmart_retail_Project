/* =========================================================================================================================================================================
BUSINESS QUESTIONS
===========================================================================================================================================================================*/

--Q1.1 How have total sales (`SUM(total_amount)`) trended across each week of 2024, and how does each week compare to the previous week?

WITH Weeklysales AS (
SELECT
	d.Year,
	DATEPART(Week,d.Date) AS Week_Number,
	COUNT (*) AS Total_transaction,
	SUM(f.Sales_Amount) as Total_sales
FROM Fact_sales AS f
LEFT JOIN Dim_date AS d ON F.Date_id = D.Date_id
WHERE d.Year = 2024
GROUP BY 
	d.Year,
	DATEPART(Week,d.Date)
)
SELECT Year, Week_number,Total_transaction,Total_sales,
	LAG (Total_sales) OVER (ORDER BY Year,Week_number) AS Previous_week_sales,
	CASE
        WHEN LAG(total_sales) OVER (ORDER BY year, week_number) IS NULL THEN NULL
        WHEN LAG(total_sales) OVER (ORDER BY year, week_number) = 0 THEN NULL
        ELSE CAST(
            (total_sales - LAG(total_sales) OVER (ORDER BY year, week_number))
            * 100.0
            / LAG(total_sales) OVER (ORDER BY year, week_number)
        AS DECIMAL(10,2))
    END AS pct_change
FROM Weeklysales
ORDER BY 
	Year,
	Week_number


--Q1.2 Which store led in sales for each week of 2024?

WITH StoreWeeklysales AS (
SELECT
	YEAR (d.Date) AS Year,
	DATEPART (WEEK,d.Date) AS Week_number,
	s.Store_name,
	SUM (f.Sales_Amount) AS Total_sales
FROM Fact_sales AS f
LEFT JOIN Dim_store AS s
	ON F.Store_id = S.Store_id
LEFT JOIN Dim_date AS d
	ON F.Date_id = D.Date_id
WHERE YEAR(D.Date) = 2024
GROUP BY 
	s.Store_name,
	YEAR (d.Date),
	DATEPART (WEEK,d.Date)
),Ranked AS 
(
SELECT
	Year,Week_number,Store_name,Total_sales,
	ROW_NUMBER () OVER (PARTITION BY Year,Week_number ORDER BY Total_sales DESC) AS Ranked_value
FROM StoreWeeklysales
)

SELECT
	Year,Week_number,Store_name,Total_sales
FROM Ranked
WHERE Ranked_value = 1;


--Q1.3 What are the top 5 products by `total_amount` for week 26 of 2024, and what percentage of the week's revenue did each contribute?

WITH Weeklysales AS (
SELECT 
	d.Year,
	DATEPART (Week,d.Date) AS Week_Number,
	p.Product_name,
	SUM (f.sales_amount) AS Total_sales,
	SUM (f.quantity) AS Total_unit_sold,
	ROW_NUMBER() OVER (PARTITION BY d.year, DATEPART(WEEK, d.date)
            ORDER BY SUM(f.sales_amount) DESC
        ) AS rank
FROM Fact_sales AS f
LEFT JOIN Dim_date AS d ON f.Date_id = D.Date_id
LEFT JOIN Dim_product AS p ON f.Product_id = p.Product_id
WHERE d.year = 2024 AND DATEPART(WEEK, d.date) = 26
GROUP BY 
	Year,
	DATEPART (Week,d.Date),
	p.Product_name
)
SELECT Rank, product_name,total_sales,Total_unit_sold,
	CAST(total_sales * 100.0 / SUM(total_sales) OVER () AS DECIMAL(10,2)) AS pct_of_sales
FROM Weeklysales
WHERE rank <=5
ORDER BY rank


--Q1.4 Which 10 weeks of 2024 had the biggest week-over-week sales change (positive or negative), and what direction was the change?

WITH WeeklySales AS (
    SELECT
        d.year,
        DATEPART(WEEK, d.date) AS week_number,
        SUM(f.sales_amount) AS total_sales
    FROM Fact_sales f
    INNER JOIN Dim_Date d ON f.date_id = d.date_id
    WHERE d.year = 2024
    GROUP BY d.year, DATEPART (WEEK, d.date)
)
SELECT TOP 10
    Year, 
    Week_number,
    Total_sales AS This_week_sales,
    LAG (Total_sales) OVER (ORDER BY year, week_number) AS Previous_week_sales,
    CASE
        WHEN LAG(total_sales) OVER (ORDER BY year, week_number) IS NULL THEN NULL
        ELSE CAST(
            (Total_sales - LAG(total_sales) OVER (ORDER BY year, week_number))
            * 100.0 / LAG(total_sales) OVER (ORDER BY year, week_number)
        AS DECIMAL(10,2)) END AS pct_change,
    CASE
        WHEN total_sales > LAG(total_sales) OVER (ORDER BY year, week_number) THEN 'Increase'
        WHEN total_sales < LAG(total_sales) OVER (ORDER BY year, week_number) THEN 'Decrease'
        ELSE 'No Change'
    END AS direction
FROM WeeklySales;


--Q1.5 For week 26 of 2024, how did all 45 stores rank by `total_amount`, and what was each store's average transaction value (`total_amount / transaction_count`)?

WITH WeeklyStoreSales AS (
    SELECT
        s.Store_name,
        s.Region,
        COUNT (*) AS Transaction_count,
        SUM(f.sales_amount) AS Total_sales,
        ROUND (AVG(f.sales_amount),2) AS Average_sales
    FROM Fact_sales f
    INNER JOIN Dim_Date d ON f.date_id = d.date_id
    INNER JOIN Dim_store s ON f.Store_id = s.Store_id
    WHERE d.year = 2024 AND DATEPART(WEEK, d.date) = 26
    GROUP BY 
        s.Store_name,
        s.Region
   )
   SELECT
       Store_name,Region,
       Transaction_count,
       Total_sales,
       Average_sales,
       ROW_NUMBER() OVER (ORDER BY Total_sales DESC) AS Rank_value
    FROM WeeklyStoreSales;
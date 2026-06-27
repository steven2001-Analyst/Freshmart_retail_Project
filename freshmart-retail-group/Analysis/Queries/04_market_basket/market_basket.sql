--Market Basket Analysis - find products bought together


USE Freshmart_retail_Project;
GO

--Q4.1 What is the average basket size (products per transaction), and what are the largest and smallest baskets?

SELECT
    AVG(items_per_transaction) AS Avg_basket_size,
    MAX(items_per_transaction) AS Largest_basket,
    MIN(items_per_transaction) AS Smallest_basket,
    COUNT(*) AS Total_transactions
FROM (
    SELECT
        customer_id, date_id,
        COUNT(DISTINCT product_id) AS items_per_transaction
    FROM Fact_Sales
    GROUP BY customer_id, date_id
) AS Basket;


--Q4.2 Which 10 product pairs are most frequently bought together in the same transaction (same `customer_id` + `date_id`)?

WITH TransactionsWithProducts AS (
    SELECT DISTINCT
        f.customer_id, 
        f.date_id, 
        f.product_id, 
        p.product_name
    FROM Fact_Sales f
    INNER JOIN Dim_Product p ON f.product_id = p.product_id
),
Pairs AS (
    SELECT
        a.product_id AS product_1, a.product_name AS product_name_1,
        b.product_id AS product_2, b.product_name AS product_name_2,
        a.customer_id, a.date_id
    FROM TransactionsWithProducts a
    INNER JOIN TransactionsWithProducts b
        ON a.customer_id = b.customer_id
        AND a.date_id = b.date_id
        AND a.product_id < b.product_id
),
PairCounts AS (
    SELECT
        product_1, product_name_1, product_2, product_name_2,
        COUNT(*) AS transaction_count
    FROM Pairs
    GROUP BY product_1, product_name_1, product_2, product_name_2
),
TotalTransactions AS (
    SELECT COUNT(DISTINCT CONCAT(customer_id, '-', date_id)) AS total
    FROM Fact_Sales
)
SELECT TOP 10
    p.product_name_1 + ' + ' + p.product_name_2 AS product_pair,
    p.transaction_count AS times_bought_together,
    CAST(p.transaction_count * 100.0 / t.total AS DECIMAL(10,4)) AS support_pct
FROM PairCounts p
CROSS JOIN TotalTransactions t
ORDER BY p.transaction_count DESC;


--Q4.3 When a customer buys "Sugar 1kg Azania", what other products do they most often buy in the same transaction, and what % of Sugar transactions include each?

DECLARE @TargetProduct NVARCHAR(200) = 'Sugar 1kg Azania';

WITH TransactionsWithTarget AS (
    SELECT DISTINCT
        f.customer_id, 
        f.date_id, 
        f.product_id, 
        p.product_name
    FROM Fact_Sales f
    INNER JOIN Dim_Product p ON f.product_id = p.product_id
    WHERE f.customer_id IN (
        SELECT DISTINCT customer_id
        FROM Fact_Sales f2
        INNER JOIN Dim_Product p2 ON f2.product_id = p2.product_id
        WHERE p2.product_name = @TargetProduct
    )
)
SELECT TOP 10
    product_name AS co_purchased_product,
    COUNT(*) AS transaction_count,
    CAST(COUNT(*) * 100.0 / (
        SELECT COUNT(DISTINCT CONCAT(customer_id, '-', date_id))
        FROM Fact_sales f
        INNER JOIN Dim_Product dp ON f.product_id = p.product_id
        WHERE dp.product_name = @TargetProduct
    ) AS DECIMAL(10,2)) AS pct_of_transactions
FROM TransactionsWithTarget
WHERE product_name <> @TargetProduct
GROUP BY product_name
ORDER BY transaction_count DESC;

--Q5.4 For a specific customer (e.g., `customer_id = 1`), what products do they buy most frequently, and what is their average spend per transaction?

DECLARE @CustomerId INT = 1;

SELECT TOP 15
    p.product_name, 
    p.category,
    COUNT(*) AS times_purchased,
    SUM(f.quantity) AS total_units,
    SUM(f.sales_amount) AS total_spent,
    CAST(AVG(f.sales_amount) AS DECIMAL(18,2)) AS avg_per_transaction,
    MAX(d.date) AS last_purchase_date
FROM Fact_Sales f
INNER JOIN Dim_Product p ON f.product_id = p.product_id
INNER JOIN Dim_Date d ON f.date_id = d.date_id
WHERE f.customer_id = @CustomerId
GROUP BY p.product_name, p.category
ORDER BY times_purchased DESC
;


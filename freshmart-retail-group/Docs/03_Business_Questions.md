# 03 - Business Questions

## Purpose of this Document

This document lists the realistic business questions that the FreshMart SQL Server database must answer. Each question is grounded in the **actual schema** (`FactSales`, `DimCustomer`, `DimProduct`, `DimStore`, `DimSupplier`, `DimCategory`, `DimDate`) and references real columns like `total_amount`, `quantity`, `payment_method`, `customer_type`, `selling_price`, `purchase_price`, `region`, `join_date`. Each question is mapped to the query file that answers it, tagged with the SQL patterns and tables required, and explained in business terms.

---

## Question Themes

| # | Theme | Count | SQL Folder |
|---|-------|-------|------------|
| 1 | Weekly Sales | 5 | `sql/queries/01_weekly_sales/` |
| 2 | Monthly Sales | 7 | `sql/queries/02_monthly_sales/` |
| 3 | ABC Analysis | 5 | `sql/queries/03_abc_analysis/` |
| 4 | RFM Analysis | 5 | `sql/queries/04_rfm_analysis/` |
| 5 | Market Basket | 6 | `sql/queries/05_market_basket/` |
| 6 | Sales Trends | 8 | `sql/queries/06_sales_trends/` |
| | **Total** | **36** | |

---

## Theme 1 — Weekly Sales

### Q1.1 How have total sales (`SUM(total_amount)`) trended across each week of 2024, and how does each week compare to the previous week?

### Q1.2 Which store led in sales for each week of 2024?

### Q1.3 What are the top 5 products by `total_amount` for week 26 of 2024, and what percentage of the week's revenue did each contribute?

### Q1.4 Which 10 weeks of 2024 had the biggest week-over-week sales change (positive or negative), and what direction was the change?

### Q1.5 For week 26 of 2024, how did all 30 stores rank by `total_amount`, and what was each store's average transaction value (`total_amount / transaction_count`)?


---

## Theme 2 — Monthly Sales

### Q2.1 What are the total sales, transaction count, average transaction, unique customers, and units sold per month for 2022-2024?

### Q2.2 What is the MoM (Month-over-Month) percentage change in `total_amount`, and is it up, down, or flat?

### Q2.3 Did each month of 2024 grow compared to the same month in 2023 (YoY%), and by how much in TZS?

### Q2.4 Which 3 months had the highest `total_amount` for each year, and what was the rank?

### Q2.5 Which 5 stores led in `total_amount` for December 2024, and what was each store's average transaction and unique customer count?

---

## Theme 3 — Sales Trends

### Q3.1 What does the quarterly sales trend look like — `total_amount`, transaction count, avg transaction, unique customers per quarter?

### Q3.2 Which days of the week (`day_name`) have the highest `total_amount`, and what is the average sales per day for each weekday?


### Q3.3 How do holiday period sales (Christmas Dec 15-31, Easter Apr 1-14, Eid Aug 1-21, New Year Jan 1-14) compare to regular days in daily `total_amount`?

### Q3.4 What is the YoY growth rate of `total_amount` between 2023 and 2024?

### Q6.5 What is the regional monthly sales trend over 24 months — which regions are growing, which are flat?

### Q6.6 Which 10 products had the highest sales growth (2023 vs 2024) in both absolute TZS and percentage?

---

## Traceability Matrix

| Question ID | Theme | SQL File | Stored Procedure | View |
|-------------|-------|----------|------------------|------|
| Q1.1-Q1.5 | Weekly | weekly_sales.sql | sp_WeeklySalesReport | vw_WeeklySales |
| Q2.1-Q2.7 | Monthly | monthly_sales.sql | sp_MonthlySalesReport | vw_MonthlySales |
| Q3.1-Q3.5 | ABC | abc_analysis.sql | sp_ABCAnalysis | vw_ABCProducts |
| Q4.1-Q4.5 | RFM | rfm_analysis.sql | sp_RFMAnalysis | vw_RFMCustomers |
| Q5.1-Q5.6 | Market Basket | market_basket.sql | sp_MarketBasket | vw_ProductPairs |
| Q6.1-Q6.8 | Trends | sales_trends.sql | sp_SalesTrends | vw_SalesTrends |

---

## Theme 4 — Market Basket

### Q4.1 What is the average basket size (products per transaction), and what are the largest and smallest baskets?

### Q4.2 Which 10 product pairs are most frequently bought together in the same transaction (same `customer_id` + `date_id`)?

### Q4.4 When a customer buys "Sugar 1kg Azania", what other products do they most often buy in the same transaction, and what % of Sugar transactions include each?

### Q5.5 For a specific customer (e.g., `customer_id = 1`), what products do they buy most frequently, and what is their average spend per transaction?

---

---

## Summary

21 business questions are documented, each answerable by:

1. **SQL Query** in `sql/queries/` folder — references real columns (`total_amount`, `customer_id`, `product_name`, `region`, `payment_method`, etc.)
2. **Stored Procedure** for regular use (e.g., `sp_WeeklySalesReport @StartDate, @EndDate`)
3. **View** for business users (e.g., `vw_RFMCustomers` returns all customers with their RFM scores)

This ensures all questions can be answered in 3 different ways depending on user needs, and every question is grounded in the actual FreshMart Tanzania schema — no hypothetical or fabricated columns.

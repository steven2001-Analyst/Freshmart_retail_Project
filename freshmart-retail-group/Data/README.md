# FreshMart Retail Group — Data Folder

This folder contains the five CSV files that make up the FreshMart
Retail Group dataset. Together they form a **star schema** with one
central fact table (`fact_sales`) surrounded by four conformed
dimensions.

All files are UTF-8 encoded, comma-separated, with a header row.
Monetary values are in **Tanzanian Shillings (TZS)**. Dates are in
**ISO 8601** format (`YYYY-MM-DD`).

---

## 1. File Inventory

| File | Rows | Grain | PK | Role |
|------|------|-------|----|----|
| `dim_store.csv` | 45 | One row per store | `store_id` | Store dimension |
| `dim_customer.csv` | 50,000 | One row per registered customer | `customer_id` | Customer dimension |
| `dim_product.csv` | 1,500 | One row per product (SKU) | `product_id` | Product dimension (with category, brand, margin) |
| `dim_date.csv` | 1,096 | One row per calendar day | `date_id` | Calendar dimension (2022-01-01 .. 2024-12-31) |
| `fact_sales.csv` | 818,636 | One row per sale line item | `sale_id` | Central fact table |

---

## 2. Schema (textual)

```
   +--------------+    +--------------+    +--------------+
   |  dim_store   |    | dim_customer |    | dim_product  |
   +--------------+    +--------------+    +--------------+
          |                   |                   |
          |                   |                   |
          v                   v                   v
          +----------+--------+---------+---------+
                     |                  |
                     v                  v
                  +-------------------------+
                  |       fact_sales        |
                  +-------------------------+
                              ^
                              |
                       +------+------+
                       |   dim_date  |
                       +-------------+
```

---

## 3. Column Data Types (canonical)

Use these data types when loading into SQL Server, Power Query, Power
Pivot, or pandas. In Power Query, set each column's type explicitly
to avoid Excel's auto-detection quirks.

### 3.1 `dim_store.csv`

| Column | SQL Server Type | Power Query Type | pandas dtype |
|--------|-----------------|------------------|--------------|
| `store_id` | VARCHAR(10) | Text | `str` |
| `store_name` | NVARCHAR(100) | Text | `str` |
| `city` | NVARCHAR(50) | Text | `str` |
| `region` | NVARCHAR(50) | Text | `str` |
| `store_segment` | NVARCHAR(20) | Text | `str` |
| `opening_date` | DATE | Date | `datetime64[ns]` |
| `square_feet` | INT | Whole Number | `int64` |
| `status` | NVARCHAR(20) | Text | `str` |

### 3.2 `dim_customer.csv`

| Column | SQL Server Type | Power Query Type | pandas dtype |
|--------|-----------------|------------------|--------------|
| `customer_id` | VARCHAR(10) | Text | `str` |
| `customer_name` | NVARCHAR(100) | Text | `str` |
| `city` | NVARCHAR(50) | Text | `str` |
| `region` | NVARCHAR(50) | Text | `str` |
| `customer_segment` | NVARCHAR(20) | Text | `str` |
| `gender` | NVARCHAR(10) | Text | `str` |
| `age_band` | NVARCHAR(10) | Text | `str` |
| `loyalty_member` | NVARCHAR(3) | Text | `str` |
| `registration_date` | DATE | Date | `datetime64[ns]` |
| `status` | NVARCHAR(20) | Text | `str` |

### 3.3 `dim_product.csv`

| Column | SQL Server Type | Power Query Type | pandas dtype |
|--------|-----------------|------------------|--------------|
| `product_id` | VARCHAR(10) | Text | `str` |
| `product_name` | NVARCHAR(200) | Text | `str` |
| `category` | NVARCHAR(30) | Text | `str` |
| `brand` | NVARCHAR(50) | Text | `str` |
| `unit_price` | INT | Whole Number | `int64` |
| `unit_cost` | INT | Whole Number | `int64` |
| `is_premium` | NVARCHAR(3) | Text | `str` |
| `is_seasonal` | NVARCHAR(3) | Text | `str` |
| `popularity_weight` | DECIMAL(6,3) | Decimal Number | `float64` |
| `margin_pct` | DECIMAL(5,2) | Decimal Number | `float64` |
| `status` | NVARCHAR(20) | Text | `str` |

### 3.4 `dim_date.csv`

| Column | SQL Server Type | Power Query Type | pandas dtype |
|--------|-----------------|------------------|--------------|
| `date_id` | CHAR(8) | Text | `str` |
| `date` | DATE | Date | `datetime64[ns]` |
| `day` | TINYINT | Whole Number | `int64` |
| `month` | TINYINT | Whole Number | `int64` |
| `month_name` | NVARCHAR(10) | Text | `str` |
| `year` | INT | Whole Number | `int64` |
| `quarter` | NVARCHAR(3) | Text | `str` |
| `day_of_week` | NVARCHAR(10) | Text | `str` |
| `is_weekend` | BIT | True/False | `bool` |
| `is_month_start` | BIT | True/False | `bool` |
| `is_month_end` | BIT | True/False | `bool` |
| `is_holiday` | BIT | True/False | `bool` |
| `holiday_name` | NVARCHAR(50) | Text (nullable) | `str` (may be empty) |

### 3.5 `fact_sales.csv`

| Column | SQL Server Type | Power Query Type | pandas dtype |
|--------|-----------------|------------------|--------------|
| `sale_id` | VARCHAR(20) | Text | `str` |
| `date` | DATE | Date | `datetime64[ns]` |
| `date_id` | CHAR(8) | Text | `str` |
| `customer_id` | VARCHAR(10) | Text | `str` |
| `store_id` | VARCHAR(10) | Text | `str` |
| `product_id` | VARCHAR(10) | Text | `str` |
| `quantity` | INT | Whole Number | `int64` |
| `unit_price` | INT | Whole Number | `int64` |
| `discount` | INT | Whole Number | `int64` |
| `sales_amount` | BIGINT | Whole Number | `int64` |
| `profit_amount` | BIGINT | Whole Number | `int64` |

---

## 4. Foreign-Key Relationships

| Child Table | Child Column | Parent Table | Parent Column |
|-------------|--------------|--------------|---------------|
| `fact_sales` | `date_id` | `dim_date` | `date_id` |
| `fact_sales` | `customer_id` | `dim_customer` | `customer_id` |
| `fact_sales` | `store_id` | `dim_store` | `store_id` |
| `fact_sales` | `product_id` | `dim_product` | `product_id` |

---

## 5. Important Business Rules (data-level)

1. **Sales-amount formula:** `sales_amount = unit_price × quantity
   − discount`. Enforced at generation time, validated in
   `docs/Data_Quality_Validation.md`, and enforced at the database
   layer via a CHECK constraint in `sql/schema.sql`.
2. **Profit-amount formula:** `profit_amount = (unit_price −
   unit_cost) × quantity − discount`. May be **negative** when
   discounts exceed margin (loss-leader scenarios).
3. **Customer minimum activity:** Every `customer_id` in
   `dim_customer` appears in `fact_sales` with **at least 2**
   purchases.
4. **Quantity positivity:** `quantity > 0` for every fact row.
5. **Date validity:** `date` falls within 2022-01-01 .. 2024-12-31,
   inclusive.
6. **No orphan foreign keys:** Every FK value resolves to a valid
   PK in the parent table.

---

## 6. Sample Rows (for quick visual reference)

### 6.1 `dim_store.csv` (first 3 rows)

```
store_id,store_name,city,region,store_segment,opening_date,square_feet,status
STR001,FreshMart Dodoma 001,Dodoma,Dodoma,Supermarket,2021-05-18,2424,Active
STR002,FreshMart Mwanza 002,Mwanza,Mwanza,Hypermarket,2019-05-01,4254,Active
STR003,FreshMart Dar es Salaam 003,Dar es Salaam,Dar es Salaam,Mini-Mart,2021-04-28,371,Active
```

### 6.2 `fact_sales.csv` (first 3 rows)

```
sale_id,date,date_id,customer_id,store_id,product_id,quantity,unit_price,discount,sales_amount,profit_amount
SAL000000001,2022-01-03,20220103,CUS000001,STR010,PRD01299,1,3300,0,3300,750
SAL000000002,2022-12-21,20221221,CUS000001,STR043,PRD00535,1,9350,0,9350,1400
SAL000000003,2023-01-29,20230129,CUS000001,STR034,PRD00026,4,1800,0,7200,1400
```

---

## 7. File Sizes

| File | Approx. Size |
|------|--------------|
| `dim_store.csv` | < 1 KB |
| `dim_customer.csv` | 4.1 MB |
| `dim_product.csv` | 130 KB |
| `dim_date.csv` | 63 KB |
| `fact_sales.csv` | 63 MB |

Total: ~67 MB. The fact table is larger than Excel's worksheet row
limit (1,048,576) when imported as a plain worksheet, but Power
Pivot's Data Model handles millions of rows comfortably. Use Power
Pivot for serious analysis.

---

## 8. Loading Instructions

See `docs/LOADING_GUIDE.md` for step-by-step instructions for SQL
Server, Excel Power Pivot, Power BI, and Python/pandas.

/* =============================================================================
   FreshMart Retail Group — Retail Sales & Revenue Analytics
   Database Schema (Star Schema, SQL Server compatible)
   -----------------------------------------------------------------------------*/

--CREATE DATABASE 

CREATE DATABASE Freshmart_retail_Project;
GO

USE Freshmart_retail_Project;
GO

/* =============================================================================
   DIMENSION TABLES
   ============================================================================= */

--Dim_store

CREATE TABLE Dim_store
(
    store_id        VARCHAR(10)   NOT NULL,
    store_name      NVARCHAR(100) NOT NULL,
    city            NVARCHAR(50)  NOT NULL,
    region          NVARCHAR(50)  NOT NULL,
    store_segment   NVARCHAR(20)  NOT NULL,
    opening_date    DATE          NOT NULL,
    square_feet     INT           NOT NULL,
    status          NVARCHAR(20)  NOT NULL,
    CONSTRAINT PK_dim_store PRIMARY KEY (store_id)
);


--Dim_customer

CREATE TABLE Dim_customer
(
    customer_id        VARCHAR(10)   NOT NULL,
    customer_name      NVARCHAR(100) NOT NULL,
    city               NVARCHAR(50)  NOT NULL,
    region             NVARCHAR(50)  NOT NULL,
    customer_segment   NVARCHAR(20)  NOT NULL,
    gender             NVARCHAR(10)  NOT NULL,
    age_band           NVARCHAR(10)  NOT NULL,
    loyalty_member     NVARCHAR(3)   NOT NULL,
    registration_date  DATE          NOT NULL,
    status             NVARCHAR(20)  NOT NULL,
    CONSTRAINT PK_dim_customer PRIMARY KEY (customer_id)
);


--Dim_product

CREATE TABLE freshmart.dim_product
(
    product_id           VARCHAR(10)   NOT NULL,
    product_name         NVARCHAR(200) NOT NULL,
    category             NVARCHAR(30)  NOT NULL,
    brand                NVARCHAR(50)  NOT NULL,
    unit_price           INT           NOT NULL,
    unit_cost            INT           NOT NULL,
    is_premium           NVARCHAR(3)   NOT NULL,
    is_seasonal          NVARCHAR(3)   NOT NULL,
    popularity_weight    DECIMAL(6,3)  NOT NULL,
    margin_pct           DECIMAL(5,2)  NOT NULL,
    status               NVARCHAR(20)  NOT NULL,
    CONSTRAINT PK_dim_product PRIMARY KEY (product_id)
);


--Dim_date

CREATE TABLE freshmart.dim_date
(
    date_id          CHAR(8)       NOT NULL,
    date             DATE          NOT NULL,
    day              TINYINT       NOT NULL,
    month            TINYINT       NOT NULL,
    month_name       NVARCHAR(10)  NOT NULL,
    year             INT           NOT NULL,
    quarter          NVARCHAR(3)   NOT NULL,
    day_of_week      NVARCHAR(10)  NOT NULL,
    is_weekend       BIT           NOT NULL,
    is_month_start   BIT           NOT NULL,
    is_month_end     BIT           NOT NULL,
    is_holiday       BIT           NOT NULL,
    holiday_name     NVARCHAR(50)  NULL,
    CONSTRAINT PK_dim_date PRIMARY KEY (date_id)
);


/* =============================================================================
   FACT TABLE
   ============================================================================= */

/* -----------------------------------------------------------------------------

   Business rules enforced in data and validated by the DQ document:
   - sales_amount = unit_price * quantity - discount
   - profit_amount = (unit_price - unit_cost) * quantity - discount
   - quantity > 0
   - discount >= 0
   - profit_amount may be negative if discount exceeds margin (loss-leader)
----------------------------------------------------------------------------- */

--Fact_sales

CREATE TABLE Fact_sales
(
    sale_id         VARCHAR(20)   NOT NULL,
    date            DATE          NOT NULL,
    date_id         CHAR(8)       NOT NULL,
    customer_id     VARCHAR(10)   NOT NULL,
    store_id        VARCHAR(10)   NOT NULL,
    product_id      VARCHAR(10)   NOT NULL,
    quantity        INT           NOT NULL,
    unit_price      INT           NOT NULL,
    discount        INT           NOT NULL,
    sales_amount    BIGINT        NOT NULL,
    profit_amount   BIGINT        NOT NULL,
    CONSTRAINT PK_fact_sales PRIMARY KEY (sale_id),
    CONSTRAINT FK_fact_dim_date
        FOREIGN KEY (date_id)
        REFERENCES freshmart.dim_date (date_id),
    CONSTRAINT FK_fact_dim_customer
        FOREIGN KEY (customer_id)
        REFERENCES freshmart.dim_customer (customer_id),
    CONSTRAINT FK_fact_dim_store
        FOREIGN KEY (store_id)
        REFERENCES freshmart.dim_store (store_id),
    CONSTRAINT FK_fact_dim_product
        FOREIGN KEY (product_id)
        REFERENCES freshmart.dim_product (product_id),
    -- Business-rule constraints (defence-in-depth alongside the generator)
    CONSTRAINT CK_fact_sales_quantity_pos CHECK (quantity > 0),
    CONSTRAINT CK_fact_sales_discount_nonneg CHECK (discount >= 0),
    CONSTRAINT CK_fact_sales_sales_amount_formula
        CHECK (sales_amount = unit_price * quantity - discount)
);


/* -----------------------------------------------------------------------------
   Supporting indexes for analytical query patterns
----------------------------------------------------------------------------- */
CREATE NONCLUSTERED INDEX IX_fact_date_id
    ON fact_sales (date_id);

CREATE NONCLUSTERED INDEX IX_fact_customer_id
    ON fact_sales (customer_id);

CREATE NONCLUSTERED INDEX IX_fact_store_id
    ON fact_sales (store_id);

CREATE NONCLUSTERED INDEX IX_fact_product_id
    ON fact_sales (product_id);

CREATE NONCLUSTERED INDEX IX_fact_date
    ON fact_sales (date);


/* =============================================================================
   END OF SCHEMA
   ============================================================================= */




-- =============================================================================
-- VERIFICATION QUERIES (run after loading to confirm row counts)
-- =============================================================================

SELECT 'dim_store'      AS t, COUNT(*) AS n FROM dim_store
UNION ALL SELECT 'dim_customer',  COUNT(*) FROM dim_customer
UNION ALL SELECT 'dim_product',   COUNT(*) FROM dim_product
UNION ALL SELECT 'dim_date',      COUNT(*) FROM dim_date
UNION ALL SELECT 'fact_sales',    COUNT(*) FROM fact_sales
ORDER BY t;

--
-- -- Referential-integrity spot-checks (each should return 0):
 SELECT COUNT(*) AS orphan_fact_customer
 FROM freshmart.fact_sales f
 LEFT JOIN freshmart.dim_customer c ON f.customer_id = c.customer_id
 WHERE c.customer_id IS NULL;
--
 SELECT COUNT(*) AS orphan_fact_store
 FROM freshmart.fact_sales f
 LEFT JOIN freshmart.dim_store s ON f.store_id = s.store_id
 WHERE s.store_id IS NULL;
--
 SELECT COUNT(*) AS orphan_fact_product
 FROM freshmart.fact_sales f
 LEFT JOIN freshmart.dim_product p ON f.product_id = p.product_id
 WHERE p.product_id IS NULL;
--
 SELECT COUNT(*) AS orphan_fact_date
 FROM freshmart.fact_sales f
 LEFT JOIN freshmart.dim_date d ON f.date_id = d.date_id
 WHERE d.date_id IS NULL;
 -- =============================================================================

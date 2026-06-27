# 02 - Business Requirements

## Purpose of this Document

This document captures the functional and non-functional requirements that the SQL Server database must satisfy. It translates the high-level objectives from the project charter into concrete, testable statements that drive schema design, query writing, and reporting decisions.

---

## 1. Stakeholders & User Personas

### 1.1 Primary User — Store Manager

A store manager who monitors daily sales and weekly performance. They need to:

- Quickly identify which days and products drove the week's revenue.
- Compare this week's performance to last week and to the same week last year.
- Drill from a region down to their specific store when an anomaly is flagged.
- Export or screenshot query results for inclusion in weekly store briefings.

### 1.2 Secondary User — Sales Director

A senior stakeholder who consumes the reports monthly and needs a one-page answer to "what changed this month?" without requiring interaction beyond basic parameter passing.

### 1.3 Tertiary User — Recruiter / Peer Reviewer

A technical reviewer evaluating the project as a portfolio artifact. They will inspect the schema, query complexity, indexing, and documentation rather than the dashboard visuals alone.

---

## 2. Functional Requirements

### 2.1 Data Requirements

| ID | Requirement |
|----|-------------|
| FR-D01 | The database must load data from 7 CSV files (categories, products, suppliers, stores, customers, dim_date, sales) |
| FR-D02 | The dataset must include daily sales observations from 2023-01-01 through 2024-12-31 |
| FR-D03 | The data model must include a dedicated date table (DimDate) spanning the full date range of the fact table |
| FR-D04 | The data model must include a product dimension (DimProduct) with category, name, unit, and prices |
| FR-D05 | The data model must include a store dimension (DimStore) with region, manager, and address |
| FR-D06 | The data model must include a customer dimension (DimCustomer) with region, gender, join date, and customer type |
| FR-D07 | The fact table must contain one row per sales transaction, with both TZS prices and quantity |

### 2.2 Filtering Requirements

The reports must allow the user to filter all results by:

| ID | Filter |
|----|--------|
| FR-F01 | Date range (single date or range) |
| FR-F02 | Year and Month (separate parameters) |
| FR-F03 | Region (single or multi-select via WHERE clause) |
| FR-F04 | Store (cascading from region) |
| FR-F05 | Product category (single or multi-select) |
| FR-F06 | Product name (cascading from category) |
| FR-F07 | Payment method (Cash, M-Pesa, Tigo Pesa, Airtel Money, Halopesa, Card) |
| FR-F08 | Customer type (Regular, Frequent, VIP, New) |
| FR-F09 | Supplier (single or multi-select) |

### 2.3 Reporting Requirements

| ID | Requirement |
|----|-------------|
| FR-R01 | The database must contain exactly 6 tables: 5 dimensions, 1 fact, 1 log |
| FR-R02 | Each SP must have a header comment with purpose, parameters, and output description |
| FR-R03 | Each View must have a comment explaining its business use |
| FR-R04 | The Executive Overview section of the README must contain at least 6 KPI highlights |
| FR-R05 | The Holiday Sales report must include Christmas, Easter, Eid, and New Year comparisons |
| FR-R06 | All currency values must display in TZS with thousand separators |
| FR-R07 | All percentage values must display with 1 decimal place |

### 2.4 Analysis Requirements

| ID | Requirement |
|----|-------------|
| FR-A01 | The user must be able to compare any product's sales across all regions in a single query |
| FR-A02 | The user must be able to compare any region's sales across all products in a single query |
| FR-A03 | The user must be able to rank products by total sales (descending) for the selected period |
| FR-A04 | The user must be able to rank stores by total sales (descending) for the selected period |
| FR-A05 | The user must be able to see the percentage gap between a selected store and the national average |
| FR-A06 | The user must be able to see the YoY and MoM growth rate for any selection |
| FR-A07 | The user must be able to see the CAGR for any product over the full date range |
| FR-A08 | The user must be able to see sales volatility (std dev) per product |
| FR-A09 | The user must be able to drill from Region → Store on the regional sales report |
| FR-A10 | The user must be able to identify co-purchased product pairs (market basket) |

### 2.5 Export Requirements

| ID | Requirement |
|----|-------------|
| FR-E01 | The user must be able to export query results to CSV from SSMS |
| FR-E02 | Each chart must be saved as a PNG in the `images/` folder |
| FR-E03 | The README must embed at least 5 chart images |

---

## 3. Non-Functional Requirements

### 3.1 Performance

| ID | Requirement |
|----|-------------|
| NFR-P01 | Full dataset BULK INSERT must complete in under 10 minutes on a mid-range laptop (16 GB RAM) |
| NFR-P02 | Any single query must return in under 5 seconds after a parameter change |
| NFR-P03 | The database file size must remain under 500 MB |

### 3.2 Usability

| ID | Requirement |
|----|-------------|
| NFR-U01 | The database must follow a single, consistent naming convention (PascalCase for tables and columns) |
| NFR-U02 | All tables and columns must be in English (portfolio standard) |
| NFR-U03 | Currency values must use thousand separators (e.g., 1,234,567) |
| NFR-U04 | Percentage values must display with 1 decimal place (e.g., 12.5%) |
| NFR-U05 | Tooltips in chart images must show contextual detail (e.g., product, store, period) |

### 3.3 Maintainability

| ID | Requirement |
|----|-------------|
| NFR-M01 | All SQL scripts must be grouped into folders (`setup/`, `queries/`, `stored_procedures/`, `views/`) |
| NFR-M02 | All SQL scripts must have header comments explaining purpose |
| NFR-M03 | All Power Query-style transformations must be reproducible from the raw CSV alone |
| NFR-M04 | The Python data generator must use a fixed random seed for reproducibility |

### 3.4 Compatibility

| ID | Requirement |
|----|-------------|
| NFR-C01 | The scripts must run in SQL Server 2019 or later |
| NFR-C02 | No custom or third-party tools are required; only native T-SQL is used |

---

## 4. Assumptions

1. The 7-CSV schema remains stable across regenerations (columns documented in `05_Data_Dictionary.md`).
2. The user has SQL Server 2019 or later installed locally.
3. The dataset is generated by the Python script and placed in `sql/data/raw/`.
4. TZS is the only currency; no FX conversion is required.

---

## 5. Constraints

1. No Power BI / Premium capacity — SQL Server only.
2. No real-time data — daily-batch refresh.
3. No external data sources — single set of 7 CSVs.
4. No row-level security — single-user portfolio context.

---

## 6. Acceptance Criteria

The database is considered to meet these requirements when:

- All FR- requirements can be traced to a specific table, query, or SP in the project.
- All NFR- requirements are validated by manual inspection or measurement.
- The traceability matrix in `11_Report_Requirements.md` is fully populated.

# 08 - Data Model

## Purpose of this Document

This document specifies the data model used in the FreshMartTanzania database: the tables, columns, relationships, cardinalities, cross-filter directions, and design rationale. It is the authoritative reference for anyone reviewing the schema in SSMS.


---

## 1. Modeling Approach

The model uses a **star schema** with a single fact table and six conformed dimension tables. This approach is preferred over a flat denormalized table because:

- It minimizes storage (dimension values stored once, not repeated on every fact row).
- It improves query performance (smaller fact table, indexed dimension keys).
- It enables clean time intelligence (dedicated DimDate).
- It supports drilldown across hierarchies (Region → Store, Category → Product).
- It separates filter context (dimensions) from measure context (fact).

---

## 2. Tables

### Fact Table: FactSales

| Column | Type | Notes |
|--------|------|-------|
| sales_id | BIGINT | PK |
| date_id | INT | FK to DimDate |
| customer_id | INT | FK to DimCustomer |
| store_id | INT | FK to DimStore |
| product_id | INT | FK to DimProduct |
| supplier_id | INT | FK to DimSupplier |
| quantity | INT | Quantity purchased |
| price | DECIMAL(18,2) | Unit price at time of sale |
| discount | DECIMAL(18,2) | Discount amount |
| payment_method | NVARCHAR(20) | Payment method |
| total_amount | DECIMAL(18,2) | Transaction total |

> Note: descriptive columns like `customer_name`, `store_name`, `product_name`, `category_name`, `region` are deliberately **not** stored in the fact table — they live in the dimension tables and are accessed via relationships.

---

### Dimension Tables

| Table | PK | Row Count | Purpose |
|-------|----|----|---------|
| dim.DimDate | date_id | 731 | Calendar for 2023-2024 |
| dim.DimCustomer | customer_id | 50,000 | FreshMart customers |
| dim.DimStore | store_id | 30 | FreshMart stores |
| dim.DimProduct | product_id | 241 | Products sold |
| dim.DimCategory | category_id | 20 | Product categories |
| dim.DimSupplier | supplier_id | 100 | Product suppliers |

---

## 3. Relationships

| # | From (1) | To (Many) | Cardinality | Cross-Filter Direction | Active |
|---|----------|-----------|-------------|------------------------|--------|
| 1 | DimDate.date_id | FactSales.date_id | 1:Many | Single | Yes |
| 2 | DimCustomer.customer_id | FactSales.customer_id | 1:Many | Single | Yes |
| 3 | DimStore.store_id | FactSales.store_id | 1:Many | Single | Yes |
| 4 | DimProduct.product_id | FactSales.product_id | 1:Many | Single | Yes |
| 5 | DimSupplier.supplier_id | FactSales.supplier_id | 1:Many | Single | Yes |
| 6 | DimCategory.category_id | DimProduct.category_id | 1:Many | Single | Yes |

### Design Notes

- **Single-direction cross-filtering** is used on all relationships. Bi-directional filtering is avoided unless explicitly required (e.g., for a many-to-many pattern), because it can degrade performance and produce unexpected results.
- All six relationships are **active**. There are no inactive relationships in this model.
- All joins use **integer keys** (date_id, customer_id, store_id, product_id, supplier_id, category_id) rather than text — this is materially faster on large fact tables.

---

## 4. ERD Diagram

![FreshMart Data Model](../Images/Assets/f72969ef-6fbf-4e05-b089-7d7a981e6df1.png)


## 5. Why Not a Single Flat Table?

A flat table (one big denormalized table) would have been simpler to build but has several disadvantages for an intermediate portfolio project:

| Criterion | Star Schema | Flat Table |
|-----------|-------------|------------|
| Storage efficiency | High — dim values stored once | Low — repeated on every fact row |
| Query performance | Fast — small fact, indexed keys | Slower — wider table |
| Time intelligence | Clean — DimDate defined | Awkward — no dedicated date table |
| Drilldown hierarchy | Native via DimStore/DimProduct | Must be re-built per query |
| Maintainability | High — schema changes are localized | Low — schema changes ripple through queries |
| Portfolio signal | Strong — demonstrates modeling skill | Weak — looks like beginner work |

---

## 6. Aggregations & Performance

For the expected dataset size (~1.27M rows), no aggregation tables are needed. The indexes above are sufficient. If the dataset were to grow above ~5 million rows, consider:

- Adding an aggregated fact table at the year × region × product level.
- Configuring the aggregation table in SQL Server's indexed views.
- Routing most queries to the aggregated table and only drilling to detail on demand.

This is **out of scope** for the current project.

---

## 7. Validation Checklist

Before publishing the database, verify:

- [ ] All six relationships are active and 1:many.
- [ ] DimDate covers the full date range of FactSales with no gaps (731 days).
- [ ] No bi-directional relationships exist.
- [ ] All fact-table foreign keys are integers.
- [ ] The relationship view in SSMS matches the ASCII diagram above.
- [ ] All 11 indexes are created.
- [ ] All CHECK constraints are active.

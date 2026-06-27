# FreshMart Retail Group — Portfolio Dataset

**Domain:** Retail Sales and Revenue Analytics

**Schema Style:** Star Schema (SQL Server)

**Dataset Window:** 2022-01-01 → 2024-12-31 (3 full calendar years)

**Currency:** Tanzanian Shillings (TZS)

**License:** MIT (see [LICENSE](LICENSE))

---

![FreshMart Banner](Images/Assets/ChatGPT%20Image%20Jun%2026,%202026,%2007_25_34%20PM.png)

## 1. What's In This Project

```
freshmart-retail-group/
│
├── README.md                       ← You are here.
├── PROJECT_STRUCTURE.md            ← Folder-by-folder guide + what to showcase.
├── LICENSE                         ← MIT (portfolio-friendly).
├── .gitignore                      ← Git exclusions.
│
├── docs/                           ← All written documentation.
│   ├── Business_Requirements_Document.md   ← Scope, business rules, acceptance criteria.
│   ├── Data_Dictionary.md                  ← Every table, column, domain, rule.
│   ├── Data_Quality_Validation.md          ← 26 automated checks (all PASS).
│   ├── LOADING_GUIDE.md                    ← Step-by-step SQL Server + Excel + Power BI.
│   ├── PORTFOLIO_SHOWCASE.md               ← Interview talking points + CV bullets.
│   └── ERD.md                              ← Entity-Relationship Diagram (Mermaid).
│
├── sql/                            ← SQL schema and loading scripts.
│   ├── schema.sql                  ← CREATE TABLE statements ONLY (with FK + CHECK constraints).
│   └── sample_bulk_insert.sql      ← BULK INSERT examples (data loading, NOT analysis).
│
├── data/                           ← The CSV datasets (the actual deliverable).
│   ├── README.md                   ← Describes each CSV + column data types.
│   ├── dim_store.csv               ← 45 rows
│   ├── dim_customer.csv            ← 50,000 rows
│   ├── dim_product.csv             ← 1,500 rows
│   ├── dim_date.csv                ← 1,096 rows
│   └── fact_sales.csv              ← ~820,000 rows
│
└── scripts/                        ← Data-generation and verification code.
    ├── generate_freshmart_data.py  ← Reproducible generator (seeded).
    └── verify_freshmart_data.py    ← Independent CSV validator.
```

---

## 2. Dataset Snapshot

| Table | Type | Grain | Rows |
|-------|------|-------|------|
| `dim_store` | Dimension | One row per store | 45 |
| `dim_customer` | Dimension | One row per registered customer | 50,000 |
| `dim_product` | Dimension | One row per product (SKU) | 1,500 |
| `dim_date` | Dimension | One row per calendar day | 1,096 |
| `fact_sales` | Fact | One row per sale line item | 818,636 |

**Schema (see [docs/ERD.md](docs/ERD.md) for the full Mermaid diagram):**


![FreshMart Star Schema ER Diagram](Images/Assets/f72969ef-6fbf-4e05-b089-7d7a981e6df1.png)
  
---

## 3. Business Context

FreshMart Retail Group is a fictional supermarket chain operating 45
stores across mainland Tanzania. The chain sells grocery and household
products across ten categories, serves a registered customer base of
50,000 loyalty members, and processes roughly 820,000 product line
items per three-year analytics window.

Store formats range from large Hypermarkets in Dar es Salaam and
Mwanza to Express and Mini-Mart formats in smaller cities such as
Singida and Kigoma. Customers are classified into four spending
tiers (Platinum / Gold / Silver / Bronze) that drive purchase
frequency, basket size, and premium-product affinity.

Full business context is documented in
[docs/Business_Requirements_Document.md](docs/Business_Requirements_Document.md).

---

## 4. Realism Features

The dataset is intentionally non-uniform to mirror real retail
behaviour:

- **Popular products sell more often** — per-SKU `popularity_weight`
  drives product sampling.
- **Premium products sell less frequently** — 70-85% weight
  reduction for `is_premium = Yes`; premium affinity varies by
  customer tier.
- **High-volume products have lower margins** — margin ranges
  dampened for high-popularity categories.
- **Seasonality** — per-category, per-month weight multipliers
  (Christmas peak, Easter bump, mango season, vegetable harvest).
- **Holiday spikes** — Christmas Day 2.20×, Easter 1.50×, Eid
  1.45-1.50×, pre-populated in `dim_date.holiday_name`.
- **Store performance varies** — Hypermarket 2.20× vs Mini-Mart
  0.45× baseline, plus ±15% per-store variance.
- **Customer spending varies** — Platinum (3%, 60-180 purchases) to
  Bronze (50%, 2-10 purchases).
- **Geographic concentration** — Dar es Salaam ~28% of stores and
  customers.
- **Discount realism** — ~10% of lines discounted at 5-20% off.

Every customer has **at least 2 purchases**. There are **no orphan
records** of any kind. Every foreign key resolves to a valid primary
key. Full details in
[docs/Data_Quality_Validation.md](docs/Data_Quality_Validation.md).

---

## 5. How to Use This Dataset

See [docs/LOADING_GUIDE.md](docs/LOADING_GUIDE.md) for complete,
step-by-step instructions for:

- **SQL Server** (SSMS or Azure Data Studio) — via `schema.sql` +
  `sample_bulk_insert.sql`.
- **Excel Power Pivot** — single-table quick pivot OR full star
  schema with DAX measures.

---

## 6. How to Regenerate the Dataset

The dataset is reproducible. To regenerate it (or to produce a
variant with different row counts, dates, or distributions):

1. Locate the generator script at
   `scripts/generate_freshmart_data.py`.
2. Edit the configuration block at the top of the script:
   ```python
   OUTPUT_DIR         = ".../freshmart-retail-group/data"
   RANDOM_SEED        = 20240118
   DATE_START         = date(2022, 1, 1)
   DATE_END           = date(2024, 12, 31)
   N_STORES_TARGET    = 45
   N_CUSTOMERS_TARGET = 50_000
   N_PRODUCTS_TARGET  = 1_500
   N_SALES_TARGET     = 600_000
   ```
3. Run the script:
   ```bash
   python scripts/generate_freshmart_data.py
   ```
4. The script prints a validation summary at the end and aborts
   with an `AssertionError` if any check fails. If you see
   `ALL CHECKS PASSED`, the regenerated CSVs in `data/` are safe to
   use.

The fixed seed guarantees that re-running the script with unchanged
configuration produces byte-identical output.

To independently verify the CSVs on disk (separate from the
generator's in-memory checks):

```bash
python scripts/verify_freshmart_data.py
```

---

## 7. Acceptance Criteria — Status

All criteria from BRD §6 are met:

- [x] Row counts within specified ranges (45 / 50,000 / 1,500 / 1,096 / 818,636)
- [x] No duplicate primary keys in any table
- [x] No null primary keys in any table
- [x] No orphan foreign keys
- [x] Every customer has ≥ 2 purchases
- [x] Every customer appears in the fact table
- [x] Sales-amount formula holds (sales = price × qty − discount)
- [x] Quantity is strictly positive for every sale
- [x] Sale dates fall within 2022-01-01 .. 2024-12-31
- [x] SQL schema file contains CREATE TABLE statements only
- [x] All documentation files present and complete
- [x] Dataset loads into Excel Power Pivot without transformation

---


## 9. License and Attribution

This is a **fictional dataset** created for portfolio demonstration
and educational purposes. It is not derived from any real Tanzanian
retailer and does not contain any real personally identifiable
information. Licensed under the MIT License — see [LICENSE](LICENSE).

If you use this dataset in a public portfolio, an attribution such
as *"Dataset: FreshMart Retail Group (fictional, portfolio
project)"* is appreciated but not required.

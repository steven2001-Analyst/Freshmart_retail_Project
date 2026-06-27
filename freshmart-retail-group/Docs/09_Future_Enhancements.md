# 16 - Future Enhancements

## Purpose of this Document

This document lists potential enhancements that would extend the current project beyond its intermediate-portfolio scope. Each enhancement is described with its rationale, required data, estimated effort, and the analytical question it would unlock. These are intentionally out of scope for the current project but serve as a roadmap for next-phase work.

---

## 1. External Data Integration

### 1.1 Rainfall and Climate Data

| Attribute | Value |
|-----------|-------|
| Enhancement | Integrate monthly rainfall data from CHIRPS or TAMSAT for each Tanzanian region |
| Rationale | Food product sales (sugar, flour, rice) are hypothesized to be climate-driven; testing this requires rainfall data |
| Required data | CHIRPS or TAMSAT monthly rainfall rasters, aggregated to Admin1 region |
| Effort | Medium — data is freely available; integration is straightforward; the analysis layer is the hard part |
| New questions unlocked | "Does a 20% rainfall deficit in a region predict a > 15% drop in food product sales within 3 months?" |
| Priority | High |

### 1.2 Population Data

| Attribute | Value |
|-----------|-------|
| Enhancement | Add per-region population from the Tanzania National Bureau of Statistics |
| Rationale | Enables per-capita sales estimates and population-weighted sales indices |
| Required data | NBS population census data (2012 and 2022) with inter-census projections |
| Effort | Low — single-table join on region |
| New questions unlocked | "Which regions have the largest population exposed to high food prices?" |
| Priority | Medium |

### 1.3 CPI and Inflation Data

| Attribute | Value |
|-----------|-------|
| Enhancement | Add Tanzania CPI (national and food-specific) from NBS |
| Rationale | Allows decomposition of nominal sales growth into real growth vs. general inflation |
| Required data | NBS CPI time series, monthly, with food sub-index |
| Effort | Low |
| New questions unlocked | "Is sales growth outpacing general food inflation?" |
| Priority | High |

### 1.4 Exchange Rate Data

| Attribute | Value |
|-----------|-------|
| Enhancement | Add daily TZS/USD exchange rate from Bank of Tanzania |
| Rationale | Allows USD-denominated sales analysis for international comparison |
| Required data | Daily TZS/USD exchange rate from Bank of Tanzania |
| Effort | Low |
| New questions unlocked | "What would current-dollar sales look like if we used today's FX rate?" |
| Priority | Medium |

### 1.5 Agricultural Production Data

| Attribute | Value |
|-----------|-------|
| Enhancement | Add annual crop production volumes by region (maize, rice, sugar cane) |
| Rationale | Links supply-side data to sales movements, enabling supply-demand analysis |
| Required data | FAOSTAT or Tanzania Ministry of Agriculture production statistics |
| Effort | Medium — annual data, requires careful alignment with monthly sales series |
| New questions unlocked | "Does a 10% production shortfall in a region predict a > 20% sales increase?" |
| Priority | Medium |

### 1.6 Fuel Price Data

| Attribute | Value |
|-----------|-------|
| Enhancement | Add monthly fuel prices from Ewura |
| Rationale | Transport costs affect product prices and supplier margins |
| Required data | Monthly fuel prices from Ewura |
| Effort | Low |
| New questions unlocked | "How strongly do fuel prices predict supplier price changes?" |
| Priority | Medium |

---

## 2. Analytical Enhancements

### 2.1 Sales Forecast Model

| Attribute | Value |
|-----------|-------|
| Enhancement | Add a 6-month-ahead forecast for the top 5 Class A products using ARIMA or Prophet |
| Rationale | Shifts the database from descriptive to anticipatory |
| Required data | The existing dataset is sufficient; the model is the new component |
| Effort | High — model development, validation, and integration via Python/R scripts or SQL Server Machine Learning Services |
| New questions unlocked | "What is the expected Sugar 1kg Azania sales in 6 months, and what is the 80% confidence interval?" |
| Priority | High |

### 2.2 Anomaly Detection Model

| Attribute | Value |
|-----------|-------|
| Enhancement | Replace the simple 2σ spike flag with a proper anomaly detection model (e.g., Isolation Forest, STL decomposition) |
| Rationale | The current rule treats all observations the same; a model can learn seasonality and trend before flagging |
| Required data | Existing dataset |
| Effort | Medium |
| New questions unlocked | "Which observations are anomalous after accounting for expected seasonal patterns?" |
| Priority | Medium |

### 2.3 Market Integration Analysis

| Attribute | Value |
|-----------|-------|
| Enhancement | Compute pairwise sales correlations between stores over rolling windows; cluster stores into integration groups |
| Rationale | Identifies which stores share customer bases and which are independent |
| Required data | Existing dataset |
| Effort | Medium — T-SQL is not ideal for correlation matrices; consider Python integration |
| New questions unlocked | "How many distinct store clusters exist in Tanzania, and which regions belong to each?" |
| Priority | Low |

### 2.4 Price Transmission Analysis

| Attribute | Value |
|-----------|-------|
| Enhancement | Test whether supplier price changes transmit to retail selling prices with a lag |
| Rationale | If transmission is slow or incomplete, customers may not benefit from supplier price drops |
| Required data | Existing dataset, with time-series of supplier prices vs. selling prices |
| Effort | High — requires time-series econometrics (Granger causality, VECM) |
| New questions unlocked | "How long does it take for a supplier price shock to reach retail customers?" |
| Priority | Low |

### 2.5 Customer Lifetime Value (CLV) Model

| Attribute | Value |
|-----------|-------|
| Enhancement | Build a CLV model that predicts the future value of each customer based on their RFM scores and purchase history |
| Rationale | CLV enables smarter marketing spend allocation — invest where future value is highest |
| Required data | Existing dataset |
| Effort | High — requires probabilistic modeling (e.g., BG/NBD model) |
| New questions unlocked | "Which customers should we spend marketing dollars on to maximize ROI?" |
| Priority | Medium |

---

## 3. Visualization Enhancements

### 3.1 Power BI Dashboard

| Attribute | Value |
|-----------|-------|
| Enhancement | Build a Power BI dashboard on top of this SQL database for executive consumption |
| Rationale | SQL reports are powerful but require technical skills; a dashboard would let the CEO self-serve |
| Effort | High — requires Power BI development |
| Priority | High |

### 3.2 Web Dashboard (Next.js)

| Attribute | Value |
|-----------|-------|
| Enhancement | Build a Next.js web dashboard that reads from SQL Server |
| Rationale | Some users don't have Power BI licenses |
| Effort | High |
| Priority | Low |

### 3.3 Geographic Map

| Attribute | Value |
|-----------|-------|
| Enhancement | Add a Tanzania map showing sales per region with color intensity |
| Rationale | Visual is more intuitive for regional patterns than tables |
| Effort | Medium |
| Priority | Medium |

### 3.4 Mobile Layout

| Attribute | Value |
|-----------|-------|
| Enhancement | Create mobile-friendly report layouts for store managers |
| Rationale | Store managers use phones in the field |
| Effort | Medium |
| Priority | Low |

### 3.5 Smart Narrative

| Attribute | Value |
|-----------|-------|
| Enhancement | Add auto-generated text summaries for each report (e.g., "December sales were 45% above the monthly average, driven by Christmas shopping") |
| Rationale | Speeds up monthly briefing preparation |
| Effort | Low — built-in feature in Power BI |
| Priority | Medium |

---

## 4. Operational Enhancements

### 4.1 Publish to Power BI Service

| Attribute | Value |
|-----------|-------|
| Enhancement | Publish the dashboard to Power BI Service with scheduled refresh |
| Rationale | Enables shared access and automated monthly refresh |
| Effort | Low — requires Power BI Pro license and gateway |
| Priority | High (if project moves to production) |

### 4.2 Row-Level Security

| Attribute | Value |
|-----------|-------|
| Enhancement | Implement RLS so each store manager sees only their store's data |
| Rationale | Required for multi-user production deployment |
| Effort | Medium — T-SQL RLS predicate functions + Active Directory integration |
| Priority | Medium |

### 4.3 Versioned Dataset Snapshots

| Attribute | Value |
|-----------|-------|
| Enhancement | Archive a snapshot of the raw CSV at each refresh, enabling historical reconstruction |
| Rationale | Future regenerations may change the data; snapshots preserve what was known at each analysis date |
| Effort | Low — file naming convention |
| Priority | Low |

### 4.4 Automated Data Quality Tests

| Attribute | Value |
|-----------|-------|
| Enhancement | Add tSQLt unit tests that run automatically on refresh |
| Rationale | Catches schema drift and query regressions early |
| Effort | Medium — requires tSQLt setup |
| Priority | Low |

### 4.5 SQL Server Agent Jobs

| Attribute | Value |
|-----------|-------|
| Enhancement | Create SQL Server Agent jobs for automated data refresh and report generation |
| Rationale | Eliminates manual refresh; ensures reports are always up-to-date |
| Effort | Medium |
| Priority | Medium |

---

## 5. Documentation Enhancements

### 5.1 Video Walkthrough

| Attribute | Value |
|-----------|-------|
| Enhancement | Record a 5-minute walkthrough video demonstrating the database and the documentation |
| Rationale | Many recruiters prefer video over reading the README |
| Effort | Low — screen recording + voiceover |
| Priority | Medium |

### 5.2 Interactive Web Version

| Attribute | Value |
|-----------|-------|
| Enhancement | Publish a public web version of the report via Power BI Service (with appropriate data sensitivity review) |
| Rationale | Lets recruiters interact with the dashboard without installing Power BI Desktop |
| Effort | Low — built-in "Publish to Web" feature |
| Priority | Medium |

### 5.3 Interactive SQL Demo

| Attribute | Value |
|-----------|-------|
| Enhancement | Build a web-based SQL console that lets recruiters run pre-defined queries against the database |
| Rationale | Demonstrates SQL capability interactively |
| Effort | High — requires web development |
| Priority | Low |

---

## 6. Summary of Enhancement Priorities

| Priority | Enhancements |
|----------|--------------|
| High | Rainfall integration, CPI integration, Forecast model, Power BI dashboard, Power BI Service publishing |
| Medium | Population, FX rate, Production data, Fuel prices, Anomaly detection, CLV model, Smart Narrative, RLS, Video walkthrough, Web version, SQL Agent jobs |
| Low | Market integration, Price transmission, Web dashboard, Mobile layout, Versioned snapshots, Automated tests, Interactive demo |

---

## 7. What I Would Do Next (If Continuing the Project)

If I were to extend this project into a more advanced portfolio piece, I would prioritize:

1. **Power BI dashboard** — adds visual layer on top of SQL database; addresses the "directors need visuals, not SQL" gap.
2. **Prophet forecasting for top 5 Class A products** — converts the database from descriptive to predictive.
3. **Rainfall integration + food product sales analysis** — strongest analytical story; tests the climate-sales hypothesis.
4. **Publish to Power BI Service with scheduled refresh** — makes it a live, shareable artifact.

These four enhancements together would move the project from "intermediate SQL portfolio" to "advanced analytics product."

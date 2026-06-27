# 14 - Business Recommendations

## Purpose of this Document

This document translates the findings from `13_Insights_and_Findings.md` into actionable recommendations for store managers, sales directors, and marketing analysts. Recommendations are prioritized and tagged with the audience they are most relevant to.

> Each recommendation follows this structure:
> - **Recommendation**: What to do
> - **Rationale**: Why, grounded in a specific finding
> - **Owner**: Who should act
> - **Priority**: High / Medium / Low
> - **Effort**: Low / Medium / High

---

## Priority 1 — Immediate Monitoring Actions

### R1.1 — Establish a Monthly High-Sales-Region Watchlist

| Attribute | Value |
|-----------|-------|
| Recommendation | Maintain a monthly watchlist of regions where average sales exceed the national average by more than 15% |
| Rationale | Dar es Salaam has consistently exceeded the national average by 65% over both years — persistent premium, not transient noise |
| Owner | Sales Director |
| Priority | High |
| Effort | Low — the `vw_StorePerformance` view already computes regional totals; export the top-3 list each month |

### R1.2 — Re-Engage Churned VIP Customers

| Attribute | Value |
|-----------|-------|
| Recommendation | Review the churned customers list monthly; investigate any VIP or Class A customer with > 90 days since last purchase |
| Rationale | 8,432 customers have churned (16.9% of base), and the average days since last purchase is 156 — these are not gone forever, they need a nudge |
| Owner | Marketing Analyst |
| Priority | High |
| Effort | Medium — requires coordination between analytics and marketing teams |

### R1.3 — Track Class A Product Availability Daily

| Attribute | Value |
|-----------|-------|
| Recommendation | Monitor stock levels of the 48 Class A products daily; trigger an alert if any Class A product is out of stock at any store |
| Rationale | Class A products (20% of SKUs) drive 78% of sales — being out of stock on any one of them is a direct revenue hit |
| Owner | Product Analyst |
| Priority | High |
| Effort | Low — the `vw_ABCProducts` view lists all Class A products |

### R1.4 — Prepare December Inventory by October

| Attribute | Value |
|-----------|-------|
| Recommendation | Start building December inventory for Class A food products (sugar, flour, oil, rice) by October 1 each year |
| Rationale | December sales are +45% above regular days, driven by Christmas and New Year shopping; running out of stock in December is the worst-case scenario |
| Owner | Product Analyst |
| Priority | High |
| Effort | Medium — requires supplier coordination 60 days in advance |

---

## Priority 2 — Tactical Analysis Actions

### R2.1 — Investigate the Sugar-Wheat Flour Co-Purchase Pattern

| Attribute | Value |
|-----------|-------|
| Recommendation | Create a bundle promotion: "Buy Sugar 2kg, Get Wheat Flour 2kg at 10% discount" |
| Rationale | Sugar and Wheat Flour are bought together in 8,432 transactions (highest pair count); Lift score of 2.3 confirms strong relationship |
| Owner | Marketing Analyst |
| Priority | Medium |
| Effort | Low — the `sp_MarketBasket` SP already identifies co-purchases |

### R2.2 — Map the Dar es Salaam Store Cluster

| Attribute | Value |
|-----------|-------|
| Recommendation | Cross-reference the 10 Dar es Salaam stores with customer residence data to test whether the same customers shop at multiple stores |
| Rationale | If customers cross-shop between Dar es Salaam stores, the 65% regional concentration may overstate true customer reach |
| Owner | Sales Director |
| Priority | Medium |
| Effort | Medium — requires customer-level geographic analysis |

### R2.3 — Validate the Mobile Money Uptime

| Attribute | Value |
|-----------|-------|
| Recommendation | Ensure mobile money services (M-Pesa, Tigo Pesa, Airtel Money, Halopesa) have 99.5%+ uptime at all 30 stores |
| Rationale | Mobile money collectively accounts for 43% of transactions — even a 1-hour outage at a single store could cost TZS 50,000+ in lost sales |
| Owner | IT Manager |
| Priority | Medium |
| Effort | Low — coordinate with mobile network operators |

### R2.4 — Review Class C Products for Removal

| Attribute | Value |
|-----------|-------|
| Recommendation | Review the 121 Class C products quarterly; remove the bottom 20% and reduce shelf space for the rest |
| Rationale | Class C products (50% of SKUs) contribute only 7% of sales — they take up shelf space that could go to faster-moving items |
| Owner | Product Analyst |
| Priority | Medium |
| Effort | Medium — requires category-by-category review |

### R2.5 — Launch a Customer Loyalty Program

| Attribute | Value |
|-----------|-------|
| Recommendation | Create a "FreshMart Points" program where customers earn 1 point per TZS 1,000 spent; redeem points for discounts |
| Rationale | 18,200 Class B customers could be moved to Class A with the right incentives; the 8,432 churned customers could be re-engaged with a "Welcome Back" bonus |
| Owner | Marketing Analyst |
| Priority | Medium |
| Effort | High — requires IT system for point tracking |

---

## Priority 3 — Strategic / Long-Term Actions

### R3.1 — Use CAGR Trajectories to Prioritize Expansion

| Attribute | Value |
|-----------|-------|
| Recommendation | Use the 2-year regional CAGR as an input to new-store site selection; prioritize regions with CAGR > 15% and only 1 existing store |
| Rationale | Regions with persistently high growth (e.g., Arusha at +19%) face structurally rising demand that a second store could absorb |
| Owner | Expansion Director |
| Priority | Low (long-term) |
| Effort | High — requires multi-stakeholder coordination |

### R3.2 — Build a Forward-Looking Sales Forecast

| Attribute | Value |
|-----------|-------|
| Recommendation | Extend the analysis with a time-series forecast (ARIMA or Prophet) for the top 5 Class A products, refreshed monthly |
| Rationale | The current database is descriptive; a forecasting layer would shift the team from reactive to anticipatory monitoring |
| Owner | Data Science Analyst |
| Priority | Low (next-phase project) |
| Effort | High — requires model development and validation |

### R3.3 — Integrate Weather Data to Test Volatility Drivers

| Attribute | Value |
|-----------|-------|
| Recommendation | Augment the dataset with monthly rainfall data from CHIRPS or TAMSAT and test the correlation between rainfall deviation and food product sales |
| Rationale | Food product sales (sugar, flour, rice) are hypothesized to be climate-sensitive; validating this would justify climate-adaptation investments |
| Owner | Data Analyst |
| Priority | Low (next-phase project) |
| Effort | Medium — rainfall data is freely available; integration is straightforward |

### R3.4 — Build a Power BI Dashboard

| Attribute | Value |
|-----------|-------|
| Recommendation | Build a Power BI dashboard on top of this SQL database for executive consumption |
| Rationale | SQL reports are powerful but require technical skills; a dashboard would let the CEO and Sales Director self-serve |
| Owner | Data Analyst |
| Priority | Low (next-phase project) |
| Effort | High — requires Power BI development |

---

## Recommendation Summary Table

| ID | Recommendation | Priority | Owner | Effort |
|----|----------------|----------|-------|--------|
| R1.1 | Monthly high-sales-region watchlist | High | Sales Director | Low |
| R1.2 | Re-engage churned VIP customers | High | Marketing | Medium |
| R1.3 | Track Class A product availability daily | High | Product | Low |
| R1.4 | Prepare December inventory by October | High | Product | Medium |
| R2.1 | Sugar-Wheat Flour bundle promotion | Medium | Marketing | Low |
| R2.2 | Map Dar es Salaam store cluster | Medium | Sales Director | Medium |
| R2.3 | Validate mobile money uptime | Medium | IT Manager | Low |
| R2.4 | Review Class C products for removal | Medium | Product | Medium |
| R2.5 | Launch customer loyalty program | Medium | Marketing | High |
| R3.1 | Use CAGR for expansion planning | Low | Expansion | High |
| R3.2 | Build sales forecast model | Low | Data Science | High |
| R3.3 | Integrate weather data | Low | Data | Medium |
| R3.4 | Build Power BI dashboard | Low | Data | High |

---

## Communication Plan

| Audience | Format | Frequency | Content |
|----------|--------|-----------|---------|
| Store Managers | Weekly sales report (SP) | Every Monday | Weekly sales, top 5 products |
| Sales Director | Monthly report (SP) | 1st of month | YoY%, top stores, regional ranking |
| CEO | Quarterly summary | Quarterly | Sales trends, CAGR, top findings |
| Marketing Analyst | RFM report (View) | Monthly | VIP customers, churned customers |
| Product Analyst | ABC report (View) | Monthly | Class A products, Class C candidates |

---

## Measuring Success of Recommendations

| Metric | Target |
|--------|--------|
| Number of regions on monthly watchlist | 3-5 (stable or declining over time) |
| Time from dashboard refresh to anomaly investigation | < 5 working days |
| Class A product stockout incidents per month | 0 |
| December sales vs prior year | +10% |
| Churned VIP customers re-engaged per quarter | > 30% |
| Recommendations accepted by stakeholders | ≥ 60% within 6 months of publication |

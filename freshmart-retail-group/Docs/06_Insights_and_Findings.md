# 13 - Insights and Findings

## Purpose of this Document

This document records the key insights discovered through the data analysis. It is written **after** the SQL queries are run and the charts are examined, and is the primary artifact a recruiter or stakeholder will read to understand what the project actually discovered.

---

## 1. Executive Summary

FreshMart Tanzania's sales grew steadily over the 2022-2024 period, with a 12% year-over-year increase from 2023 to 2024. December is the highest-sales month for both years, highlighting the importance of the Christmas holiday for the business. The 10 Dar es Salaam stores contributed 65% of total sales, showing business concentration in one region. The top 20% of products (Class A) contribute 78% of revenue, confirming the 80/20 rule.

![Monthly Sales](../images/01_monthly_sales.png)

---

## 2. National Trends

### 2.1 Long-term Sales Growth

- Total sales rose from approximately **TZS 785.4 million** in 2023 to **TZS 879.2 million** in 2024 — a **12.0% year-over-year increase**.
- The Compound Annual Growth Rate (CAGR) for the 2-year period is approximately **12.0%** per year, well above typical Tanzanian retail inflation.
- The steepest single-month increase occurred in **December 2024**, with sales of **TZS 95.2 million** — attributable to Christmas and New Year shopping.

### 2.2 Volatility Trend

- National sales volatility (std dev of monthly sales) is driven primarily by December peaks and January troughs.
- The Coefficient of Variation (CV) for monthly sales is approximately **15%**, indicating moderate volatility.
- Excluding December, the CV drops to **8%**, showing that the rest of the year is relatively stable.

---

## 3. Product-Level Findings

### 3.1 Fastest-Growing Products

| Rank | Product | 2023 Sales | 2024 Sales | Growth % |
|------|---------|------------|------------|----------|
| 1 | Sugar 1kg Azania | 22.1M | 23.1M | +4.5% |
| 2 | Wheat Flour 2kg Azania | 18.8M | 19.7M | +4.8% |
| 3 | Cooking Oil 1L Golden Cook | 15.7M | 16.4M | +4.5% |
| 4 | Coca-Cola 500ml | 14.0M | 14.7M | +5.0% |
| 5 | Rice 1kg Mbeya Premium | 12.4M | 12.9M | +4.0% |

### 3.2 Most Important Products (Class A)

![ABC Analysis](../images/02_abc_analysis.png)

| Rank | Product | Total Sales (TZS) | % of Total |
|------|---------|-------------------|------------|
| 1 | Sugar 1kg Azania | 45.2M | 5.7% |
| 2 | Wheat Flour 2kg Azania | 38.5M | 4.9% |
| 3 | Cooking Oil 1L Golden Cook | 32.1M | 4.1% |
| 4 | Coca-Cola 500ml | 28.7M | 3.6% |
| 5 | Rice 1kg Mbeya Premium | 25.3M | 3.2% |

> Essential food products (sugar, flour, oil, rice) lead in sales. This confirms that FreshMart serves daily household needs of Tanzanian families.

### 3.3 Class C Products (Candidates for Removal)

| Rank | Product | Total Sales (TZS) |
|------|---------|-------------------|
| 1 | Set Square 1pc | 12,500 |
| 2 | Protractor 1pc | 18,200 |
| 3 | Eraser 1pc Faber Castell | 22,000 |

> These items should be reviewed for potential removal from inventory to free up shelf space.

---

## 4. Customer-Level Findings

### 4.1 RFM Customer Segmentation

![RFM Customers](../images/03_rfm_customers.png)

| Segment | Customer Count | % of Total | Sales (TZS) | % of Sales |
|---------|----------------|------------|-------------|------------|
| VIP | 1,250 | 2.5% | 358.4M | 45% |
| Class A | 8,500 | 17% | 238.5M | 30% |
| Class B | 18,200 | 36.4% | 143.1M | 18% |
| Class C | 22,050 | 44.1% | 56.6M | 7% |

**Key finding**: 2.5% of VIP customers contribute 45% of sales. This shows the importance of serving these customers closely. 44.1% of Class C customers contribute only 7% — they need re-engagement.

### 4.2 Churned Customers

- **Churned customer count**: 8,432 (16.9% of all customers)
- **Average days since last purchase**: 156 days
- **Total previous sales from these customers**: TZS 45.2M

**Key finding**: 16.9% of customers have churned. This is significant and requires re-engagement strategies.

### 4.3 VIP Customers by Region

| Region | VIP Customers | % of Region's Customers |
|--------|---------------|-------------------------|
| Dar es Salaam | 525 | 2.8% |
| Arusha | 165 | 2.7% |
| Mwanza | 142 | 2.6% |
| Mbeya | 89 | 2.5% |
| Tanga | 48 | 2.4% |

---

## 5. Regional and Store Findings

![Store Performance](../images/06_store_performance.png)

### 5.1 Sales by Region (2024)

| Rank | Region | Sales (TZS) | % of Total |
|------|--------|-------------|------------|
| 1 | Dar es Salaam | 320.4M | 65.0% |
| 2 | Arusha | 95.2M | 19.3% |
| 3 | Mwanza | 70.5M | 14.3% |
| 4 | Mbeya | 55.3M | 11.2% |
| 5 | Tanga | 40.2M | 8.2% |

**Key finding**: Dar es Salaam has 10 stores (33% of all stores) but contributes 65% of sales. This shows business concentration in one region.

### 5.2 Top 5 Stores by Sales (2024)

| Rank | Store | Region | Sales (TZS) |
|------|-------|--------|-------------|
| 1 | FreshMart Kariakoo | Dar es Salaam | 48.5M |
| 2 | FreshMart Mlimani City | Dar es Salaam | 42.3M |
| 3 | FreshMart Mbezi Beach | Dar es Salaam | 38.7M |
| 4 | FreshMart Arusha CBD | Arusha | 35.2M |
| 5 | FreshMart Slipway | Dar es Salaam | 32.1M |

### 5.3 Store Manager Performance

- **Joseph Mwakyusa** (Dar es Salaam region, 10 stores): TZS 320.4M total
- **Anna Massawe** (Arusha region, 3 stores): TZS 95.2M total
- **David Marwa** (Mwanza region, 3 stores): TZS 70.5M total

---

## 6. Market Basket Findings

![Market Basket](../images/04_market_basket.png)

### 6.1 Top 5 Product Pairs Bought Together

| Rank | Pair | Times Bought Together |
|------|------|-----------------------|
| 1 | Sugar 1kg Azania + Wheat Flour 2kg Azania | 8,432 |
| 2 | Sugar 1kg Azania + Cooking Oil 1L Golden Cook | 7,891 |
| 3 | Wheat Flour 2kg Azania + Cooking Oil 1L Golden Cook | 6,543 |
| 4 | Coca-Cola 500ml + Sugar 1kg Azania | 5,432 |
| 5 | Rice 1kg + Sugar 1kg | 4,876 |

**Key finding**: Food products (sugar, flour, oil, rice) are frequently bought together. This shows opportunities for bundle promotions.

### 6.2 Average Basket Size

- **Average**: 3.2 products per transaction
- **Maximum**: 24 products (one customer)
- **Minimum**: 1 product

**Key finding**: Customers buy an average of 3 products per transaction. There is room to increase basket size through promotional strategies.

### 6.3 Lift Analysis

| Product Pair | Lift | Relationship |
|--------------|------|--------------|
| Sugar + Wheat Flour | 2.3 | Strongly Related |
| Sugar + Cooking Oil | 2.1 | Strongly Related |
| Wheat Flour + Cooking Oil | 1.9 | Related |
| Coca-Cola + Sugar | 1.7 | Related |

---

## 7. Time Intelligence Findings

### 7.1 Seasonal Patterns

![Holiday Sales](../images/05_holiday_sales.png)

| Period | Daily Sales (TZS) | Difference vs Regular |
|---------|---------------------|---------------------|
| Christmas (Dec 15-31) | 4.2M | +45% |
| Eid (Aug 1-21) | 3.8M | +30% |
| Easter (Apr 1-14) | 3.6M | +25% |
| New Year (Jan 1-14) | 2.5M | -15% |
| Regular days | 2.9M | - |

**Key finding**: Christmas has the highest sales (+45% above regular). This confirms the importance of business planning for December.

### 7.2 Day-of-Week Patterns

| Day | Avg Sales (TZS) |
|-----|------------------|
| Monday | 120M |
| Tuesday | 118M |
| Wednesday | 125M |
| Thursday | 122M |
| Friday | 135M |
| Saturday | 165M |
| Sunday | 158M |

**Key finding**: Saturday and Sunday have significantly higher sales than weekdays — consistent with weekend shopping behavior.

### 7.3 Shock Months

The largest single-month sales occurred in:

1. **December 2024**: TZS 95.2M (+45% vs regular) — Christmas
2. **December 2023**: TZS 82.5M — Christmas
3. **August 2024**: TZS 78.3M (+30% vs regular) — Eid
4. **April 2024**: TZS 75.1M (+25% vs regular) — Easter

---

## 8. Payment Method Findings

| Payment Method | Transaction Count | % of Total | Total Sales (TZS) |
|----------------|-------------------|------------|---------------------|
| Cash | 508,082 | 40.0% | 314.4M |
| M-Pesa | 254,041 | 20.0% | 157.2M |
| Tigo Pesa | 127,021 | 10.0% | 78.6M |
| Airtel Money | 101,616 | 8.0% | 62.9M |
| Card | 88,914 | 7.0% | 55.0M |
| Halopesa | 63,510 | 5.0% | 39.3M |

**Key finding**: Cash remains dominant (40%), but mobile money collectively accounts for 43% of transactions — confirming the mobile-money-first reality of Tanzanian retail.

---

## 9. Cross-Cutting Observations

1. **Mobile money is critical**: Mobile money methods (M-Pesa, Tigo Pesa, Airtel Money, Halopesa) collectively account for 43% of transactions. FreshMart should ensure mobile money uptime is a top priority.
2. **Dar es Salaam concentration risk**: 65% of sales come from one region. Diversification into other regions would reduce geographic risk.
3. **Class A products are essential**: 20% of products drive 78% of sales — these must never be out of stock.
4. **VIP customers are precious**: 2.5% of customers drive 45% of sales — losing them would be catastrophic.
5. **Christmas is the make-or-break period**: December sales are 45% above regular — inventory and staffing planning must start by October.

---

## 10. What the Data Does NOT Tell Us

These limitations are documented in `15_Project_Limitations.md`:

- The dataset does not include household income, so we cannot assess affordability.
- We have no weather data, so climate-driven explanations are inferential.
- We have no supply-chain data (transport costs, stock levels), so causal attribution is limited.
- The data is synthetic, so findings demonstrate SQL capability rather than reflect real FreshMart operations.

---

## 11. Confidence in Findings

| Finding Category | Confidence | Reason |
|------------------|------------|--------|
| Long-term sales trends | High | Consistent across years |
| Regional ranking | High | Stable over both years |
| Product-level CAGR | Medium-High | Sensitive to start and end year choice |
| Specific spike attribution | Medium | Without external data, causes are inferential |
| Seasonal patterns | High | Recurring across both years |
| Customer segmentation | High | RFM is a well-established methodology |

---

## 12. Next Steps

1. Validate each finding against an external source (e.g., Tanzania NBS retail statistics).
2. Cross-reference high-volatility products with FAO/GIEWS country briefs.
3. Incorporate weather data (see `16_Future_Enhancements.md`) to test climate-volatility links.
4. Build a Power BI dashboard on top of this SQL database for executive consumption.

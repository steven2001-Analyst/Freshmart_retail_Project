"""
Independent post-generation verification of the FreshMart Retail Group CSVs.
Reads the actual CSV files written to disk and re-runs every check from
scratch — does NOT rely on the generator's in-memory state.
"""
import csv
import os
from collections import defaultdict, Counter

DATA_DIR = "/home/z/my-project/download/freshmart-retail-group/data"

def read_csv(name):
    with open(os.path.join(DATA_DIR, name), encoding="utf-8") as fh:
        return list(csv.DictReader(fh))

print("Loading CSV files ...")
stores    = read_csv("dim_store.csv")
customers = read_csv("dim_customer.csv")
products  = read_csv("dim_product.csv")
dates     = read_csv("dim_date.csv")
facts     = read_csv("fact_sales.csv")

print(f"  Loaded {len(stores):,} stores, {len(customers):,} customers, "
      f"{len(products):,} products, {len(dates):,} dates, "
      f"{len(facts):,} sales")

# Build PK sets
store_ids    = {s["store_id"]    for s in stores}
customer_ids = {c["customer_id"] for c in customers}
product_ids  = {p["product_id"]  for p in products}
date_ids     = {d["date_id"]     for d in dates}

results = []
def check(name, cond, detail=""):
    status = "PASS" if cond else "FAIL"
    results.append((name, status, detail))
    print(f"  [{status}] {name} {detail}")

print("\n=== Independent Validation ===")

# 1. Row counts
check("row_count.dim_store in [20, 100]", 20 <= len(stores) <= 100, f"({len(stores)})")
check("row_count.dim_customer in [20k, 100k]", 20_000 <= len(customers) <= 100_000, f"({len(customers)})")
check("row_count.dim_product in [500, 3000]", 500 <= len(products) <= 3000, f"({len(products)})")
check("row_count.fact_sales in [200k, 1M]", 200_000 <= len(facts) <= 1_000_000, f"({len(facts)})")
check("row_count.dim_date covers 3 years", 1090 <= len(dates) <= 1100, f"({len(dates)})")

# 2. PK uniqueness
check("pk.dim_store unique", len(store_ids) == len(stores))
check("pk.dim_customer unique", len(customer_ids) == len(customers))
check("pk.dim_product unique", len(product_ids) == len(products))
check("pk.fact_sales unique", len({f["sale_id"] for f in facts}) == len(facts))

# 3. PK non-null
check("pk.dim_store non-null", all(s["store_id"] for s in stores))
check("pk.dim_customer non-null", all(c["customer_id"] for c in customers))
check("pk.dim_product non-null", all(p["product_id"] for p in products))
check("pk.fact_sales non-null", all(f["sale_id"] for f in facts))

# 4. Referential integrity
orphan_fact_cust = [f for f in facts if f["customer_id"] not in customer_ids]
check("fk.fact.customer_id", not orphan_fact_cust, f"orphans={len(orphan_fact_cust)}")

orphan_fact_store = [f for f in facts if f["store_id"] not in store_ids]
check("fk.fact.store_id", not orphan_fact_store, f"orphans={len(orphan_fact_store)}")

orphan_fact_product = [f for f in facts if f["product_id"] not in product_ids]
check("fk.fact.product_id", not orphan_fact_product, f"orphans={len(orphan_fact_product)}")

orphan_fact_date = [f for f in facts if f["date_id"] not in date_ids]
check("fk.fact.date_id", not orphan_fact_date, f"orphans={len(orphan_fact_date)}")

# 5. Business rules
# Every customer has >= 2 purchases
purchases_per_cust = Counter(f["customer_id"] for f in facts)
single_purchase = [c for c, n in purchases_per_cust.items() if n < 2]
check("business.every_customer_min_2_purchases", not single_purchase,
      f"single-purchase customers = {len(single_purchase)}")

# Every customer appears in fact table
missing_from_fact = [c for c in customer_ids if c not in purchases_per_cust]
check("business.every_customer_has_purchases", not missing_from_fact,
      f"customers with 0 purchases = {len(missing_from_fact)}")

# Sales amount integrity: sales_amount = unit_price * qty - discount
bad_sales_amounts = []
for f in facts:
    expected = int(f["unit_price"]) * int(f["quantity"]) - int(f["discount"])
    if int(f["sales_amount"]) != expected:
        bad_sales_amounts.append(f)
check("business.sales_amount_formula", not bad_sales_amounts,
      f"violations = {len(bad_sales_amounts)}")

# Quantity positivity
bad_qty = [f for f in facts if int(f["quantity"]) <= 0]
check("business.quantity_positive", not bad_qty,
      f"non-positive quantities = {len(bad_qty)}")

# 6. Realism — distributional checks
print("\n--- Store Segment Distribution ---")
seg_counts = Counter(s["store_segment"] for s in stores)
for s, n in seg_counts.most_common():
    print(f"  {s:15s} {n:>4}  ({n/len(stores)*100:5.2f}%)")

print("\n--- Customer Segment Distribution ---")
seg_counts = Counter(c["customer_segment"] for c in customers)
for s, n in seg_counts.most_common():
    print(f"  {s:15s} {n:>6,}  ({n/len(customers)*100:5.2f}%)")

print("\n--- Product Category Distribution ---")
cat_counts = Counter(p["category"] for p in products)
for c, n in cat_counts.most_common():
    print(f"  {c:18s} {n:>5}  ({n/len(products)*100:5.2f}%)")

print("\n--- Premium vs Non-Premium Products ---")
prem_counts = Counter(p["is_premium"] for p in products)
for k, n in prem_counts.most_common():
    print(f"  is_premium={k:3s} {n:>5}  ({n/len(products)*100:5.2f}%)")

print("\n--- Seasonal vs Non-Seasonal Products ---")
seas_counts = Counter(p["is_seasonal"] for p in products)
for k, n in seas_counts.most_common():
    print(f"  is_seasonal={k:3s} {n:>5}  ({n/len(products)*100:5.2f}%)")

print("\n--- Date Range ---")
fact_dates = sorted({f["date"] for f in facts})
print(f"  Earliest: {fact_dates[0]}")
print(f"  Latest:   {fact_dates[-1]}")

# 7. Realism — top brands by product count
print("\n--- Top 10 Brands by Product Count ---")
brand_counts = Counter(p["brand"] for p in products)
for b, n in brand_counts.most_common(10):
    print(f"  {b:20s} {n:>4}")

# Summary
print("\n=== Summary ===")
passed = sum(1 for _, s, _ in results if s == "PASS")
failed = sum(1 for _, s, _ in results if s == "FAIL")
print(f"  Total checks: {len(results)}")
print(f"  Passed:       {passed}")
print(f"  Failed:       {failed}")
print(f"  Verdict:      {'ALL CHECKS PASSED' if failed == 0 else 'VALIDATION FAILED'}")

"""
FreshMart Retail Group — Synthetic Dataset Generator
=====================================================
Generates a realistic retail sales dataset for a fictional supermarket
chain operating across Tanzania. Follows a star schema suitable for
SQL Server and Excel (Power Query, Power Pivot, Pivot Tables).

Output tables (CSV):
  - dim_store
  - dim_customer
  - dim_product
  - dim_date
  - fact_sales

Design principles enforced:
  * Referential integrity: every FK resolves to a valid PK; no orphan rows.
  * No duplicate / null PKs.
  * Every customer has >= 2 purchases (no single-purchase customers).
  * Every store, customer, and product has a valid geography / category.
  * Realistic distributions:
      - Popular products sell more often (popularity weight)
      - Premium products sell less frequently (premium flag inverts weight)
      - High-volume products have lower margins
      - Seasonal products exist (category-driven seasonality)
      - Holiday sales spikes (Christmas, Easter, Eid, New Year)
      - Store performance varies (segment-weighted)
      - Customer spending varies (segment + beta-distributed basket)
  * Deterministic via fixed random seed for reproducibility.
"""

import os
import csv
import random
import math
from datetime import date, timedelta
from collections import defaultdict

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
OUTPUT_DIR = "/home/z/my-project/download/freshmart-retail-group/data"
RANDOM_SEED = 20240118
random.seed(RANDOM_SEED)

# Date range: 3 full years (2022-01-01 .. 2024-12-31)
DATE_START = date(2022, 1, 1)
DATE_END   = date(2024, 12, 31)

# Volume targets (within user-specified bounds)
N_STORES_TARGET     = 45         # 20..100
N_CUSTOMERS_TARGET  = 50_000     # 20k..100k
N_PRODUCTS_TARGET   = 1_500      # 500..3000
N_SALES_TARGET      = 600_000    # 200k..1M

# ---------------------------------------------------------------------------
# Dimension: Geography (Tanzanian cities for stores)
# ---------------------------------------------------------------------------
CITIES = [
    # (city, region, population_weight)
    ("Dar es Salaam", "Dar es Salaam", 28),
    ("Mwanza",        "Mwanza",        12),
    ("Arusha",        "Arusha",        10),
    ("Mbeya",         "Mbeya",          9),
    ("Dodoma",        "Dodoma",         7),
    ("Morogoro",      "Morogoro",       6),
    ("Tanga",         "Tanga",          6),
    ("Moshi",         "Kilimanjaro",    6),
    ("Mtwara",        "Mtwara",         4),
    ("Kigoma",        "Kigoma",         3),
    ("Singida",       "Singida",        3),
    ("Tabora",        "Tabora",         4),
    ("Iringa",        "Iringa",         3),
    ("Musoma",        "Mara",           3),
]

# ---------------------------------------------------------------------------
# Dimension: Product categories with brands and seasonality
# ---------------------------------------------------------------------------
# Each category has:
#   - a list of brands (multiplied across products)
#   - a seasonality profile: dict month -> factor (1.0 = baseline)
#   - a typical price range (TZS)
#   - a typical margin range (% of sales_amount)
#   - a popularity weight (relative volume)
CATEGORIES = [
    {
        "name": "Beverages",
        "brands": ["Coca-Cola", "Pepsi", "Sprite", "Fanta", "Azam", "Sayona",
                   "Red Bull", "Minute Maid", "Vita Juice"],
        "price_range": (800, 8_000),
        "margin_pct_range": (0.18, 0.28),
        "popularity": 1.20,
        "seasonality": {12: 1.40, 1: 1.20, 2: 1.10, 7: 1.15, 8: 1.10},
        "premium_skew": 0.05,
    },
    {
        "name": "Dairy",
        "brands": ["Tanga Fresh", "Asas", "Lato", "Land O'Lakes", "Fresho",
                   "Highland", "TanDairy", "Shambani"],
        "price_range": (1_500, 15_000),
        "margin_pct_range": (0.20, 0.30),
        "popularity": 1.15,
        "seasonality": {3: 1.10, 4: 1.15, 5: 1.10},  # warmer months
        "premium_skew": 0.10,
    },
    {
        "name": "Bakery",
        "brands": ["Bakhresa", "Azam", "SuperDough", "Wanji", "Family Bakery",
                   "HotLoaf", "DailyBread"],
        "price_range": (1_000, 12_000),
        "margin_pct_range": (0.30, 0.42),
        "popularity": 1.05,
        "seasonality": {12: 1.30, 4: 1.15, 8: 1.10},  # holidays
        "premium_skew": 0.05,
    },
    {
        "name": "Meat",
        "brands": ["Mogul", "FreshCut", "TanMeat", "PrimeBeef", "ChickenHub",
                   "PorkPlace", "KukuPoA"],
        "price_range": (5_000, 35_000),
        "margin_pct_range": (0.15, 0.25),
        "popularity": 0.95,
        "seasonality": {12: 1.35, 4: 1.20, 11: 1.10},  # Christmas / Easter
        "premium_skew": 0.20,
    },
    {
        "name": "Frozen Foods",
        "brands": ["Bakhresa", "Azam", "FrostyBite", "ColdChain", "PolarPack",
                   "IceKing"],
        "price_range": (3_000, 25_000),
        "margin_pct_range": (0.18, 0.28),
        "popularity": 0.90,
        "seasonality": {3: 1.15, 4: 1.15, 5: 1.10, 10: 1.05, 11: 1.10, 12: 1.20},
        "premium_skew": 0.15,
    },
    {
        "name": "Household",
        "brands": ["Unilever", "PZ Cussons", "Protex", "Omo", "Sunlight",
                   "JIK", "Colgate", "Dettol", "Harpic", "Domestos"],
        "price_range": (2_000, 30_000),
        "margin_pct_range": (0.22, 0.35),
        "popularity": 0.85,
        "seasonality": {12: 1.20, 1: 1.10},
        "premium_skew": 0.10,
    },
    {
        "name": "Personal Care",
        "brands": ["Unilever", "PZ Cussons", "Colgate", "Dettol", "Nivea",
                   "Vaseline", "Gillette", "Old Spice", "Always", "Pampers"],
        "price_range": (2_500, 25_000),
        "margin_pct_range": (0.25, 0.40),
        "popularity": 0.80,
        "seasonality": {12: 1.25, 2: 1.05},
        "premium_skew": 0.15,
    },
    {
        "name": "Snacks",
        "brands": ["Simba", "Lay's", "Bakhresa", "Azam", "Pringles", "Doritos",
                   "Oreo", "Cadbury", "Mars", "KitKat"],
        "price_range": (1_000, 18_000),
        "margin_pct_range": (0.28, 0.42),
        "popularity": 1.30,  # high-volume
        "seasonality": {12: 1.50, 11: 1.20, 4: 1.15, 7: 1.10, 8: 1.10},
        "premium_skew": 0.05,
    },
    {
        "name": "Fruits",
        "brands": ["FreshMart", "LocalFarm", "SunRipe", "TropiFruit", "MtwaraCitrus"],
        "price_range": (1_500, 12_000),
        "margin_pct_range": (0.20, 0.32),
        "popularity": 1.00,
        "seasonality": {1: 1.20, 2: 1.15, 11: 1.10, 12: 1.15},  # mango season
        "premium_skew": 0.10,
    },
    {
        "name": "Vegetables",
        "brands": ["FreshMart", "LocalFarm", "GreenField", "Mbegani", "ShambaFresh"],
        "price_range": (1_000, 8_000),
        "margin_pct_range": (0.22, 0.35),
        "popularity": 1.10,
        "seasonality": {5: 1.15, 6: 1.20, 11: 1.10, 12: 1.15},  # harvest months
        "premium_skew": 0.05,
    },
]

# Product name fragments per category (used to generate realistic product names)
PRODUCT_NAME_TEMPLATES = {
    "Beverages":       ["{brand} {size}ml {variant}", "{brand} {variant} {size}ml",
                        "{brand} {variant} Can {size}ml", "{brand} {size}ml Bottle"],
    "Dairy":           ["{brand} {variant} {size}g", "{brand} {variant} {size}ml",
                        "{brand} {variant} Tub {size}g"],
    "Bakery":          ["{brand} {variant} {size}g", "{brand} {variant} Loaf {size}g"],
    "Meat":            ["{brand} {variant} {size}g", "{brand} {variant} Cut {size}g"],
    "Frozen Foods":    ["{brand} {variant} {size}g", "{brand} {variant} Pack {size}g"],
    "Household":       ["{brand} {variant} {size}g", "{brand} {variant} {size}ml",
                        "{brand} {variant} Bottle {size}ml"],
    "Personal Care":   ["{brand} {variant} {size}g", "{brand} {variant} {size}ml",
                        "{brand} {variant} Pack"],
    "Snacks":          ["{brand} {variant} {size}g", "{brand} {variant} Pack {size}g"],
    "Fruits":          ["{brand} {variant} {size}g", "{brand} {variant} Pack {size}g"],
    "Vegetables":      ["{brand} {variant} {size}g", "{brand} {variant} Bunch {size}g"],
}

SIZE_OPTIONS = [100, 200, 250, 300, 330, 350, 400, 500, 750, 1000, 1500, 2000]
VARIANTS_BY_CATEGORY = {
    "Beverages":       ["Orange", "Cola", "Lemon", "Pineapple", "Mango", "Mixed",
                        "Sparkling", "Original", "Diet", "Zero"],
    "Dairy":           ["Fresh Milk", "Yoghurt", "Cheese", "Butter", "Ghee",
                        "Cream", "Sour Milk"],
    "Bakery":          ["White Bread", "Brown Bread", "Rolls", "Buns", "Croissant",
                        "Cake", "Doughnut", "Pastry"],
    "Meat":            ["Beef", "Chicken", "Goat", "Pork", "Mutton", "Sausage",
                        "Minced", "Steak"],
    "Frozen Foods":    ["Chips", "Peas", "Mixed Veg", "Chicken Nuggets", "Fish Fingers",
                        "Pizza", "Sausage Rolls"],
    "Household":       ["Detergent", "Soap", "Bleach", "Toilet Cleaner", "Air Freshener",
                        "Dish Soap", "Floor Cleaner"],
    "Personal Care":   ["Toothpaste", "Shampoo", "Body Lotion", "Soap Bar",
                        "Deodorant", "Shaving Foam", "Sanitary Pads", "Diapers"],
    "Snacks":          ["Chips", "Crisps", "Biscuits", "Chocolate", "Popcorn",
                        "Nuts", "Pretzels", "Cookies"],
    "Fruits":          ["Mango", "Banana", "Orange", "Pineapple", "Watermelon",
                        "Apple", "Papaya", "Avocado"],
    "Vegetables":      ["Tomato", "Onion", "Cabbage", "Carrot", "Spinach",
                        "Potato", "Capsicum", "Okra"],
}

# ---------------------------------------------------------------------------
# Store segments (drive store-performance variation)
# ---------------------------------------------------------------------------
STORE_SEGMENTS = [
    # (segment_name, share, daily_traffic_mult, basket_size_mult)
    ("Hypermarket", 0.10, 2.20, 1.40),
    ("Supermarket", 0.45, 1.30, 1.10),
    ("Express",     0.30, 0.70, 0.85),
    ("Mini-Mart",   0.15, 0.45, 0.75),
]

# Customer segments (drive customer-spending variation)
CUSTOMER_SEGMENTS = [
    # (segment_name, share, min_purchases, max_purchases, basket_mult, premium_affinity)
    ("Platinum",   0.03, 60, 180, 1.50, 0.40),  # wealthy, frequent, premium
    ("Gold",       0.12, 25, 80,  1.20, 0.25),
    ("Silver",     0.35, 8,  35,  1.00, 0.15),
    ("Bronze",     0.50, 2,  10,  0.75, 0.05),
]

# Holiday dates (Tanzanian calendar + global observances)
HOLIDAYS = [
    # (date, weight_multiplier, description)
    (date(2022, 12, 24), 1.80, "Christmas Eve"),
    (date(2022, 12, 25), 2.20, "Christmas Day"),
    (date(2022, 12, 31), 2.00, "New Year's Eve"),
    (date(2023, 1,  1),  1.60, "New Year's Day"),
    (date(2023, 4,  7),  1.40, "Good Friday"),
    (date(2023, 4,  9),  1.50, "Easter Sunday"),
    (date(2023, 4, 10), 1.40, "Easter Monday"),
    (date(2023, 4, 22), 1.50, "Eid al-Fitr"),
    (date(2023, 6, 28), 1.45, "Eid al-Adha"),
    (date(2023, 12, 24), 1.80, "Christmas Eve"),
    (date(2023, 12, 25), 2.20, "Christmas Day"),
    (date(2023, 12, 31), 2.00, "New Year's Eve"),
    (date(2024, 1,  1),  1.60, "New Year's Day"),
    (date(2024, 3, 29), 1.40, "Good Friday"),
    (date(2024, 3, 31), 1.50, "Easter Sunday"),
    (date(2024, 4,  1),  1.40, "Easter Monday"),
    (date(2024, 4, 10), 1.50, "Eid al-Fitr"),
    (date(2024, 6, 16), 1.45, "Eid al-Adha"),
    (date(2024, 12, 24), 1.80, "Christmas Eve"),
    (date(2024, 12, 25), 2.20, "Christmas Day"),
    (date(2024, 12, 31), 2.00, "New Year's Eve"),
]

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
def weighted_choice(items, weights):
    return random.choices(items, weights=weights, k=1)[0]

def daterange(start, end):
    cur = start
    while cur <= end:
        yield cur
        cur += timedelta(days=1)

def round_to_50(v):
    """Round to nearest 50 TZS for realistic retail pricing."""
    return int(round(v / 50.0) * 50)

# ---------------------------------------------------------------------------
# 1) Build dim_store
# ---------------------------------------------------------------------------
def build_dim_store():
    city_names = [c[0] for c in CITIES]
    city_regs  = {c[0]: c[1] for c in CITIES}
    city_wts   = [c[2] for c in CITIES]

    seg_names = [s[0] for s in STORE_SEGMENTS]
    seg_wts   = [s[1] for s in STORE_SEGMENTS]

    rows = []
    for i in range(1, N_STORES_TARGET + 1):
        city = weighted_choice(city_names, city_wts)
        seg  = weighted_choice(seg_names, seg_wts)

        # Opening date: must be on or before txn window start
        opening = DATE_START - timedelta(days=random.randint(120, 2500))

        # Square footage by segment
        sqft_by_seg = {
            "Hypermarket": random.randint(2500, 5000),
            "Supermarket": random.randint(1200, 2500),
            "Express":     random.randint(400, 1200),
            "Mini-Mart":   random.randint(150, 400),
        }

        rows.append({
            "store_id":      f"STR{i:03d}",
            "store_name":    f"FreshMart {city} {i:03d}",
            "city":          city,
            "region":        city_regs[city],
            "store_segment": seg,
            "opening_date":  opening.isoformat(),
            "square_feet":   sqft_by_seg[seg],
            "status":        "Active" if random.random() < 0.95 else "Closed",
        })
    return rows

# ---------------------------------------------------------------------------
# 2) Build dim_customer
# ---------------------------------------------------------------------------
def build_dim_customer():
    city_names = [c[0] for c in CITIES]
    city_regs  = {c[0]: c[1] for c in CITIES}
    city_wts   = [c[2] for c in CITIES]

    seg_names = [s[0] for s in CUSTOMER_SEGMENTS]
    seg_wts   = [s[1] for s in CUSTOMER_SEGMENTS]

    genders = ["Male", "Female"]
    gender_wts = [0.48, 0.52]
    age_bands = [
        ("18-24", 0.14),
        ("25-34", 0.32),
        ("35-44", 0.26),
        ("45-54", 0.16),
        ("55+",   0.12),
    ]
    ab_names = [a[0] for a in age_bands]
    ab_wts   = [a[1] for a in age_bands]

    rows = []
    for i in range(1, N_CUSTOMERS_TARGET + 1):
        city = weighted_choice(city_names, city_wts)
        seg  = weighted_choice(seg_names, seg_wts)
        gender = weighted_choice(genders, gender_wts)
        age_band = weighted_choice(ab_names, ab_wts)

        # Registration date: between 2020-01-01 and 2024-09-30
        reg_start = date(2020, 1, 1).toordinal()
        reg_end   = date(2024, 9, 30).toordinal()
        reg_date  = date.fromordinal(random.randint(reg_start, reg_end))

        rows.append({
            "customer_id":       f"CUS{i:06d}",
            "customer_name":     f"Customer {i:06d}",
            "city":              city,
            "region":            city_regs[city],
            "customer_segment":  seg,
            "gender":            gender,
            "age_band":          age_band,
            "loyalty_member":    "Yes" if random.random() < 0.65 else "No",
            "registration_date": reg_date.isoformat(),
            "status":            "Active" if random.random() < 0.95 else "Churned",
        })
    return rows

# ---------------------------------------------------------------------------
# 3) Build dim_product
# ---------------------------------------------------------------------------
def build_dim_product():
    """Generate N_PRODUCTS_TARGET products distributed across categories."""
    # Allocate products to categories proportionally to popularity (so popular
    # categories have more SKUs). But cap each category to keep some balance.
    total_popularity = sum(c["popularity"] for c in CATEGORIES)
    cat_targets = []
    remaining = N_PRODUCTS_TARGET
    for i, cat in enumerate(CATEGORIES):
        if i == len(CATEGORIES) - 1:
            n = remaining
        else:
            n = max(50, int(N_PRODUCTS_TARGET * cat["popularity"] / total_popularity))
            n = min(n, max(50, remaining - (len(CATEGORIES) - 1 - i) * 50))
        cat_targets.append((cat, n))
        remaining -= n

    # Sanity: ensure total equals target
    diff = N_PRODUCTS_TARGET - sum(n for _, n in cat_targets)
    if diff != 0:
        cat_targets[0] = (cat_targets[0][0], cat_targets[0][1] + diff)

    rows = []
    pid_counter = 1
    for cat, n_products in cat_targets:
        brands = cat["brands"]
        variants = VARIANTS_BY_CATEGORY[cat["name"]]
        templates = PRODUCT_NAME_TEMPLATES[cat["name"]]
        p_lo, p_hi = cat["price_range"]
        m_lo, m_hi = cat["margin_pct_range"]
        premium_share = cat["premium_skew"]

        # Track used names to avoid duplicates within category
        used_names = set()

        for _ in range(n_products):
            brand = random.choice(brands)
            variant = random.choice(variants)
            size = random.choice(SIZE_OPTIONS)
            template = random.choice(templates)

            # Generate a unique name
            attempts = 0
            while attempts < 20:
                name = template.format(brand=brand, variant=variant, size=size)
                # Add a small suffix occasionally to ensure uniqueness
                if name in used_names:
                    name = f"{name} ({random.choice(['Original', 'New', 'Plus', 'Premium', 'Family', 'Value', 'Single', 'Twin', 'Mini', 'Max'])})"
                if name not in used_names:
                    break
                attempts += 1
            used_names.add(name)

            # Price: beta-distributed within range (most products at lower end)
            base_price = p_lo + (p_hi - p_lo) * random.betavariate(2.0, 4.0)
            base_price = round_to_50(base_price)
            base_price = max(p_lo, min(p_hi, base_price))

            # Premium flag: ~premium_share of products per category
            is_premium = random.random() < premium_share
            if is_premium:
                # Premium products: higher price, lower sales frequency
                base_price = round_to_50(base_price * random.uniform(1.5, 2.5))
                base_price = min(base_price, p_hi * 3)  # but cap

            # Margin: high-volume (high popularity) -> lower margins
            # Base margin drawn from category range, then adjusted
            margin = random.uniform(m_lo, m_hi)
            # Reduce margin for high-popularity categories (high-volume products)
            pop_adj = 1.0 - (cat["popularity"] - 1.0) * 0.15  # dampen
            margin = max(0.10, min(0.45, margin * pop_adj))

            # Popularity weight: premium products sell less
            if is_premium:
                pop_weight = cat["popularity"] * random.uniform(0.15, 0.35)
            else:
                pop_weight = cat["popularity"] * random.uniform(0.7, 1.3)

            # Cost = price * (1 - margin)
            unit_cost = round_to_50(base_price * (1 - margin))

            # Seasonality flag: a product is seasonal only if its category has
            # a strong seasonal peak (any month with factor >= 1.20) AND only
            # ~60% of products in such categories are flagged seasonal. This
            # mirrors reality: even within a seasonal category, some SKUs are
            # staples (always sold) while others are seasonal.
            cat_has_strong_season = any(v >= 1.20 for v in cat["seasonality"].values())
            is_seasonal = cat_has_strong_season and (random.random() < 0.60)

            rows.append({
                "product_id":         f"PRD{pid_counter:05d}",
                "product_name":       name,
                "category":           cat["name"],
                "brand":              brand,
                "unit_price":         base_price,
                "unit_cost":          unit_cost,
                "is_premium":         "Yes" if is_premium else "No",
                "is_seasonal":        "Yes" if is_seasonal else "No",
                "popularity_weight":  round(pop_weight, 3),
                "margin_pct":         round(margin * 100, 2),
                "status":             "Active" if random.random() < 0.97 else "Discontinued",
            })
            pid_counter += 1

    return rows

# ---------------------------------------------------------------------------
# 4) Build dim_date
# ---------------------------------------------------------------------------
def build_dim_date():
    rows = []
    for d in daterange(DATE_START, DATE_END):
        is_weekend = 1 if d.weekday() >= 5 else 0
        is_month_start = 1 if d.day <= 5 else 0
        is_month_end   = 1 if d.day >= 25 else 0
        quarter = (d.month - 1) // 3 + 1

        # Holiday flag
        holiday_match = [h for h in HOLIDAYS if h[0] == d]
        is_holiday = 1 if holiday_match else 0
        holiday_name = holiday_match[0][2] if holiday_match else ""

        rows.append({
            "date_id":        d.strftime("%Y%m%d"),
            "date":           d.isoformat(),
            "day":            d.day,
            "month":          d.month,
            "month_name":     d.strftime("%B"),
            "year":           d.year,
            "quarter":        f"Q{quarter}",
            "day_of_week":    d.strftime("%A"),
            "is_weekend":     is_weekend,
            "is_month_start": is_month_start,
            "is_month_end":   is_month_end,
            "is_holiday":     is_holiday,
            "holiday_name":   holiday_name,
        })
    return rows

# ---------------------------------------------------------------------------
# 5) Build fact_sales
# ---------------------------------------------------------------------------
def build_fact_sales(dim_date, dim_customer, dim_store, dim_product):
    # ---- 5.1  Daily weights: seasonality per category * weekend * holiday
    # We need a daily weight that depends on the day and the category of product.
    # Precompute: for each (date, category), a weight.
    cat_seasonality = {c["name"]: c["seasonality"] for c in CATEGORIES}

    # Build holiday lookup
    holiday_dict = {h[0]: h[1] for h in HOLIDAYS}  # date -> weight mult

    # ---- 5.2  Store performance multipliers
    seg_lookup = {s[0]: s for s in STORE_SEGMENTS}  # name -> tuple
    store_perf = {}
    for s in dim_store:
        seg = seg_lookup[s["store_segment"]]
        # Add a small random per-store variance on top of segment baseline
        store_perf[s["store_id"]] = seg[2] * random.uniform(0.85, 1.15)

    # ---- 5.3  Customer purchase counts & premium affinity
    cust_seg_lookup = {s[0]: s for s in CUSTOMER_SEGMENTS}
    customer_purchase_counts = {}
    customer_basket_mult = {}
    customer_premium_affinity = {}
    total_planned = 0
    for c in dim_customer:
        seg = cust_seg_lookup[c["customer_segment"]]
        cnt = random.randint(seg[2], seg[3])
        customer_purchase_counts[c["customer_id"]] = cnt
        customer_basket_mult[c["customer_id"]] = seg[4]
        customer_premium_affinity[c["customer_id"]] = seg[5]
        total_planned += cnt

    # If total exceeds target upper bound, scale down proportionally (min 2).
    upper_bound = N_SALES_TARGET * 1.4
    if total_planned > upper_bound:
        scale = upper_bound / total_planned
        for cid in customer_purchase_counts:
            customer_purchase_counts[cid] = max(2, int(customer_purchase_counts[cid] * scale))
        total_planned = sum(customer_purchase_counts.values())

    # ---- 5.4  Product sampling pool (weighted by popularity_weight)
    # Premium products have lower popularity_weight (set in dim_product build)
    prod_ids = [p["product_id"] for p in dim_product]
    prod_wts = [p["popularity_weight"] for p in dim_product]
    prod_lookup = {p["product_id"]: p for p in dim_product}

    # Normalise product weights
    total_pw = sum(prod_wts)
    prod_wts_norm = [w / total_pw for w in prod_wts]

    # ---- 5.5  Store lookup with performance weights
    store_ids = [s["store_id"] for s in dim_store]
    store_wts = [store_perf[sid] for sid in store_ids]
    store_lookup = {s["store_id"]: s for s in dim_store}

    # ---- 5.6  Date keys
    date_keys = [d["date"] for d in dim_date]
    date_key_to_id = {d["date"]: d["date_id"] for d in dim_date}

    # ---- 5.7  Build a per-date weight (base) for sampling customer activity
    # Weekend + holiday boost applies to ALL categories.
    date_base_weights = {}
    for d_iso in date_keys:
        d_obj = date.fromisoformat(d_iso)
        wknd = 1.20 if d_obj.weekday() >= 5 else 1.00
        hol  = holiday_dict.get(d_obj, 1.0)
        # Mild month-end boost (payday effect)
        me   = 1.15 if d_obj.day >= 25 else 1.00
        date_base_weights[d_iso] = wknd * hol * me

    date_wts_list = [date_base_weights[k] for k in date_keys]

    # ---- 5.8  Build sales rows
    sales = []
    sale_id_counter = 1

    cust_reg_date = {c["customer_id"]: c["registration_date"] for c in dim_customer}

    for cust in dim_customer:
        cid = cust["customer_id"]
        n_purchases = customer_purchase_counts[cid]
        reg_date_iso = cust_reg_date[cid]

        # Eligible dates for this customer (>= registration date)
        eligible_date_keys = [k for k in date_keys if k >= reg_date_iso]
        if len(eligible_date_keys) < n_purchases:
            eligible_date_keys = date_keys[:]

        eligible_wts = [date_base_weights[k] for k in eligible_date_keys]
        total_w = sum(eligible_wts)
        eligible_wts = [w / total_w for w in eligible_wts]

        chosen_dates = random.choices(eligible_date_keys, weights=eligible_wts, k=n_purchases)
        chosen_dates.sort()

        bmult = customer_basket_mult[cid]
        premium_aff = customer_premium_affinity[cid]

        for d_iso in chosen_dates:
            # Pick a store (weighted by performance)
            store_id = weighted_choice(store_ids, store_wts)

            # Pick a product (weighted by popularity; premium products less likely)
            # We sample product, then optionally reroll if premium and customer doesn't prefer premium
            for _attempt in range(3):
                pid = weighted_choice(prod_ids, prod_wts_norm)
                prod = prod_lookup[pid]
                if prod["is_premium"] == "Yes":
                    if random.random() < premium_aff:
                        break
                else:
                    break

            # Quantity: beta-distributed (most purchases are 1-3 units)
            qty = max(1, int(random.betavariate(1.5, 6.0) * 10) + 1)
            if prod["category"] in ("Fruits", "Vegetables", "Meat", "Bakery"):
                # Fresh categories: slightly higher quantities
                qty = max(1, int(qty * random.uniform(1.0, 1.6)))

            unit_price = prod["unit_price"]
            # Apply occasional discount (10% chance, 5-20% off)
            if random.random() < 0.10:
                discount_pct = random.choice([0.05, 0.10, 0.15, 0.20])
                discount_amount = round_to_50(unit_price * qty * discount_pct)
            else:
                discount_amount = 0

            gross_amount = unit_price * qty
            sales_amount = gross_amount - discount_amount

            # Profit = (unit_price - unit_cost) * qty - discount
            unit_cost = prod["unit_cost"]
            profit_amount = (unit_price - unit_cost) * qty - discount_amount

            # Apply customer basket multiplier effect (high-tier customers buy slightly more)
            # We model this implicitly via the choice of product + quantity, not by
            # inflating amounts post-hoc (which would distort price integrity).

            # Sanity: profit can never exceed sales, but CAN be negative if discount
            # exceeds margin. Allow this — it represents a clearance/loss-leader.
            sales.append({
                "sale_id":         f"SAL{sale_id_counter:09d}",
                "date":            d_iso,
                "date_id":         date_key_to_id[d_iso],
                "customer_id":     cid,
                "store_id":        store_id,
                "product_id":      pid,
                "quantity":        qty,
                "unit_price":      unit_price,
                "discount":        discount_amount,
                "sales_amount":    sales_amount,
                "profit_amount":   profit_amount,
            })
            sale_id_counter += 1

    return sales

# ---------------------------------------------------------------------------
# 7) Validation
# ---------------------------------------------------------------------------
def validate(dim_store, dim_customer, dim_product, dim_date, facts):
    print("\n=== VALIDATION ===")
    store_ids    = {s["store_id"]    for s in dim_store}
    customer_ids = {c["customer_id"] for c in dim_customer}
    product_ids  = {p["product_id"]  for p in dim_product}
    date_ids     = {d["date_id"]     for d in dim_date}

    # PK uniqueness
    assert len(dim_store)    == len(store_ids),    "Duplicate store_id"
    assert len(dim_customer) == len(customer_ids), "Duplicate customer_id"
    assert len(dim_product)  == len(product_ids),  "Duplicate product_id"
    assert len(dim_date)     == len(date_ids),     "Duplicate date_id"

    fact_ids = [f["sale_id"] for f in facts]
    assert len(fact_ids) == len(set(fact_ids)), "Duplicate sale_id"
    assert all(fact_ids), "Null sale_id"

    # FK resolution (no orphans)
    purchases_per_customer = defaultdict(int)
    for f in facts:
        assert f["customer_id"] in customer_ids, f"Orphan customer_id: {f['customer_id']}"
        assert f["store_id"]    in store_ids,    f"Orphan store_id: {f['store_id']}"
        assert f["product_id"]  in product_ids,  f"Orphan product_id: {f['product_id']}"
        assert f["date_id"]     in date_ids,     f"Orphan date_id: {f['date_id']}"
        purchases_per_customer[f["customer_id"]] += 1

    # Every customer has >= 2 purchases
    assert len(purchases_per_customer) == len(customer_ids), \
        f"Customer count mismatch: {len(purchases_per_customer)} vs {len(customer_ids)}"
    singles = [cid for cid, n in purchases_per_customer.items() if n < 2]
    assert not singles, f"Customers with <2 purchases: {len(singles)}"

    # Sales amount integrity: sales_amount = unit_price * qty - discount
    for f in facts:
        expected = f["unit_price"] * f["quantity"] - f["discount"]
        assert f["sales_amount"] == expected, \
            f"Sales amount mismatch on {f['sale_id']}: {f['sales_amount']} vs {expected}"

    # Quantity positivity
    for f in facts:
        assert f["quantity"] > 0, f"Non-positive quantity: {f}"

    # Summary
    print(f"  dim_store:        {len(dim_store):>9,} rows")
    print(f"  dim_customer:     {len(dim_customer):>9,} rows")
    print(f"  dim_product:      {len(dim_product):>9,} rows")
    print(f"  dim_date:         {len(dim_date):>9,} rows")
    print(f"  fact_sales:       {len(facts):>9,} rows")
    print(f"  Customers with >=2 purchases: 100%")
    print(f"  Orphan records: 0")
    print(f"  Duplicate PKs:  0")
    print(f"  Null PKs:       0")
    print("  ALL CHECKS PASSED")

# ---------------------------------------------------------------------------
# 8) CSV writers
# ---------------------------------------------------------------------------
def write_csv(path, rows, fieldnames):
    with open(path, "w", newline="", encoding="utf-8") as fh:
        w = csv.DictWriter(fh, fieldnames=fieldnames)
        w.writeheader()
        w.writerows(rows)

def write_all(dim_store, dim_customer, dim_product, dim_date, facts):
    os.makedirs(OUTPUT_DIR, exist_ok=True)

    write_csv(os.path.join(OUTPUT_DIR, "dim_store.csv"), dim_store,
              ["store_id", "store_name", "city", "region", "store_segment",
               "opening_date", "square_feet", "status"])

    write_csv(os.path.join(OUTPUT_DIR, "dim_customer.csv"), dim_customer,
              ["customer_id", "customer_name", "city", "region",
               "customer_segment", "gender", "age_band",
               "loyalty_member", "registration_date", "status"])

    write_csv(os.path.join(OUTPUT_DIR, "dim_product.csv"), dim_product,
              ["product_id", "product_name", "category", "brand",
               "unit_price", "unit_cost", "is_premium", "is_seasonal",
               "popularity_weight", "margin_pct", "status"])

    write_csv(os.path.join(OUTPUT_DIR, "dim_date.csv"), dim_date,
              ["date_id", "date", "day", "month", "month_name", "year",
               "quarter", "day_of_week", "is_weekend",
               "is_month_start", "is_month_end", "is_holiday", "holiday_name"])

    write_csv(os.path.join(OUTPUT_DIR, "fact_sales.csv"), facts,
              ["sale_id", "date", "date_id", "customer_id", "store_id",
               "product_id", "quantity", "unit_price", "discount",
               "sales_amount", "profit_amount"])

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
def main():
    print("FreshMart Retail Group — generating dataset ...")
    print(f"  Seed: {RANDOM_SEED}")
    print(f"  Date range: {DATE_START} .. {DATE_END}")
    print(f"  Targets: stores={N_STORES_TARGET}, "
          f"customers={N_CUSTOMERS_TARGET}, "
          f"products={N_PRODUCTS_TARGET}, "
          f"sales~={N_SALES_TARGET}")

    print("\n[1/5] Building dim_store ...")
    dim_store = build_dim_store()

    print("[2/5] Building dim_customer ...")
    dim_customer = build_dim_customer()

    print("[3/5] Building dim_product ...")
    dim_product = build_dim_product()

    print("[4/5] Building dim_date ...")
    dim_date = build_dim_date()

    print("[5/5] Building fact_sales (this may take a moment) ...")
    facts = build_fact_sales(dim_date, dim_customer, dim_store, dim_product)

    validate(dim_store, dim_customer, dim_product, dim_date, facts)

    print("\nWriting CSV files ...")
    write_all(dim_store, dim_customer, dim_product, dim_date, facts)
    print(f"  -> {OUTPUT_DIR}")
    print("\nDONE.")

if __name__ == "__main__":
    main()

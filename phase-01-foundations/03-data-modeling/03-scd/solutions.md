# SCD — Solutions

---

## Problem 1: SCD Type Recommendations

| Scenario | Type | Reason |
|----------|------|--------|
| Typo fix in name | **Type 1** | Not meaningful history |
| Customer relocation | **Type 2** | Geographic history for reporting |
| Product price change | **Type 2** | Historical revenue at old price |
| Employee department transfer | **Type 2** | Headcount by dept over time |
| original_signup_date | **Type 0** | Never changes |
| Category reclassification | **Type 2** | Or Type 1 if only current reporting matters — discuss with stakeholders |

---

## Problem 2: SCD2 Walkthrough

**After ETL:**

| customer_key | customer_id | city | effective_date | expiry_date | is_current |
|--------------|-------------|------|----------------|-------------|------------|
| 1 | 100 | NYC | 2023-01-01 | 2024-03-14 | false |
| 2 | 100 | Chicago | 2024-03-15 | 9999-12-31 | true |

**Order 2023-06-01 with customer_key=1:** Shows **NYC** ✓

**Order 2024-04-01:** Fact should reference **customer_key=2** (Chicago version)

---

## Problem 3: dim_product SCD2 Design

```sql
dim_product (
    product_key INT PK,
    product_id INT,
    product_name TEXT,
    category TEXT,
    unit_price DECIMAL,
    effective_date DATE,
    expiry_date DATE,
    is_current BOOLEAN
)
```

| Attribute | SCD Strategy | Reason |
|-----------|--------------|--------|
| product_name | Type 2 (or Type 1 if cosmetic) | Usually Type 1 for renames |
| category | Type 2 | Category history affects reporting |
| unit_price | Type 2 | Revenue at historical price |

Track which columns trigger Type 2 in ETL config.

---

## Problem 4: Change Detection

Only `city` changed (`NYC` → `Chicago`). Segment unchanged.

```
1. expire_row(customer_key=1, expiry_date=2024-03-14)  # day before change
2. insert_row(customer_key=2, city=Chicago, effective_date=2024-03-15, is_current=true)
3. no change to segment
```

---

## Problem 5: Point-in-Time SQL

```sql
SELECT f.order_id, f.order_date, d.city
FROM fct_orders f
JOIN dim_customer d
  ON f.customer_key = d.customer_key;
```

Or with natural key + date range:

```sql
SELECT f.order_id, f.order_date, d.city
FROM fct_orders f
JOIN dim_customer d
  ON f.customer_id = d.customer_id
 AND f.order_date BETWEEN d.effective_date AND d.expiry_date;
```

**Results:** 501 → NYC, 502 → Chicago

---

## Problem 6: Type 1 vs Type 2 Dashboard Impact

**Type 1 overwrite:** All historical orders for customer 100 now show new city — past NYC orders appear as Chicago. YoY geographic reports are **wrong**.

**Type 2:** Historical orders keep old `customer_key` → old city. Reports remain accurate. Current orders use new key.

---

## Problem 7: Same-Day Multiple Changes

Keep **two new rows** with sequential effective times or ordered surrogate keys:

| customer_key | city | effective_date | expiry_date |
|--------------|------|----------------|-------------|
| 1 | NYC | 2023-01-01 | 2024-03-14 |
| 2 | LA | 2024-03-15 | 2024-03-15 |
| 3 | SF | 2024-03-15 | 9999-12-31 |

Or use timestamp granularity (`effective_timestamp`) instead of date if intraday matters.

---

## Problem 8: Join Bug

**Problem:** Joining on `customer_id` with `is_current=true` assigns **current** city to **all** historical orders.

Customer 100 now in SF — all past NYC orders incorrectly show SF.

**Fix:** Join on `customer_key` stored in fact at load time, or use date-range join for point-in-time.

---

## Why SCD2 for YoY Geographic Sales

Year-over-year comparison requires knowing where customers were **when they ordered**, not where they are today. Type 2 preserves that context via surrogate keys and effective dates.

This is a common FAANG system design interview topic: "How do you handle dimension changes?"

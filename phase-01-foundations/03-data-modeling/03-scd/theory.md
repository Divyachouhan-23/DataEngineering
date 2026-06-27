# Slowly Changing Dimensions (SCD) — Theory

Customer moves cities. Product prices change. Employees switch departments. Dimensions aren't static — **SCD strategies** define how you track history in your warehouse.

---

## 1. The Problem

```sql
-- dim_customer today
customer_key | customer_id | city
1            | 100         | NYC

-- Customer 100 moves to SF. What do you do?
```

Wrong answer: overwrite silently — historical reports now show SF for past NYC orders.

---

## 2. SCD Type 1 — Overwrite

**No history.** Update the dimension row in place.

```sql
UPDATE dim_customer SET city = 'San Francisco' WHERE customer_id = 100;
```

| Pros | Cons |
|------|------|
| Simple | Loses history |
| One row per entity | Past reports change retroactively |

**Use when:** History doesn't matter (fix typos, unimportant attributes)

---

## 3. SCD Type 2 — Add New Row (Most Common)

**Full history.** Insert new row, expire old row.

```sql
-- Before
customer_key | customer_id | city | effective_date | expiry_date  | is_current
1            | 100         | NYC  | 2020-01-01     | 9999-12-31   | true

-- After move to SF
1            | 100         | NYC  | 2020-01-01     | 2024-06-01   | false
2            | 100         | SF   | 2024-06-02     | 9999-12-31   | true
```

Facts keep their original `customer_key = 1` — joins correctly show NYC for old orders, SF for new.

**Implementation columns:**
- `effective_date` / `start_date`
- `expiry_date` / `end_date`
- `is_current` flag
- `version` or `surrogate key` (customer_key changes)

| Pros | Cons |
|------|------|
| Full history preserved | More rows, complex ETL |
| Accurate point-in-time reporting | Must manage key assignment |

**Use when:** Historical accuracy matters (most FAANG analytics)

---

## 4. SCD Type 3 — Add Column for Previous Value

Track **limited history** — usually one previous value.

```sql
customer_key | customer_id | city      | previous_city
1            | 100         | SF        | NYC
```

| Pros | Cons |
|------|------|
| Simple schema | Only one level of history |
| No new rows | Can't answer "where were they 3 changes ago?" |

**Use when:** Only need current + previous (rare in practice)

---

## 5. SCD Type 0 — Do Nothing

Dimension attribute never changes (e.g., `birth_date`, `original_signup_date`).

---

## 6. SCD Type 2 ETL Logic (Pseudocode)

```python
for incoming_record in source:
    current = lookup_current_dim(incoming_record.natural_key)
    if not current:
        insert_new_row(incoming_record, is_current=True)
    elif attributes_changed(current, incoming_record):
        expire_row(current, end_date=yesterday)
        insert_new_row(incoming_record, is_current=True, new_surrogate_key)
    # else: no change, skip
```

**Detecting changes:** Compare hash of tracked columns or column-by-column diff.

---

## 7. Fact Table Joins with SCD2

```sql
-- Point-in-time join (order date determines which dim version)
SELECT f.order_id, d.city
FROM fct_orders f
JOIN dim_customer d
  ON f.customer_id = d.customer_id
 AND f.order_date BETWEEN d.effective_date AND d.expiry_date;

-- Current state join (most common for current dashboards)
SELECT f.order_id, d.city
FROM fct_orders f
JOIN dim_customer d
  ON f.customer_key = d.customer_key
WHERE d.is_current = true;
```

**Critical:** Facts store `customer_key` (surrogate), not `customer_id` (natural key), for SCD2 correctness.

---

## 8. dbt Snapshot (Preview)

In Phase 5 you'll use dbt snapshots for SCD2:

```yaml
# snapshot dim_customer
strategy: timestamp
updated_at: modified_at
```

Automates Type 2 logic.

---

## Key Takeaways

1. Type 2 is the default for important dimension changes at FAANG.
2. Facts link to surrogate keys, not natural keys, when using SCD2.
3. Type 1 for corrections; Type 2 for history; Type 3 rarely.
4. ETL must detect changes and manage effective/expiry dates.

**Next:** [exercises.md](./exercises.md)

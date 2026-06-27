# Data Vault — Solutions

---

## Problem 1: Classification

| Item | Component |
|------|-----------|
| customer_id (business key) | **Hub** (hub_customer) |
| Customer-Order relationship | **Link** (link_customer_order) |
| email, city, segment | **Satellite** (sat_customer_details) |
| product_id | **Hub** (hub_product) |
| Order-Product line item | **Link** (link_order_product) |
| product name, category | **Satellite** (sat_product_details) |

---

## Problem 2: Raw Vault Design

**Hubs:**
```sql
hub_customer (customer_hk PK, customer_id, load_date, record_source)
hub_order (order_hk PK, order_id, load_date, record_source)
hub_product (product_hk PK, product_id, load_date, record_source)
```

**Links:**
```sql
link_customer_order (customer_order_hk PK, customer_hk, order_hk, load_date, record_source)
link_order_product (order_product_hk PK, order_hk, product_hk, load_date, record_source)
```

**Satellites:**
```sql
sat_customer_details (customer_hk, load_date, hash_diff, first_name, last_name, city, email, ...)
sat_product_details (product_hk, load_date, hash_diff, product_name, category, unit_price, ...)
sat_order_details (order_hk, load_date, hash_diff, order_date, status, ...)
```

---

## Problem 3: Hash Key Reasons

1. **Parallel loading** — compute hash before insert, no central sequence bottleneck
2. **Idempotency** — same business key → same hash → safe re-runs without duplicates
3. **Multi-source integration** — hash includes record_source to distinguish same key from different systems

---

## Problem 4: Satellite Change

**Hub:** No change — same business key, same hub row.

**Satellite:**
1. Compute `hash_diff` of `{city, email, ...}`
2. Compare to current satellite row — city changed
3. Set `end_date = now()` on current row
4. Insert new satellite row with `city: Chicago`, new `load_date`

Hub untouched; history preserved in satellite.

---

## Problem 5: Multi-Source

**Data Vault:** Separate hub entries or same hub with `record_source` differentiation. Later, **Same-As Link (SAL)** connects CRM customer_hk to Marketing customer_hk when identity resolved.

**Kimball:** Must resolve identity before loading dim — harder to add sources incrementally.

---

## Problem 6: Query Path

```
hub_customer
  → sat_customer_details (current: end_date IS NULL)
  → link_customer_order
  → hub_order
  → link_order_product
  → sat_product_details
  → (aggregate for order total)
```

**~6+ joins** vs star schema's **2-3 joins** (fct → dim_customer, dim_product).

Raw Vault optimized for **load and audit**, not **query**.

---

## Problem 7: Vault → Star ETL

```sql
-- dim_customer from vault
SELECT h.customer_hk AS customer_key,
       s.first_name, s.last_name, s.city, s.email
FROM hub_customer h
JOIN sat_customer_details s ON h.customer_hk = s.customer_hk
WHERE s.end_date IS NULL;

-- fct_order_items from vault links + sats
SELECT lo.order_hk, lp.product_hk, s.unit_price, s.quantity, ...
FROM link_order_product lp
JOIN sat_order_item_details s ON ...
```

Information mart ETL transforms vault into query-friendly stars.

---

## Problem 8: Startup Decision

**Kimball star schema** — directly.

- One source, tight deadline, small team
- Vault adds complexity with no multi-source benefit yet
- Stars deliver dashboard in 2 weeks

Revisit vault when integrating source #5 with audit requirements.

---

## Why Stars on Top of Vault

| Raw Vault | Information Mart (Star) |
|-----------|-------------------------|
| Optimized for ingest, audit | Optimized for BI queries |
| Many joins, hash keys | Few joins, readable columns |
| Source-aligned structure | Business-aligned structure |

Analysts shouldn't write 8-join vault queries. DE builds marts as the consumption layer.

---

## FAANG Interview Angle

"Explain Data Vault" → hubs/links/satellites, hash keys, raw vault vs marts.

"We use Kimball day-to-day" → show you know *when* each applies, not just one approach.

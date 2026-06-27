# Assessment 3 — Solutions

## Part A: Conceptual Modeling

### A1 — Food Delivery ER

**Entities:**
- Customer, Restaurant, MenuItem, Order, OrderItem, Driver, Delivery

**Relationships:**
- Customer 1:N Order
- Restaurant 1:N MenuItem
- Order N:M MenuItem via OrderItem
- Order N:1 Restaurant
- Order N:1 Driver (via Delivery)
- Order 1:1 Delivery (typically)

**Grain of main order fact:** One row per **menu item per order** (line-item grain) for revenue analysis. Alternatively one row per order for order-level metrics — must declare which.

### A2 — Grain

**Grain** = what one row in a table represents.

`"One row per order"` is wrong when line items exist because product-level metrics (items sold, product revenue) can't be stored without duplication or array violations. Line-item grain: one row per product per order.

---

## Part B: Dimensional Modeling

### B1
| Item | Classification |
|------|----------------|
| store_region | Dimension attribute (dim_store) |
| transaction_id | Degenerate dimension |
| units_returned | Fact measure (additive) |
| return_rate_pct | Non-additive fact (ratio) |

### B2 — Subscription Star Schema

```
dim_customer (customer_key, customer_id, segment, country, ...)
dim_plan (plan_key, plan_name, tier, list_price, ...)
dim_date (date_key, date, month, quarter, ...)

fct_subscription_daily (
    date_key FK, customer_key FK, plan_key FK,
    mrr_amount, is_new_sub, is_churn, is_active
)
-- Grain: one row per customer per plan per day
```

### B3 — Conformed Dimensions

Same dimension table/instance used across multiple fact tables with consistent keys and attributes. `dim_date` shared ensures "Q1 2024" means the same date range in sales and returns — enables net revenue analysis and consistent time-based joins.

---

## Part C: SCD

### C1
**Type 1:** All 2023 orders now show Seattle — geographically wrong for historical analysis.

**Type 2:** 2023 orders retain Boston `customer_key`; post-move orders use new key with Seattle. Report accurately reflects city at time of order.

### C2 — SCD Type 2 ETL Steps

1. Load incoming dimension record from source
2. Lookup current row (`is_current = true`) by natural key
3. If no match → insert new row with new surrogate key, `is_current=true`
4. If match and no attribute changes → skip
5. If attributes changed → set current row `expiry_date = change_date - 1`, `is_current = false`
6. Insert new row with new surrogate key, updated attributes, `effective_date = change_date`, `is_current = true`
7. Facts loaded with surrogate key from step 6 for new transactions

---

## Part D: Vault & OLTP/OLAP

### D1
| Item | Component |
|------|-----------|
| order_id business key | **Hub** (hub_order) |
| Customer-Order relationship | **Link** |
| Customer email, address | **Satellite** (sat_customer_details) |
| Shipment status history | **Satellite** (sat_order_shipment) |

### D2
Raw Vault optimized for **parallel load, audit, multi-source integration** — many joins, hash keys, not business-friendly. Kimball marts **denormalize** vault data into query-optimized star schemas for BI tools and analysts.

### D3
**Why wrong:**
- Production OLTP serves live app — heavy analytics causes locks, slow writes, outages
- 2-year click aggregation scans billions of rows — wrong tool
- Normalized schema requires many joins

**Correct architecture:**
1. CDC/streaming from MySQL → Kafka/S3
2. ELT into cloud warehouse (BigQuery/Snowflake)
3. Model as star schema (`fct_clicks`, `dim_user`, `dim_date`)
4. PM queries warehouse or pre-built dashboard
5. Optional: pre-aggregate daily click summaries for faster reports

---

## Grading Notes

Partial credit for:
- Correct entities even if cardinalities slightly off
- Star schema with right fact/dim separation even if column names differ
- SCD explanation showing understanding of history vs overwrite

Zero credit for:
- "Just query production" without OLTP/OLAP distinction
- Confusing hub and satellite roles

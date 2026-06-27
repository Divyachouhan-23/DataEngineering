# OLTP vs OLAP — Solutions

---

## Problem 1: Classification

| System | Type |
|--------|------|
| Stripe payments | **OLTP** |
| Snowflake warehouse | **OLAP** |
| Shopify checkout inventory | **OLTP** |
| Tableau data source | **OLAP** |
| Uber driver location updates | **OLTP** (high-write operational) |
| Board report dataset | **OLAP** |

---

## Problem 2: Query Mapping

| Query | System |
|-------|--------|
| INSERT orders 500/sec | **OLTP** |
| SUM revenue by region, 2B rows | **OLAP** |
| UPDATE inventory qty | **OLTP** |
| COUNT events by user, 10B rows | **OLAP** |
| SELECT user by ID, single row | **OLTP** |

---

## Problem 3: Mobile App Pipeline

**OLTP:** PostgreSQL/DynamoDB — normalized schema for user accounts, sessions, current state. Handles app writes in real-time.

**Flow:** App → OLTP → CDC/Kafka/events → ETL/ELT (hourly or streaming micro-batch)

**OLAP:** BigQuery/Snowflake — star schema with `fct_events`, `dim_user`, `dim_date`. Refreshed hourly.

**DAU query:** Runs on OLAP — `COUNT(DISTINCT user_key) FROM fct_events WHERE date = ...`

---

## Problem 4: Mistake Analysis

**Why slow:** Full table scan + aggregation on 500M rows competes with OLTP write/read workloads. Shared production resources.

**Fix:**
1. Stop running on prod immediately
2. Replicate to OLAP via CDC or nightly ETL
3. Run aggregation on warehouse
4. Optionally create pre-aggregated mart for product totals

---

## Problem 5: OLTP → OLAP Transformation Steps

1. **Extract** customers, orders, order_items, products from OLTP
2. **Build dim_date** — calendar dimension
3. **Build dim_customer** — from customers, apply SCD2 if tracking history
4. **Build dim_product** — from products
5. **Build fct_order_items** — join order_items + orders, replace natural keys with surrogate keys from dims
6. **Compute measures** — line_total = quantity × unit_price
7. **Load** into warehouse tables
8. **Validate** — row counts, revenue totals match source

---

## Problem 6: ETL vs ELT

| Scenario | Choice | Why |
|----------|--------|-----|
| Small Oracle → cloud | **ETL** | Transform on-prem before limited upload |
| 500GB/day + dbt on Snowflake | **ELT** | Load raw to S3/stage, transform in warehouse compute |
| Legacy mainframe export window | **ETL** | Transform during limited extract window |
| Real-time dashboard | **Neither alone** | Streaming (Kafka/Flink) + micro-batch to OLAP |

---

## Problem 7: Latency Architecture

| Requirement | Architecture |
|-------------|--------------|
| Fraud alert < 1s | **Streaming** (Kafka + Flink) + rules engine, possibly OLTP for block action |
| Hourly sales | **OLAP batch** — hourly ETL/Airflow |
| Monthly financial close | **OLAP batch** — T+1 daily loads, month-end aggregation |
| Ad-hoc exploration | **OLAP** — analysts query warehouse directly |

---

## Problem 8: Columnar vs Row

**Columnar (OLAP):** Reads only needed columns. `SELECT SUM(revenue)` reads one column across billions of rows — minimal I/O.

**Row (OLTP):** Reads entire row for single-record access. `SELECT * FROM users WHERE id = 123` — one row, all columns, fast.

| Storage | Winning Query |
|---------|---------------|
| Row | `SELECT * FROM orders WHERE order_id = 999` |
| Columnar | `SELECT SUM(amount) FROM orders WHERE year = 2024` |

---

## Where Kafka Fits

Kafka is neither OLTP nor OLAP — it's an **event streaming platform**:

```
OLTP → CDC/events → Kafka → Stream processing → OLAP
                              ↘ Real-time apps
```

- Decouples OLTP from downstream consumers
- Enables both real-time and batch paths to OLAP
- Event log persists data for replay

You'll build this pattern in Phase 3.

---

## Mentor Summary

| Question | Answer |
|----------|--------|
| Where does app write? | OLTP |
| Where does analyst query? | OLAP |
| What do you build? | The pipeline between them |
| Can they be the same DB? | Not at FAANG scale — separate systems |

Phase 2 starts with ETL/ELT — applying everything you've learned here.

# OLTP vs OLAP — Exercises

---

## Problem 1: Classify the System

OLTP or OLAP?

1. Stripe payment processing database
2. Company Snowflake warehouse
3. Shopify store inventory during checkout
4. Tableau dashboard data source
5. Uber driver's real-time location updates
6. Monthly board report dataset

---

## Problem 2: Match Query to System

Which system runs each query?

1. `INSERT INTO orders VALUES (...)` — 500/sec
2. `SELECT SUM(revenue) BY region BY month` — scans 2B rows
3. `UPDATE inventory SET qty = qty - 1 WHERE product_id = 5`
4. `SELECT customer_id, COUNT(*) FROM events GROUP BY 1` — 10B rows
5. `SELECT * FROM users WHERE user_id = 123` — single row

---

## Problem 3: Design the Pipeline

A mobile app tracks user events (clicks, purchases). Describe:

1. OLTP component (what it stores, schema style)
2. How data flows to OLAP
3. OLAP component (schema style, refresh cadence)
4. What users query for "DAU last 30 days"

---

## Problem 4: Mistake Analysis

An analyst runs this on the production PostgreSQL:

```sql
SELECT product_id, SUM(quantity)
FROM order_items
GROUP BY product_id;
```

Table has 500M rows. App slows down. Explain why and the fix.

---

## Problem 5: Schema Transformation

Given OLTP tables (Phase 1 ecommerce: customers, orders, order_items, products), describe the transformation steps to produce OLAP star schema. Don't write SQL — list steps.

---

## Problem 6: ETL vs ELT Decision

| Scenario | ETL or ELT? | Why? |
|----------|-------------|------|
| Small dataset, on-prem Oracle → cloud warehouse | ? | |
| 500GB/day into Snowflake with dbt | ? | |
| Legacy mainframe with limited export window | ? | |
| Real-time dashboard (< 1 min latency) | ? | |

---

## Problem 7: Latency Requirements

Match architecture to requirement:

1. **Real-time fraud alert** (< 1 second)
2. **Hourly sales dashboard** (< 1 hour)
3. **Monthly financial close** (T+1 day)
4. **Ad-hoc analyst exploration** (minutes OK)

Options: OLTP only, OLAP batch, streaming + OLAP, ODS

---

## Problem 8: Columnar vs Row Storage

Why is columnar storage (Parquet, BigQuery) better for OLAP but row storage better for OLTP?

Give one query example where each wins.

---

## Reflection

Where does Kafka fit relative to OLTP and OLAP?

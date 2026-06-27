# Query Optimization — Solutions

---

## Problem 1: Execution Plans

```sql
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE customer_id = 1;
-- SEARCH orders USING INDEX idx_orders_customer (customer_id=?)

EXPLAIN QUERY PLAN SELECT * FROM orders WHERE status = 'delivered';
-- SCAN orders (full table scan)
```

**Why:** Index exists on `customer_id`, not `status`. Low-cardinality `status` often isn't indexed.

---

## Problem 2: Index Effectiveness

| Query | Uses Index? | Reason |
|-------|-------------|--------|
| `email = '...'` | **Yes** | Direct equality on indexed column |
| `LOWER(email) = '...'` | **No** | Function wraps column — index bypassed |
| `country LIKE '%USA%'` | **No** | Leading wildcard — full scan |
| `order_date BETWEEN ...` | **Yes** | Range scan on indexed column |

---

## Problem 3: Rewrites

```sql
-- A: index-friendly range
SELECT * FROM orders
WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01';

-- B: equality on raw column
SELECT * FROM customers WHERE email = 'alice@email.com';

-- C: can't index expression easily — filter in app or add computed column
-- Or accept scan if table small; at scale, precompute line_total column
SELECT * FROM order_items WHERE (quantity * unit_price) > 100;
-- Better schema:
-- ALTER TABLE order_items ADD COLUMN line_total REAL;
-- CREATE INDEX idx_line_total ON order_items(line_total);
```

---

## Problem 4: Composite Index

```sql
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);
```

Column order: equality first (`customer_id`), then range/sort (`order_date`).

**Would NOT use index efficiently:**

```sql
SELECT * FROM orders WHERE order_date >= '2024-01-01';
-- Missing leftmost prefix customer_id — full scan or date-only index needed
```

---

## Problem 5: JOIN Order

SQLite's query planner often produces similar plans for A and B. At warehouse scale:

- Filter early (predicate pushdown) reduces join input size
- Optimizers usually push filters down automatically
- Explicit subquery helps readability; trust EXPLAIN on your platform

On BigQuery/Snowflake, partition filter on `order_date` before join is critical.

---

## Problem 6: Partition Pruning Rank

**Fastest → Slowest:**

1. `event_date = '2024-06-15'` — single partition
2. `event_date BETWEEN '2024-06-01' AND '2024-06-30'` — 30 partitions
3. `strftime('%Y-%m', event_date) = '2024-06'` — **may scan ALL partitions** (function on partition key)
4. No WHERE — full table scan, all partitions

---

## Problem 7: Rewrite Slow Query

```sql
SELECT customer_id, COUNT(*)
FROM orders
WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01'
GROUP BY customer_id;
```

Improvements:
1. Replace `YEAR(order_date) = 2024` with range — enables index + partition pruning
2. Ensure index on `(order_date)` or `(customer_id, order_date)` depending on query pattern
3. At warehouse scale, table partitioned by `order_date` — range filter prunes partitions

---

## Problem 8: SELECT * Audit

```sql
-- Before
SELECT * FROM orders WHERE status = 'delivered';

-- After
SELECT order_id, customer_id, order_date FROM orders WHERE status = 'delivered';
```

**I/O savings:** Reading 3/50 columns ≈ **94% less column I/O** in columnar storage (Parquet, BigQuery, Snowflake). Row stores benefit less but still reduce memory.

---

## Problem 9: Materialized View Strategy

1. **Nightly/hourly ETL** pre-aggregates `category_revenue_daily`
2. **Materialized view** refreshed on schedule (or incremental)
3. Dashboard queries 1M rows instead of 500M — sub-second
4. Trade-off: staleness vs freshness (5-min refresh if needed)

```sql
CREATE TABLE category_revenue_daily AS
SELECT date, category, SUM(revenue) AS revenue
FROM daily_sales GROUP BY date, category;
-- Refresh via scheduled job
```

---

## Problem 10: Sudden Slowdown — 8 Causes

1. Table grew significantly (crossed size threshold)
2. Statistics outdated — optimizer picks bad plan
3. Index dropped or corrupted
4. New index caused plan regression
5. Increased concurrent load — resource contention
6. Data skew — one key dominates after recent ingest
7. Network/storage issue on cloud node
8. Query changed subtly (implicit cast, removed filter)
9. (Bonus) Cold cache — first run after maintenance

---

## OLTP vs OLAP Optimization

| | OLTP | OLAP |
|---|------|------|
| Goal | Fast single-row reads/writes | Fast aggregations over millions |
| Schema | Normalized (3NF) | Denormalized (star schema) |
| Indexes | Many, selective | Fewer, partition + cluster |
| Typical fix | Index tuning, query rewrite | Partition pruning, pre-aggregation, column pruning |

Data engineers mostly optimize **OLAP** workloads.

---

## Mentor Note

In interviews, when asked "how would you optimize this query?", always say: "I'd run EXPLAIN first, check for full table scans, verify partition filters, and consider pre-aggregation if this runs repeatedly." Structured answers impress more than random index suggestions.

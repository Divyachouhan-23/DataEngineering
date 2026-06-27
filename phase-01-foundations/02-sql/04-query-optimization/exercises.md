# Query Optimization — Exercises

Use `de_phase1.db` with `EXPLAIN QUERY PLAN`.

---

## Problem 1: Read an Execution Plan

Run EXPLAIN QUERY PLAN for:

```sql
SELECT * FROM orders WHERE customer_id = 1;
SELECT * FROM orders WHERE status = 'delivered';
```

1. Which uses an index? Which scans?
2. Why the difference?

---

## Problem 2: Index or Not?

For each query, say whether an index on the specified column helps:

1. `WHERE email = 'alice@email.com'` — index on `email`
2. `WHERE LOWER(email) = 'alice@email.com'` — index on `email`
3. `WHERE country LIKE '%USA%'` — index on `country`
4. `WHERE order_date BETWEEN '2024-01-01' AND '2024-06-30'` — index on `order_date`

---

## Problem 3: Rewrite for Performance

Rewrite these to be more index-friendly:

```sql
-- A
SELECT * FROM orders WHERE strftime('%Y', order_date) = '2024';

-- B
SELECT * FROM customers WHERE SUBSTR(email, 1, 5) = 'alice';

-- C
SELECT * FROM order_items WHERE quantity * unit_price > 100;
```

---

## Problem 4: Composite Index Design

You frequently run:

```sql
SELECT * FROM orders
WHERE customer_id = ? AND order_date >= ? AND order_date <= ?
ORDER BY order_date;
```

1. Design the optimal composite index (column order matters!)
2. Explain leftmost prefix rule with an example that would NOT use the index

---

## Problem 5: JOIN Order Hypothesis

Compare EXPLAIN for:

```sql
-- Query A: filter before join
SELECT c.first_name, o.order_id
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_date >= '2024-04-01';

-- Query B: same but filter in subquery
SELECT c.first_name, o.order_id
FROM customers c
JOIN (
    SELECT * FROM orders WHERE order_date >= '2024-04-01'
) o ON c.customer_id = o.customer_id;
```

Does SQLite optimize them similarly? What would you expect at scale?

---

## Problem 6: Partition Pruning Scenario

A `events` table has 10 billion rows partitioned by `event_date` (daily).

Rank these queries fastest to slowest:

1. `WHERE event_date = '2024-06-15'`
2. `WHERE event_date BETWEEN '2024-06-01' AND '2024-06-30'`
3. `WHERE strftime('%Y-%m', event_date) = '2024-06'`
4. No WHERE clause

Explain.

---

## Problem 7: Fix the Slow Query

This query is slow on a 100M row table:

```sql
SELECT customer_id, COUNT(*)
FROM orders
WHERE YEAR(order_date) = 2024
GROUP BY customer_id;
```

Rewrite and explain improvements.

---

## Problem 8: SELECT * Audit

Given a reporting query that only needs 3 columns but uses SELECT *, rewrite it. Estimate I/O savings if row width is 50 columns, table has 10M rows.

---

## Problem 9: Materialized View Decision

A dashboard runs this every 5 minutes:

```sql
SELECT category, SUM(revenue) FROM daily_sales GROUP BY category;
```

The underlying join takes 30 seconds on 500M rows. Suggest an optimization strategy (hint: pre-aggregation).

---

## Problem 10: Debugging Scenario

A query that ran in 2 seconds yesterday takes 60 seconds today. List 8 possible causes (no code needed — written answer).

---

## Reflection

What's the difference between optimizing OLTP vs OLAP queries?

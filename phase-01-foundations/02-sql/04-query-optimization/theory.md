# Query Optimization — Theory

Writing correct SQL is step one. Writing **fast** SQL at FAANG scale — billions of rows — is what separates senior engineers. This module teaches you to read execution plans and fix slow queries.

---

## 1. How Databases Execute Queries

Logical order: **FROM → JOIN → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT**

Physical execution may differ — the **query optimizer** reorders for efficiency.

---

## 2. EXPLAIN — Your Best Friend

```sql
EXPLAIN QUERY PLAN
SELECT c.first_name, SUM(oi.quantity * oi.unit_price)
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_date >= '2024-01-01'
GROUP BY c.first_name;
```

SQLite uses `EXPLAIN QUERY PLAN`. PostgreSQL uses `EXPLAIN ANALYZE`. Snowflake/BigQuery have query profiles.

**Look for:**
- **Table scans (Seq Scan)** vs **Index scans** — scans on large tables are slow
- **Join types** — hash join, merge join, nested loop
- **Estimated vs actual rows** — large gaps = bad statistics

---

## 3. Index Usage Rules

### Indexes help when:

```sql
WHERE indexed_column = value          -- equality
WHERE indexed_column BETWEEN a AND b  -- range
WHERE indexed_column LIKE 'prefix%'     -- prefix only (not '%suffix')
JOIN ON indexed_column = other.key
ORDER BY indexed_column
```

### Indexes don't help when:

```sql
WHERE func(column) = value     -- function on column
WHERE column LIKE '%text%'     -- leading wildcard
WHERE column IS NOT NULL       -- sometimes (low selectivity)
```

### Composite indexes — leftmost prefix rule

Index on `(customer_id, order_date)` helps:

```sql
WHERE customer_id = 5                    -- yes
WHERE customer_id = 5 AND order_date > '2024-01-01'  -- yes
WHERE order_date > '2024-01-01'        -- no (skips leftmost)
```

---

## 4. Join Strategies

| Strategy | When Used | Complexity |
|----------|-----------|------------|
| **Nested Loop** | Small tables, indexed inner | O(n × m) worst case |
| **Hash Join** | Large equi-joins, no useful index | O(n + m) build + probe |
| **Merge Join** | Both sides sorted on join key | O(n + m) |

**DE tip:** Broadcast small dimension tables in Spark; ensure join keys are same type (no implicit casts).

---

## 5. Common Anti-Patterns

### SELECT *

```sql
SELECT * FROM orders;  -- bad in prod — reads all columns
SELECT order_id, customer_id, order_date FROM orders;  -- good
```

Column pruning reduces I/O — critical in columnar warehouses.

### Functions on indexed columns

```sql
WHERE date(created_at) = '2024-01-01'  -- can't use index on created_at
WHERE created_at >= '2024-01-01' AND created_at < '2024-01-02'  -- index-friendly
```

### OR conditions

```sql
WHERE status = 'delivered' OR status = 'shipped'
-- Better:
WHERE status IN ('delivered', 'shipped')
```

### Correlated subqueries on large tables

Often rewrite as JOIN or window function.

---

## 6. Partition Pruning

Large tables partitioned by date:

```sql
WHERE order_date = '2024-06-01'  -- reads one partition
WHERE YEAR(order_date) = 2024    -- may scan ALL partitions
```

**Always filter on partition column directly** with literal or parameterized range.

Hive/Snowflake/BigQuery skip irrelevant partitions — massive cost savings.

---

## 7. Aggregation Optimization

- Pre-aggregate in ETL (materialized views, summary tables)
- Filter before GROUP BY (WHERE, not HAVING when possible)
- `COUNT(*)` vs `COUNT(column)` — latter skips NULLs but may not use index

---

## 8. Warehouse-Specific Tips

| Platform | Key Optimization |
|----------|------------------|
| **Snowflake** | Clustering keys, warehouse size, result cache |
| **BigQuery** | Partition + cluster columns, avoid SELECT *, slot usage |
| **Redshift** | Distribution keys, sort keys, VACUUM |
| **PostgreSQL** | Indexes, VACUUM ANALYZE, connection pooling |

---

## 9. Debugging Slow Queries — Checklist

1. Run EXPLAIN — table scan on big table?
2. Missing index on join/filter columns?
3. Function wrapping indexed column?
4. Partition column filtered?
5. Statistics stale? (RUN ANALYZE)
6. Returning too many rows? (missing LIMIT in dev)
7. Cross join accidentally? (missing join condition)

---

## Key Takeaways

1. EXPLAIN before optimizing — measure, don't guess.
2. Index join and filter columns; respect composite leftmost prefix.
3. Filter on partition columns with literals/ranges, not functions.
4. SELECT only columns you need — especially in columnar stores.

**Next:** [exercises.md](./exercises.md)

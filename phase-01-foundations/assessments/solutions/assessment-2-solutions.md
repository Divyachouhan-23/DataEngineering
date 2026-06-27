# Assessment 2 — Solutions

## Part A: Conceptual

### A1
**PRIMARY KEY** uniquely identifies each row in a table; cannot be NULL. **FOREIGN KEY** references a primary key in another table, enforcing referential integrity between related tables.

### A2
**2NF/3NF violation** — category depends on product, not the order_item key. Causes redundancy and update anomalies (change category in one place, miss others).

### A3
**WHERE** filters individual rows before grouping. **HAVING** filters groups after `GROUP BY` aggregation. Example: `WHERE status = 'delivered'` before group; `HAVING COUNT(*) > 5` after.

### A4
**INNER JOIN** returns only matching rows from both tables. **LEFT JOIN** returns all rows from left table, NULLs where no match on right. **LEFT JOIN + IS NULL** finds rows in left table with **no match** in right (e.g., customers with no orders).

### A5
**Partition pruning** skips reading irrelevant partitions when filter matches partition column. `YEAR(order_date)` applies a function to the column, preventing the optimizer from pruning — must scan all partitions. Use range: `order_date >= '2024-01-01' AND order_date < '2025-01-01'`.

---

## Part B: Fundamentals

### B1
```sql
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;
```

### B2
```sql
SELECT c.country, ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.country
ORDER BY total_revenue DESC;
```

### B3
```sql
SELECT p.product_name, p.category,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_revenue DESC;
```

---

## Part C: Advanced

### C1
```sql
WITH ranked AS (
    SELECT o.customer_id, o.order_id, o.order_date, c.first_name,
           ROW_NUMBER() OVER (PARTITION BY o.customer_id ORDER BY o.order_date) AS rn
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
)
SELECT customer_id, first_name, order_id, order_date
FROM ranked WHERE rn = 2;
```

Note: customers with fewer than 2 orders won't appear — correct behavior.

### C2
```sql
WITH daily AS (
    SELECT o.order_date, SUM(oi.quantity * oi.unit_price) AS day_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'delivered' AND o.order_date >= '2024-01-01'
    GROUP BY o.order_date
)
SELECT order_date, day_revenue,
       SUM(day_revenue) OVER (ORDER BY order_date) AS running_total
FROM daily
ORDER BY order_date;
```

### C3
```sql
WITH cat_revenue AS (
    SELECT p.category, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY p.category
),
avg_rev AS (
    SELECT AVG(revenue) AS avg_category_revenue FROM cat_revenue
)
SELECT cr.category, cr.revenue
FROM cat_revenue cr, avg_rev ar
WHERE cr.revenue > ar.avg_category_revenue;
```

---

## Part D: Optimization

### D1
```sql
SELECT * FROM events
WHERE event_timestamp >= '2024-06-15 00:00:00'
  AND event_timestamp < '2024-06-16 00:00:00';
```

Filter on raw partition column with range, not function wrapper.

### D2
Columnar storage reads only requested columns. `SELECT *` reads **all columns** across billions of rows — massive unnecessary I/O. Specifying needed columns can reduce I/O by 90%+.

### D3
```sql
CREATE INDEX idx_orders_customer_status ON orders(customer_id, status);
```

Composite index: equality on `customer_id` (leftmost) + filter on `status`. Query using only `status` without `customer_id` would **not** use this index efficiently (leftmost prefix rule).

Alternative: separate indexes if queries vary — depends on workload.

---

## Common Mistakes to Review

| Mistake | Fix |
|---------|-----|
| Used INNER JOIN for "never ordered" | Use LEFT JOIN + IS NULL |
| Used WHERE for aggregate filter | Use HAVING |
| Correlated subquery for 2nd order | Window function with ROW_NUMBER |
| YEAR() on partition column | Range filter on raw date |

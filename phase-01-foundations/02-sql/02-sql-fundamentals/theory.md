# SQL Fundamentals — Theory

This module covers the SQL you'll write every day and in every FAANG interview. Fluency here is non-negotiable.

---

## 1. SELECT Basics

```sql
SELECT column1, column2
FROM table_name
WHERE condition
ORDER BY column1 DESC
LIMIT 10;
```

**Execution order (logical):** FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT

---

## 2. JOINs

```sql
-- INNER: only matching rows
SELECT c.first_name, o.order_id
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id;

-- LEFT: all from left, matching from right (NULL if no match)
SELECT c.first_name, o.order_id
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;

-- FULL OUTER: all from both (SQLite lacks FULL OUTER — use UNION trick)
-- CROSS: Cartesian product — every combo (use carefully!)
```

### JOIN Selection Guide

| Need | Join Type |
|------|-----------|
| Only customers who ordered | INNER |
| All customers, show orders if any | LEFT |
| Find customers with NO orders | LEFT + `WHERE o.order_id IS NULL` |
| Match two fact tables | INNER on key |

---

## 3. Aggregation

```sql
SELECT
    country,
    COUNT(*) AS customer_count,
    MIN(signup_date) AS first_signup
FROM customers
GROUP BY country
HAVING COUNT(*) > 1
ORDER BY customer_count DESC;
```

**WHERE vs HAVING:**
- `WHERE` filters rows **before** grouping
- `HAVING` filters groups **after** aggregation

---

## 4. Subqueries

```sql
-- Scalar subquery
SELECT * FROM products
WHERE unit_price > (SELECT AVG(unit_price) FROM products);

-- IN subquery
SELECT * FROM customers
WHERE customer_id IN (
    SELECT customer_id FROM orders WHERE status = 'delivered'
);

-- Correlated subquery (references outer query)
SELECT c.first_name,
    (SELECT COUNT(*) FROM orders o WHERE o.customer_id = c.customer_id) AS order_count
FROM customers c;
```

Correlated subqueries can be slow — often rewrite as JOINs.

---

## 5. CTEs (Common Table Expressions)

```sql
WITH delivered_orders AS (
    SELECT customer_id, COUNT(*) AS cnt
    FROM orders
    WHERE status = 'delivered'
    GROUP BY customer_id
),
top_customers AS (
    SELECT customer_id FROM delivered_orders WHERE cnt >= 2
)
SELECT c.first_name, c.last_name, d.cnt
FROM customers c
INNER JOIN delivered_orders d ON c.customer_id = d.customer_id
WHERE c.customer_id IN (SELECT customer_id FROM top_customers);
```

**Why CTEs:**
- Readability — name intermediate steps
- Reuse same subquery multiple times
- Recursive CTEs (advanced module)

---

## 6. Set Operations

```sql
SELECT city FROM customers WHERE country = 'USA'
UNION                          -- deduplicated
SELECT city FROM customers WHERE country = 'UK';

SELECT customer_id FROM orders
INTERSECT
SELECT customer_id FROM orders WHERE status = 'delivered';
```

---

## 7. Useful Functions

```sql
-- String
UPPER(email), LOWER(email), TRIM(name), CONCAT(first_name, ' ', last_name)

-- Date (SQLite)
date('now'), strftime('%Y-%m', order_date), julianday(end) - julianday(start)

-- Conditional
CASE WHEN status = 'delivered' THEN 1 ELSE 0 END
COALESCE(city, 'Unknown')

-- Null
NULLIF(column, 0)   -- avoid divide by zero
IFNULL(city, 'N/A') -- SQLite alias for COALESCE
```

---

## 8. Real-World DE Patterns

### Revenue calculation

```sql
SELECT
    o.order_id,
    SUM(oi.quantity * oi.unit_price) AS order_total
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id;
```

### Customers with no orders

```sql
SELECT c.*
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;
```

---

## Key Takeaways

1. Know JOIN types cold — interviewers love "find users who never X"
2. WHERE filters rows; HAVING filters groups
3. CTEs improve readability — use them in complex queries
4. Always understand logical execution order

**Next:** [exercises.md](./exercises.md)

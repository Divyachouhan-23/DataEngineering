# SQL Fundamentals — Solutions

---

## Problem 1: Basic SELECT

```sql
SELECT * FROM customers WHERE country = 'USA';

SELECT * FROM products
WHERE category = 'Electronics' AND unit_price > 40;

SELECT * FROM orders
WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01'
ORDER BY order_date DESC;
```

---

## Problem 2: JOINs

```sql
-- Order with customer name
SELECT o.order_id, c.first_name, c.last_name, o.order_date
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- All customers + order count
SELECT c.customer_id, c.first_name, c.last_name, COUNT(o.order_id) AS order_count
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name;

-- Never ordered products
SELECT p.*
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.order_item_id IS NULL;
```

Classic LEFT JOIN + IS NULL pattern for "find entities with no related records."

---

## Problem 3: Aggregation

```sql
-- Revenue by category
SELECT p.category, ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category;

-- Avg order value per customer
SELECT c.customer_id, c.first_name,
       ROUND(AVG(order_total), 2) AS avg_order_value
FROM customers c
JOIN (
    SELECT o.customer_id, o.order_id, SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.customer_id, o.order_id
) t ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.first_name;

-- Orders by status
SELECT status, COUNT(*) AS cnt FROM orders GROUP BY status;
```

---

## Problem 4: HAVING

```sql
SELECT country, COUNT(*) AS customer_count
FROM customers
GROUP BY country
HAVING COUNT(*) > 1;

SELECT c.customer_id, c.first_name, SUM(oi.quantity * oi.unit_price) AS total_spend
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'delivered'
GROUP BY c.customer_id, c.first_name
HAVING SUM(oi.quantity * oi.unit_price) > 100;

SELECT category, AVG(unit_price) AS avg_price
FROM products
GROUP BY category
HAVING AVG(unit_price) > 30;
```

---

## Problem 5: Subqueries

```sql
SELECT * FROM products
WHERE unit_price > (SELECT AVG(unit_price) FROM products);

SELECT customer_id, COUNT(DISTINCT order_id) AS order_count
FROM orders
GROUP BY customer_id
HAVING COUNT(DISTINCT order_id) >= 2;

SELECT order_id, order_total
FROM (
    SELECT o.order_id, SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id
)
WHERE order_total > (SELECT AVG(order_total) FROM (
    SELECT SUM(oi.quantity * oi.unit_price) AS order_total
    FROM order_items oi GROUP BY oi.order_id
));
```

---

## Problem 6: CTE Version

```sql
WITH order_totals AS (
    SELECT o.order_id, SUM(oi.quantity * oi.unit_price) AS total
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id
),
avg_total AS (
    SELECT AVG(total) AS avg_val FROM order_totals
)
SELECT ot.order_id, ot.total
FROM order_totals ot, avg_total a
WHERE ot.total > a.avg_val;
```

Much more readable than nested subqueries.

---

## Problem 7: CASE

```sql
WITH order_totals AS (
    SELECT o.order_id, o.status, SUM(oi.quantity * oi.unit_price) AS total
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id, o.status
)
SELECT order_id, total,
    CASE
        WHEN total > 100 THEN 'High Value'
        WHEN total >= 50 THEN 'Medium'
        ELSE 'Low'
    END AS value_tier
FROM order_totals;
```

---

## Problem 8: Monthly Revenue

```sql
SELECT strftime('%Y-%m', o.order_date) AS month,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'delivered'
  AND o.order_date >= '2024-01-01'
GROUP BY strftime('%Y-%m', o.order_date)
ORDER BY month;
```

---

## Problem 9: Customer Summary

```sql
WITH order_totals AS (
    SELECT o.order_id, o.customer_id, o.order_date,
           SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id, o.customer_id, o.order_date
)
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS full_name,
    c.city,
    c.country,
    COUNT(ot.order_id) AS total_orders,
    ROUND(COALESCE(SUM(ot.order_total), 0), 2) AS total_spend,
    MIN(ot.order_date) AS first_order,
    MAX(ot.order_date) AS last_order
FROM customers c
LEFT JOIN order_totals ot ON c.customer_id = ot.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.city, c.country;
```

---

## Problem 10: Bug Fix

**Bug:** `COUNT(*)` in WHERE — aggregate not allowed in WHERE.

**Fixed:**

```sql
SELECT status, COUNT(*)
FROM orders
GROUP BY status
HAVING COUNT(*) > 5;
```

Or if filtering raw rows before group: use WHERE on non-aggregated columns only.

---

## Interview Pattern

"Find users who never X" → **LEFT JOIN + WHERE X.id IS NULL**. Appears in 30%+ of SQL interviews.

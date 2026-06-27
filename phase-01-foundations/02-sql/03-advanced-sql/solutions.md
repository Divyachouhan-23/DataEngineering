# Advanced SQL — Solutions

---

## Problem 1: Ranking Orders

```sql
SELECT c.first_name, o.order_id, o.order_date,
    ROW_NUMBER() OVER (PARTITION BY o.customer_id ORDER BY o.order_date) AS rn,
    RANK() OVER (PARTITION BY o.customer_id ORDER BY o.order_date) AS rk,
    DENSE_RANK() OVER (PARTITION BY o.customer_id ORDER BY o.order_date) AS dr
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;
```

Same-date orders: ROW_NUMBER gives unique ranks; RANK/DENSE_RANK tie.

---

## Problem 2: Latest Order Per Customer

```sql
WITH ranked AS (
    SELECT o.*, c.first_name,
        ROW_NUMBER() OVER (PARTITION BY o.customer_id ORDER BY o.order_date DESC, o.order_id DESC) AS rn
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
)
SELECT customer_id, first_name, order_id, order_date, status
FROM ranked WHERE rn = 1;
```

Tie-break with `order_id DESC` for determinism.

---

## Problem 3: Running Revenue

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

---

## Problem 4: LAG

```sql
WITH customer_orders AS (
    SELECT customer_id, order_id, order_date,
        LAG(order_id) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_order_id,
        LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_order_date
    FROM orders
)
SELECT customer_id, order_id, order_date, prev_order_id,
    julianday(order_date) - julianday(prev_order_date) AS days_since_prev
FROM customer_orders;
```

---

## Problem 5: Top 2 Products Per Category

```sql
WITH product_revenue AS (
    SELECT p.category, p.product_id, p.product_name,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY p.category, p.product_id, p.product_name
),
ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY category ORDER BY revenue DESC) AS rn
    FROM product_revenue
)
SELECT category, product_name, revenue FROM ranked WHERE rn <= 2;
```

---

## Problem 6: Pivot

```sql
WITH order_rev AS (
    SELECT p.category, strftime('%m', o.order_date) AS month,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status = 'delivered' AND o.order_date >= '2024-01-01'
    GROUP BY p.category, strftime('%m', o.order_date)
)
SELECT category,
    SUM(CASE WHEN month = '01' THEN revenue ELSE 0 END) AS jan,
    SUM(CASE WHEN month = '02' THEN revenue ELSE 0 END) AS feb,
    SUM(CASE WHEN month = '03' THEN revenue ELSE 0 END) AS mar,
    SUM(CASE WHEN month = '04' THEN revenue ELSE 0 END) AS apr,
    SUM(CASE WHEN month = '05' THEN revenue ELSE 0 END) AS may,
    SUM(CASE WHEN month = '06' THEN revenue ELSE 0 END) AS jun
FROM order_rev
GROUP BY category;
```

---

## Problem 7: Date Spine

```sql
WITH RECURSIVE date_spine AS (
    SELECT date('2024-01-01') AS dt
    UNION ALL
    SELECT date(dt, '+1 day') FROM date_spine WHERE dt < date('2024-01-31')
),
daily_orders AS (
    SELECT order_date, COUNT(*) AS order_count
    FROM orders GROUP BY order_date
)
SELECT d.dt, COALESCE(o.order_count, 0) AS order_count
FROM date_spine d
LEFT JOIN daily_orders o ON d.dt = o.order_date
ORDER BY d.dt;
```

Date spines ensure charts/reports show zero-activity days — standard in dbt `date_spine` macros.

---

## Problem 8: Sessionization

```sql
WITH ordered AS (
    SELECT user_id, event_time, event_type,
        LAG(event_time) OVER (PARTITION BY user_id ORDER BY event_time) AS prev_time
    FROM events
),
flagged AS (
    SELECT *,
        CASE
            WHEN prev_time IS NULL THEN 1
            WHEN (julianday(event_time) - julianday(prev_time)) * 86400 > 1800 THEN 1
            ELSE 0
        END AS new_session
    FROM ordered
),
sessioned AS (
    SELECT *,
        SUM(new_session) OVER (PARTITION BY user_id ORDER BY event_time) AS session_id
    FROM flagged
)
SELECT * FROM sessioned;
```

Pattern: flag session starts → cumulative sum = session_id.

---

## Problem 9: Percent of Total

```sql
WITH product_rev AS (
    SELECT p.product_name, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY p.product_name
)
SELECT product_name, revenue,
    ROUND(100.0 * revenue / SUM(revenue) OVER (), 2) AS pct_of_total
FROM product_rev
ORDER BY revenue DESC;
```

---

## Problem 10: Dedup

```sql
WITH ranked AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY order_id, product_id ORDER BY order_item_id) AS rn
    FROM order_items
)
SELECT * FROM ranked WHERE rn = 1;
```

Same pattern as keeping latest record — change ORDER BY direction.

---

## FAANG Interview Tip

When asked "nth highest salary" or "top product per category":
1. Window function to rank
2. Filter `rn = N`
3. Mention tie-handling (RANK vs ROW_NUMBER)

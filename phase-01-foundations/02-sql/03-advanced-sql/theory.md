# Advanced SQL — Theory

Advanced SQL separates good data engineers from great ones. Window functions, pivots, and recursive CTEs appear in FAANG interviews and real analytics work daily.

---

## 1. Window Functions

Perform calculations across related rows **without collapsing** the result set (unlike GROUP BY).

```sql
SELECT
    customer_id,
    order_date,
    order_id,
    ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS order_seq
FROM orders;
```

### Syntax

```sql
function() OVER (
    PARTITION BY column    -- optional: group rows
    ORDER BY column        -- required for ranking functions
    ROWS/RANGE BETWEEN ... -- optional frame
)
```

### Essential Functions

| Function | Purpose |
|----------|---------|
| `ROW_NUMBER()` | Unique sequential number per partition |
| `RANK()` | Rank with gaps for ties (1,2,2,4) |
| `DENSE_RANK()` | Rank without gaps (1,2,2,3) |
| `LAG(col, n)` | Value from n rows before |
| `LEAD(col, n)` | Value from n rows after |
| `SUM() OVER` | Running total |
| `AVG() OVER` | Moving average |
| `NTILE(n)` | Divide into n buckets |

### Running Total Example

```sql
SELECT order_date, amount,
    SUM(amount) OVER (ORDER BY order_date) AS running_total
FROM daily_sales;
```

---

## 2. Top-N Per Group

```sql
WITH ranked AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC) AS rn
    FROM orders
)
SELECT * FROM ranked WHERE rn = 1;  -- latest order per customer
```

Classic FAANG interview pattern.

---

## 3. Pivot / Unpivot

### Pivot (rows → columns)

SQLite lacks native PIVOT — use conditional aggregation:

```sql
SELECT customer_id,
    SUM(CASE WHEN strftime('%m', order_date) = '01' THEN total ELSE 0 END) AS jan,
    SUM(CASE WHEN strftime('%m', order_date) = '02' THEN total ELSE 0 END) AS feb
FROM order_totals
GROUP BY customer_id;
```

Snowflake/BigQuery/PostgreSQL have `PIVOT` syntax.

### Unpivot (columns → rows)

```sql
SELECT customer_id, 'jan' AS month, jan AS revenue FROM pivot_table
UNION ALL
SELECT customer_id, 'feb', feb FROM pivot_table;
```

---

## 4. Recursive CTEs

For hierarchies: org charts, category trees, date sequences.

```sql
WITH RECURSIVE date_series AS (
    SELECT date('2024-01-01') AS dt
    UNION ALL
    SELECT date(dt, '+1 day')
    FROM date_series
    WHERE dt < date('2024-01-07')
)
SELECT dt FROM date_series;
```

```sql
WITH RECURSIVE org AS (
    SELECT employee_id, manager_id, name, 1 AS depth
    FROM employees WHERE manager_id IS NULL
    UNION ALL
    SELECT e.employee_id, e.manager_id, e.name, o.depth + 1
    FROM employees e
    JOIN org o ON e.manager_id = o.employee_id
)
SELECT * FROM org;
```

---

## 5. Funnel Analysis

```sql
WITH steps AS (
    SELECT user_id,
        MAX(CASE WHEN event = 'signup' THEN 1 ELSE 0 END) AS did_signup,
        MAX(CASE WHEN event = 'add_to_cart' THEN 1 ELSE 0 END) AS did_cart,
        MAX(CASE WHEN event = 'purchase' THEN 1 ELSE 0 END) AS did_purchase
    FROM events
    GROUP BY user_id
)
SELECT
    SUM(did_signup) AS signups,
    SUM(did_cart) AS added_to_cart,
    SUM(did_purchase) AS purchases
FROM steps;
```

---

## 6. Cohort Retention

```sql
WITH user_cohort AS (
    SELECT user_id, strftime('%Y-%m', MIN(signup_date)) AS cohort_month
    FROM users GROUP BY user_id
),
activity AS (
    SELECT user_id, strftime('%Y-%m', activity_date) AS activity_month
    FROM user_events
)
SELECT
    uc.cohort_month,
    julianday(a.activity_month || '-01') - julianday(uc.cohort_month || '-01') AS months_since,
    COUNT(DISTINCT uc.user_id) AS active_users
FROM user_cohort uc
JOIN activity a ON uc.user_id = a.user_id
GROUP BY uc.cohort_month, months_since;
```

---

## 7. Deduplication with Windows

```sql
WITH deduped AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY user_id, event_type
            ORDER BY event_timestamp DESC
        ) AS rn
    FROM events
)
SELECT * FROM deduped WHERE rn = 1;
```

Keep latest event per user per type — common in ETL.

---

## Key Takeaways

1. Window functions keep row detail while computing aggregates — essential for rankings and running totals.
2. `ROW_NUMBER()` + filter is the top-N-per-group pattern — memorize it.
3. Recursive CTEs generate sequences and traverse hierarchies.
4. Funnel and cohort queries combine CASE, GROUP BY, and windows.

**Next:** [exercises.md](./exercises.md)

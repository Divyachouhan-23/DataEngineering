# Advanced SQL — Exercises

Use `de_phase1.db`. For Problems 7–8, use inline sample data (CREATE TEMP TABLE).

---

## Problem 1: ROW_NUMBER & RANK

For each customer, rank their orders by date (earliest = 1). Show customer name, order_id, order_date, rank.

Compare `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()` if two orders same date.

---

## Problem 2: Latest Order Per Customer

Return each customer's most recent order (order_id, date, status). Use window function, not correlated subquery.

---

## Problem 3: Running Revenue

Calculate cumulative daily revenue for delivered orders in 2024 (running total ordered by date).

---

## Problem 4: LAG / LEAD

For each customer's orders ordered by date, show:
- current order_id
- previous order_id (LAG)
- days since previous order

---

## Problem 5: Top 2 Products by Revenue Per Category

Use `ROW_NUMBER()` or `RANK()` to find top 2 products by total revenue within each category.

---

## Problem 6: Pivot — Revenue by Month

Pivot 2024 delivered order revenue so columns are months (Jan–Jun sufficient), rows are product categories.

---

## Problem 7: Recursive CTE — Date Spine

Generate all dates from 2024-01-01 to 2024-01-31 using recursive CTE.

Left join orders to this spine to show days with zero orders.

---

## Problem 8: Sessionization (Inline Data)

```sql
CREATE TEMP TABLE events (
    user_id INT, event_time TEXT, event_type TEXT
);
INSERT INTO events VALUES
(1, '2024-01-01 10:00:00', 'click'),
(1, '2024-01-01 10:05:00', 'click'),
(1, '2024-01-01 11:00:00', 'click'),  -- new session (>30 min gap)
(2, '2024-01-01 10:00:00', 'click');
```

Assign session_id: new session if > 30 minutes since previous event for same user.

---

## Problem 9: Percent of Total

Show each product's revenue and its percentage of total revenue (use window SUM without PARTITION).

---

## Problem 10: Deduplication

If `order_items` had duplicate rows (same order_id + product_id), write query keeping only the row with lowest `order_item_id`.

---

## Reflection

When did you choose ROW_NUMBER over RANK? Why are recursive CTEs useful for date spines in data warehouses?

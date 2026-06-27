# SQL Fundamentals — Exercises

Database: `phase-01-foundations/datasets/de_phase1.db`

---

## Problem 1: Basic SELECT

1. List all customers from USA
2. List products in 'Electronics' category priced above $40
3. List orders from 2024, newest first

---

## Problem 2: JOINs

1. Show each order with customer first name, last name, and order date
2. Show all customers and their order count (include customers with 0 orders)
3. List products that have never been ordered

---

## Problem 3: Aggregation

1. Total revenue by product category (quantity × unit_price from order_items joined to products)
2. Average order value per customer (only customers with at least 1 order)
3. Count orders by status

---

## Problem 4: HAVING

1. Countries with more than 1 customer
2. Customers who have spent more than $100 total (delivered orders only)
3. Product categories with average unit price > $30

---

## Problem 5: Subqueries

1. Products priced above the overall average price
2. Customers who placed an order in every month of 2024 that has orders (tricky — at least: customers with 2+ orders)
3. Orders with total value greater than the average order total

---

## Problem 6: CTEs

Rewrite Problem 5.3 using a CTE instead of nested subquery.

Then: write a CTE pipeline that calculates:
1. `order_totals` — order_id, total
2. `avg_total` — single average value
3. Final SELECT of orders above average

---

## Problem 7: CASE & Conditional Logic

1. Label each order as 'High Value' (total > $100), 'Medium' ($50–100), 'Low' (< $50)
2. Count orders per status, showing 0 for any missing status (hint: CASE or cross join with status list)

---

## Problem 8: Real-World — Monthly Revenue

Calculate total revenue by month for 2024 (YYYY-MM), only `delivered` orders, sorted chronologically.

---

## Problem 9: Real-World — Customer Summary Report

One query returning:
- customer_id, full name, city, country
- total orders
- total spend
- date of first order
- date of last order

---

## Problem 10: Find the Bug

What's wrong with this query?

```sql
SELECT status, COUNT(*)
FROM orders
WHERE COUNT(*) > 5
GROUP BY status;
```

Fix it.

---

## Reflection

Which problems required LEFT JOIN vs INNER JOIN? When did you need HAVING vs WHERE?

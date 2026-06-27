# Assessment 2: SQL Mastery

**Coverage:** Relational model, SQL fundamentals, advanced SQL, query optimization  
**Time limit:** 120 minutes  
**Pass score:** 80% (40/50 points)

**Setup:**
```bash
bash phase-01-foundations/scripts/setup_sqlite.sh
sqlite3 phase-01-foundations/datasets/de_phase1.db
```

---

## Part A: Conceptual (10 points)

### A1 (2 pts)
Explain the difference between PRIMARY KEY and FOREIGN KEY.

### A2 (2 pts)
What normal form is violated if `product_category` is stored in every `order_items` row? Why?

### A3 (2 pts)
When do you use WHERE vs HAVING?

### A4 (2 pts)
Explain LEFT JOIN vs INNER JOIN. When do you use LEFT JOIN + IS NULL?

### A5 (2 pts)
What is partition pruning and why does `WHERE YEAR(order_date) = 2024` often prevent it?

---

## Part B: SQL Coding — Fundamentals (15 points)

Use `de_phase1.db`.

### B1 (5 pts)
List customers who have **never placed an order**. Return `customer_id`, `first_name`, `last_name`.

### B2 (5 pts)
Total revenue by country (sum of quantity × unit_price for all order items, joined through orders to customers). Round to 2 decimals.

### B3 (5 pts)
Products ranked by total revenue. Show `product_name`, `category`, `total_revenue`, ordered descending.

---

## Part C: SQL Coding — Advanced (15 points)

### C1 (5 pts)
Each customer's **second order** by date. Return `customer_id`, `first_name`, `order_id`, `order_date`. Use window functions.

### C2 (5 pts)
Running total of daily revenue for delivered orders in 2024 (one row per day with cumulative sum).

### C3 (5 pts)
Categories where total revenue exceeds the overall average category revenue.

---

## Part D: Optimization (10 points)

### D1 (3 pts)
This query is slow on a 100M row partitioned table:

```sql
SELECT * FROM events WHERE DATE(event_timestamp) = '2024-06-15';
```

Rewrite for partition pruning.

### D2 (3 pts)
Why is `SELECT *` expensive in columnar warehouses?

### D3 (4 pts)
Given frequent query:

```sql
SELECT * FROM orders WHERE customer_id = ? AND status = 'delivered';
```

Design an index. Explain leftmost prefix if you use composite index.

---

## Scoring

| Section | Points |
|---------|--------|
| A: Conceptual | 10 |
| B: Fundamentals | 15 |
| C: Advanced | 15 |
| D: Optimization | 10 |
| **Total** | **50** |

**Pass:** 40+ points

→ [Solutions](./solutions/assessment-2-solutions.md)

---

## Interview Simulation (Bonus — Optional)

Complete B1–C3 in **60 minutes** with no notes. That's FAANG SQL round pace.

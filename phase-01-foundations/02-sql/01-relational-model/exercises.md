# Relational Model — Exercises

Use the practice database:

```bash
bash phase-01-foundations/scripts/setup_sqlite.sh
sqlite3 phase-01-foundations/datasets/de_phase1.db
```

---

## Problem 1: Explore the Schema

1. List all tables
2. Describe each table's columns and types
3. Identify primary keys and foreign keys

```sql
.tables
.schema customers
.schema orders
```

---

## Problem 2: Identify Normalization Issues

Given this denormalized table:

```
order_denorm(order_id, order_date, customer_name, customer_city, product_name, qty, unit_price)
```

1. What normal form does it violate?
2. Design normalized tables (3NF)
3. Write CREATE TABLE statements

---

## Problem 3: Design a Schema

Design tables for a **music streaming app**:

- Users can have many playlists
- Playlists contain many songs
- Songs can appear in many playlists
- Track listen events (user, song, timestamp, duration_seconds)

Draw entities, relationships, and write CREATE TABLE with PKs/FKs.

---

## Problem 4: Add Constraints

Write CREATE TABLE for `employees`:

- `employee_id` — PK
- `email` — unique, not null
- `salary` — must be > 0
- `department_id` — FK to departments
- `hire_date` — default to today

---

## Problem 5: Index Strategy

For the ecommerce schema (`customers`, `orders`, `order_items`, `products`):

1. Which indexes already exist? (check `.schema`)
2. What additional index would help: "Find all orders for a customer sorted by date"?
3. Would you index `orders.status`? Why or why not?

---

## Problem 6: NULL Handling

Given:

```sql
INSERT INTO customers VALUES (99, 'Test', 'User', 'test@x.com', NULL, 'USA', '2024-01-01');
```

Write queries to:
1. Find customers with no city
2. Count customers with vs without city
3. Replace NULL city with 'Unknown' in a SELECT (don't update table)

---

## Problem 7: Referential Integrity

What happens if you run:

```sql
INSERT INTO orders (order_id, customer_id, order_date, status)
VALUES (999, 9999, '2024-06-01', 'pending');
```

Try it. Explain the result.

---

## Problem 8: Surrogate vs Natural Key

Should `email` be the primary key of `customers`? List 3 reasons for and 3 against.

---

## Reflection

Why do data warehouses often *denormalize* after starting normalized in source systems?

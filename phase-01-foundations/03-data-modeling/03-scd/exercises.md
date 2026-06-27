# SCD — Exercises

---

## Problem 1: Pick the SCD Type

For each attribute change, recommend Type 1, 2, or 3:

1. Customer corrects typo in name ("Jhon" → "John")
2. Customer relocates from NYC to LA
3. Product price increases from $10 to $12
4. Employee transfers to new department (historical headcount reporting needed)
5. User's `original_signup_date`
6. Product category reclassified

---

## Problem 2: SCD Type 2 Walkthrough

`dim_customer` (SCD2):

| customer_key | customer_id | city | effective_date | expiry_date | is_current |
|--------------|-------------|------|----------------|-------------|------------|
| 1 | 100 | NYC | 2023-01-01 | 9999-12-31 | true |

Customer 100 moves to Chicago on 2024-03-15.

1. Show the table after ETL
2. A fact row has `customer_key=1`, `order_date=2023-06-01`. What city shows?
3. A new order on 2024-04-01 — which `customer_key` should the fact reference?

---

## Problem 3: Design SCD2 Columns

Design `dim_product` with SCD Type 2 for: `product_name`, `category`, `unit_price`.

Which attribute changes should trigger Type 2 vs Type 1? (Business judgment)

---

## Problem 4: Detect Changes

Source row: `{customer_id: 100, city: "Chicago", segment: "Premium"}`
Current dim row: `{customer_key: 1, customer_id: 100, city: "NYC", segment: "Premium", is_current: true}`

Write pseudocode: what happens on ETL run?

---

## Problem 5: Point-in-Time Query

Facts:

| order_id | customer_key | order_date |
|----------|--------------|------------|
| 501 | 1 | 2023-08-01 |
| 502 | 2 | 2024-04-01 |

Dim (after Problem 2):

| customer_key | customer_id | city | effective_date | expiry_date |
|--------------|-------------|------|----------------|-------------|
| 1 | 100 | NYC | 2023-01-01 | 2024-03-14 |
| 2 | 100 | Chicago | 2024-03-15 | 9999-12-31 |

Write SQL returning order_id, order_date, city for each order.

---

## Problem 6: Type 1 vs Type 2 Impact

Explain what happens to a dashboard showing "orders by customer city" if customer 100's city is updated Type 1 vs Type 2.

---

## Problem 7: Multiple Changes Same Day

Customer 100 moves NYC → LA on Monday, then LA → SF on Monday (same day, two updates).

How should SCD2 handle this? How many rows?

---

## Problem 8: ETL Bug Hunt

An engineer joins facts to dim using `customer_id` instead of `customer_key`:

```sql
FROM fct_orders f
JOIN dim_customer d ON f.customer_id = d.customer_id
WHERE d.is_current = true
```

What's wrong? What incorrect results occur?

---

## Reflection

Why is SCD Type 2 essential for accurate year-over-year geographic sales reports?

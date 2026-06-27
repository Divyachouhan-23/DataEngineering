# Dimensional Modeling — Exercises

---

## Problem 1: Fact or Dimension?

Classify each as fact measure, dimension attribute, or degenerate dimension:

1. `product_category`
2. `order_id`
3. `sale_amount`
4. `customer_city`
5. `quantity_sold`
6. `margin_percentage`
7. `transaction_timestamp`

---

## Problem 2: Declare the Grain

State the grain for each fact table:

1. `fct_web_clicks` — one row per click
2. `fct_daily_inventory` — stock level per product per warehouse per day
3. `fct_subscription_events` — signup, upgrade, downgrade, cancel events
4. `fct_order_fulfillment` — tracks order through ordered → shipped → delivered

Identify fact type (transaction, periodic snapshot, accumulating snapshot).

---

## Problem 3: Design a Star Schema

**Business:** SaaS company selling subscriptions.

Track: monthly recurring revenue (MRR), new subscriptions, cancellations, plan changes.

Design:
- At least 3 dimension tables
- 1 fact table
- State grain explicitly

---

## Problem 4: Star vs Snowflake

Given `dim_product(product_key, product_name, category_name, department_name)`:

1. Draw star schema version
2. Draw snowflake version (category → department normalized)
3. Write the same query ("revenue by department") for both — which needs more joins?

---

## Problem 5: Additive or Not?

Classify and explain correct aggregation:

1. `revenue` — SUM across products?
2. `account_balance` — SUM across customers for one day?
3. `conversion_rate` — SUM across campaigns?
4. `units_sold` — SUM across stores?

---

## Problem 6: E-commerce Star Schema

Using the Phase 1 ecommerce OLTP schema as source, design a **star schema** for sales analytics:

- `fct_order_items` (fact)
- `dim_customer`, `dim_product`, `dim_date` (dimensions)

List columns for each table with PKs/FKs.

---

## Problem 7: Role-Playing Dimensions

An order has: `order_date`, `ship_date`, `delivery_date`.

How do you model `dim_date` three times in `fct_orders`? Write the fact table columns.

---

## Problem 8: Conformed Dimensions

You have `fct_sales` and `fct_returns`. Both need product and customer context.

Explain conformed dimensions and why returning `product_key = 42` means the same product in both facts.

---

## Problem 9: Bad Star Schema

What's wrong with this design?

```
fct_everything (
    date, customer_name, customer_email, product_name,
    category, country, quantity, price, order_id
)
```

List 4 problems and redesign.

---

## Reflection

Why don't we put customer_name directly in the fact table at FAANG scale?

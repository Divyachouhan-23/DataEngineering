# Conceptual & Logical Modeling — Exercises

Use pen and paper or [dbdiagram.io](https://dbdiagram.io) / draw.io for diagrams.

---

## Problem 1: Identify Entities

For a **hospital management system**, list at least 6 entities and their key attributes.

Requirements: patients have appointments with doctors; doctors belong to departments; appointments generate bills with line items.

---

## Problem 2: Cardinality

For each pair, state cardinality (1:1, 1:N, N:M) and justify:

1. User — UserProfile
2. Author — Book
3. Student — Course
4. Order — Product
5. Employee — Department

---

## Problem 3: Draw an ER Diagram

Model **Uber rides**:

- Riders request rides
- Drivers accept rides
- Each ride has pickup/dropoff, fare, status
- Drivers have vehicles
- Riders can save payment methods

Include entities, relationships, cardinalities, primary keys.

---

## Problem 4: Find the Grain

State the grain (one row = ?) for each:

1. `click_events` — web analytics
2. `daily_revenue_summary` — finance dashboard
3. `inventory_snapshot` — warehouse stock at end of day
4. `customer_dim` — analytics dimension table

---

## Problem 5: Fix the Bad Model

This model stores everything in one table:

```
ride(ride_id, rider_name, rider_email, driver_name, driver_phone,
     vehicle_make, vehicle_model, pickup_lat, pickup_lng, fare, status)
```

1. List 5 problems
2. Redesign into normalized logical model (3NF minimum)

---

## Problem 6: Junction Table Design

Model **Netflix**:

- Users watch titles
- Titles belong to genres (many genres per title)
- Users can rate titles (one rating per user per title)
- Watch history: multiple watch events per user per title

Design entities and junction tables.

---

## Problem 7: Business to Model

**Requirement:** "Marketing wants to analyze email campaign performance — open rate, click rate, conversion to purchase by campaign and customer segment."

Identify:
1. Entities
2. Facts vs attributes
3. Grain of the main analytics table

---

## Problem 8: Attribute Classification

Classify each as simple, composite, derived, or multi-valued:

1. `full_address` (street, city, zip combined)
2. `order_total` (sum of line items)
3. `phone_numbers` (home, mobile, work)
4. `product_price`
5. `age` (computed from birth_date)

---

## Reflection

Why is documenting grain as important as drawing boxes and lines?

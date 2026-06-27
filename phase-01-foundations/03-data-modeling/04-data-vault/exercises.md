# Data Vault — Exercises

---

## Problem 1: Hub, Link, or Satellite?

Classify where each belongs:

1. `customer_id` (business key from CRM)
2. Relationship between Customer and Order
3. Customer's email, city, segment
4. `product_id` from inventory system
5. Order-to-Product line item relationship
6. Product name and category

---

## Problem 2: Design Raw Vault

For e-commerce (customers, orders, products, order_items), design:

- Hub tables (name + business keys)
- Link tables
- At least 2 satellite tables

---

## Problem 3: Hash Key Purpose

Why use hash keys instead of auto-increment integers for hub primary keys in Data Vault? List 3 reasons.

---

## Problem 4: Change in Satellite

`hub_customer` has customer_id=100.

`sat_customer_details` current row:
`{customer_hk: abc, load_date: T1, city: NYC, email: a@b.com}`

Source now sends: `{customer_id: 100, city: Chicago, email: a@b.com}`

What happens in the satellite? Does the hub change?

---

## Problem 5: Multi-Source Integration

Customer exists in CRM (id=100) and Marketing tool (id=C-100) — same person, different keys.

How does Data Vault handle this vs Kimball star schema?

---

## Problem 6: Query Complexity

Write a conceptual query path to get "customer name and order total" from Raw Vault (hubs + links + sats). How many joins vs a star schema?

---

## Problem 7: Vault to Star

Explain how `dim_customer` and `fct_orders` in a Kimball mart would be **derived from** Raw Vault tables.

---

## Problem 8: When Not to Use Vault

Your startup has one PostgreSQL source and needs a revenue dashboard in 2 weeks. Data Vault or Kimball? Justify.

---

## Reflection

Why do enterprises build stars *on top of* vault instead of querying vault directly?

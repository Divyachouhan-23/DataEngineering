# Dimensional Modeling — Solutions

---

## Problem 1: Classification

| Item | Classification |
|------|----------------|
| product_category | Dimension attribute (dim_product) |
| order_id | Degenerate dimension (in fact) |
| sale_amount | Fact measure (additive) |
| customer_city | Dimension attribute (dim_customer) |
| quantity_sold | Fact measure (additive) |
| margin_percentage | Non-additive fact (ratio) |
| transaction_timestamp | Dimension key (date_key) or degenerate timestamp |

---

## Problem 2: Grain & Fact Types

| Fact Table | Grain | Type |
|------------|-------|------|
| fct_web_clicks | One row per click | Transaction |
| fct_daily_inventory | One row per product × warehouse × day | Periodic snapshot |
| fct_subscription_events | One row per subscription event | Transaction |
| fct_order_fulfillment | One row per order (updated through lifecycle) | Accumulating snapshot |

---

## Problem 3: SaaS Star Schema

```sql
dim_customer (customer_key PK, customer_id, company_name, segment, country, ...)
dim_plan (plan_key PK, plan_name, tier, monthly_price, ...)
dim_date (date_key PK, date, month, quarter, year, ...)

fct_subscription_daily (
    date_key FK,
    customer_key FK,
    plan_key FK,
    mrr_amount,           -- semi-additive measure
    is_active_flag,
    is_new_sub_flag,
    is_churn_flag
)
-- Grain: one row per customer per plan per day
```

---

## Problem 4: Star vs Snowflake

**Star:** `fct → dim_product` (category_name, department_name inline)

**Snowflake:** `fct → dim_product → dim_category → dim_department`

```sql
-- Star: 2 joins
SELECT d.department_name, SUM(f.revenue)
FROM fct_sales f
JOIN dim_product p ON f.product_key = p.product_key
-- department_name already in dim_product
GROUP BY 1;

-- Snowflake: 3 joins
FROM fct_sales f
JOIN dim_product p ON ...
JOIN dim_category c ON p.category_key = c.category_key
JOIN dim_department d ON c.department_key = d.department_key
```

Star wins for simplicity and performance.

---

## Problem 5: Additivity

| Measure | Type | Correct Aggregation |
|---------|------|---------------------|
| revenue | Additive | SUM across all dims ✓ |
| account_balance | Semi-additive | SUM across customers, NOT across dates |
| conversion_rate | Non-additive | `SUM(conversions)/SUM(clicks)`, not SUM(rate) |
| units_sold | Additive | SUM across stores ✓ |

---

## Problem 6: E-commerce Star Schema

```sql
dim_date (
    date_key INT PK,   -- YYYYMMDD
    full_date DATE, day_of_week, month, quarter, year, is_weekend
)

dim_customer (
    customer_key INT PK,
    customer_id INT,
    first_name, last_name, email, city, country, segment
)

dim_product (
    product_key INT PK,
    product_id INT,
    product_name, category, unit_price
)

fct_order_items (
    order_item_key INT PK,
    order_id INT,              -- degenerate
    date_key INT FK,
    customer_key INT FK,
    product_key INT FK,
    quantity INT,
    unit_price DECIMAL,
    discount_amount DECIMAL,
    line_total DECIMAL
)
-- Grain: one row per product per order
```

ETL loads from OLTP `customers`, `orders`, `order_items`, `products`.

---

## Problem 7: Role-Playing Dimensions

```sql
fct_orders (
    order_key,
    order_date_key    INT FK REFERENCES dim_date(date_key),
    ship_date_key     INT FK REFERENCES dim_date(date_key),
    delivery_date_key INT FK REFERENCES dim_date(date_key),
    customer_key INT FK,
    ...
)
```

Same physical `dim_date` table, three FK roles. Queries join `dim_date` three times with aliases:

```sql
FROM fct_orders f
JOIN dim_date d_order ON f.order_date_key = d_order.date_key
JOIN dim_date d_ship ON f.ship_date_key = d_ship.date_key
```

---

## Problem 8: Conformed Dimensions

`dim_product` is built once, shared by sales and returns facts. `product_key = 42` always refers to the same surrogate — ensures "Product X revenue minus Product X returns" joins correctly.

Without conformance, separate product tables may use different keys for the same product.

---

## Problem 9: Bad Design Fix

**Problems:**
1. No surrogate keys — SCD and history impossible
2. Massive redundancy — customer name repeated per line item
3. No separation of facts and dimensions — hard to filter/group consistently
4. Can't handle product or customer attribute changes over time

**Redesign:** Separate `dim_customer`, `dim_product`, `dim_date`, `fct_order_items` with surrogate keys (see Problem 6).

---

## Why Not customer_name in Fact?

1. **Storage** — name repeated billions of times vs once in dim
2. **Updates** — customer renames require updating every fact row vs one dim row
3. **SCD** — history tracking needs dimension table patterns
4. **Consistency** — one source of truth for customer attributes

At FAANG scale (billions of fact rows), denormalizing names into facts is expensive and unmaintainable.

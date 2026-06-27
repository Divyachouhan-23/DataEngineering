# Dimensional Modeling (Kimball) — Theory

Kimball dimensional modeling is the dominant approach for analytics warehouses at most tech companies. Star schemas power the dashboards your stakeholders use daily.

---

## 1. Why Dimensional Modeling?

OLTP (3NF) models optimize writes. Analytics queries scan millions of rows with aggregations and joins — normalized schemas require 10+ joins.

**Dimensional models denormalize for read speed:**
- **Fact tables** — measurements (metrics)
- **Dimension tables** — context (who, what, where, when)

---

## 2. Fact Tables

Contain **numeric measures** and **foreign keys to dimensions**.

```sql
CREATE TABLE fct_orders (
    order_id        BIGINT,       -- degenerate dimension
    order_date_key  INT,          -- FK → dim_date
    customer_key    INT,          -- FK → dim_customer
    product_key     INT,          -- FK → dim_product
    quantity        INT,          -- measure
    unit_price      DECIMAL,      -- measure
    discount_amount DECIMAL,      -- measure
    line_total      DECIMAL       -- measure (additive)
);
```

### Fact Table Types

| Type | Description | Example |
|------|-------------|---------|
| **Transaction** | One row per event | Order line item |
| **Periodic snapshot** | One row per period | Daily account balance |
| **Accumulating snapshot** | One row per lifecycle, updated | Order fulfillment milestones |
| **Factless** | No measures, only keys | Event attendance (who attended what) |

### Grain (Again — It's Critical)

`fct_orders` grain: **one row per product per order**

Every measure must be meaningful at this grain. Don't store order-level shipping cost on every line item without allocation logic.

---

## 3. Dimension Tables

Provide descriptive context. Wide, denormalized, human-readable.

```sql
CREATE TABLE dim_customer (
    customer_key    INT PRIMARY KEY,  -- surrogate key
    customer_id     INT,              -- natural/business key
    first_name      TEXT,
    last_name       TEXT,
    email           TEXT,
    city            TEXT,
    country         TEXT,
    segment         TEXT,
    effective_date  DATE,
    expiry_date     DATE,
    is_current      BOOLEAN
);
```

### Role-Playing Dimensions

`dim_date` can play multiple roles: order_date, ship_date, payment_date — use views or aliases.

### Degenerate Dimensions

Dimension attributes stored in fact table when no separate dim needed: `order_id`, `invoice_number`.

---

## 4. Star Schema vs Snowflake Schema

### Star Schema

Facts in center, dimensions directly connected — **denormalized dimensions**.

```
        dim_product
              |
dim_customer — fct_orders — dim_date
              |
        dim_store
```

**Pros:** Fewer joins, simpler queries, faster (most common in FAANG warehouses)

### Snowflake Schema

Dimensions normalized into sub-dimensions.

```
dim_product → dim_category → dim_department
```

**Pros:** Less storage redundancy
**Cons:** More joins, harder for business users

**Industry default:** Star schema unless dimension is huge and repetitive.

---

## 5. Additive, Semi-Additive, Non-Additive Measures

| Type | Example | Aggregation |
|------|---------|-------------|
| **Additive** | revenue, quantity | SUM across all dimensions |
| **Semi-additive** | account balance, inventory | SUM across some dims, not time |
| **Non-additive** | ratio, percentage | Don't SUM — recalculate from components |

```sql
-- Wrong: SUM(margin_pct)
-- Right: SUM(revenue - cost) / SUM(revenue)
```

---

## 6. Conformed Dimensions

Same dimension used across multiple fact tables — enables consistent reporting.

`dim_date`, `dim_customer`, `dim_product` shared by `fct_orders`, `fct_returns`, `fct_clicks`.

---

## 7. Designing a Star Schema — Process

1. Choose business process (sales, subscriptions, events)
2. Declare grain
3. Identify dimensions (who, what, where, when, why, how)
4. Identify facts (measures)
5. Validate with sample queries stakeholders will run

---

## Key Takeaways

1. Facts = numbers; dimensions = descriptions.
2. Star schema is the default — optimize for query simplicity.
3. Grain is defined at the fact table level.
4. Know additive vs semi-additive vs non-additive — prevents bad aggregations.

**Next:** [exercises.md](./exercises.md)

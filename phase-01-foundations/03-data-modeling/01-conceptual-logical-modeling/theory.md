# Conceptual & Logical Modeling — Theory

Before writing SQL or building pipelines, you model **what** the data represents. Bad modeling causes bad pipelines — no amount of Spark tuning fixes the wrong grain.

---

## 1. Three Levels of Data Modeling

| Level | Audience | Output | Example |
|-------|----------|--------|---------|
| **Conceptual** | Business stakeholders | Entity-relationship diagram (ERD) | "Customers place Orders" |
| **Logical** | Data architects | Detailed ERD with attributes, keys | `Customer(customer_id, name, email)` |
| **Physical** | Engineers | DDL, partitions, indexes | `CREATE TABLE customers (...)` |

Data engineers move between logical and physical. You must understand conceptual to ask the right questions.

---

## 2. Entities, Attributes, Relationships

### Entity

A "thing" worth tracking: Customer, Order, Product, Event.

### Attribute

Property of an entity: `Customer.email`, `Order.order_date`.

| Type | Example |
|------|---------|
| **Simple** | age, price |
| **Composite** | full_name (first + last) — split in logical model |
| **Derived** | line_total = qty × price — often computed, not stored |
| **Multi-valued** | phone_numbers — separate table |

### Relationship

| Cardinality | Notation | Example |
|---------------|----------|---------|
| One-to-One | 1:1 | User ↔ Profile |
| One-to-Many | 1:N | Customer → Orders |
| Many-to-Many | N:M | Students ↔ Courses (via Enrollment) |

---

## 3. ER Diagram Notation (Crow's Foot)

```
Customer ||--o{ Order : places
Order ||--|{ OrderItem : contains
Product ||--o{ OrderItem : "ordered in"
```

- `||` = exactly one
- `o{` = zero or many
- `|{` = one or many

---

## 4. Identifying Entities — DE Framework

Ask these questions:

1. **What business process am I modeling?** (orders, clicks, subscriptions)
2. **What is the grain?** (one row = one what?)
3. **What are the nouns?** (entities)
4. **What are the verbs?** (relationships)
5. **What changes over time?** (SCD candidates — next module)

### Example: E-commerce

**Entities:** Customer, Order, Product, OrderItem (junction), Payment, Shipment

**Grain decisions:**
- OrderItem: one row per product per order ✓
- Order: one row per checkout ✓
- Don't mix Order and OrderItem in one table ✗

---

## 5. Logical Model Best Practices

1. **Name clearly** — `customer_id` not `cid`
2. **Single meaning per entity** — don't combine Customer and Supplier unless truly shared
3. **Resolve N:M with junction tables** — `order_items`, `playlist_songs`
4. **Document grain** — "one row per user per day" written in model docs
5. **Separate transactional from reference data** — facts vs dimensions (preview of Kimball)

---

## 6. From Business Requirements to Model

**Requirement:** "Track daily active users and their session counts for product analytics."

**Entities:**
- User (dimension)
- Session (fact-ish event)
- DailyUserMetric (aggregated fact at user-day grain)

**Grain:** `daily_user_metrics` → one row per user per calendar day

---

## 7. Common Modeling Mistakes

| Mistake | Problem | Fix |
|---------|---------|-----|
| Multivalued attribute in one column | `tags: "a,b,c"` | Junction table or array (with care) |
| Wrong grain | Revenue at order level but storing product details | Separate fact at line-item grain |
| Missing junction table | N:M modeled as 1:N | Add associative entity |
| Overloaded table | One table for all event types | Separate facts or event_type column with clear grain |

---

## Key Takeaways

1. Model the business first — technology second.
2. Grain is the most important decision — get it wrong, everything breaks.
3. N:M relationships always need a junction/bridge table.
4. Conceptual → Logical → Physical is a progression, not a one-shot.

**Next:** [exercises.md](./exercises.md)

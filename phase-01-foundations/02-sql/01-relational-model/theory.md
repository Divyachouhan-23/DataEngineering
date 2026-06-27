# Relational Model — Theory

SQL is the language of data engineering. Before writing queries, understand the **relational model** — the foundation every warehouse, database, and interview question builds on.

---

## 1. Core Concepts

| Term | Definition |
|------|------------|
| **Relation (Table)** | Two-dimensional data structure with rows and columns |
| **Tuple (Row)** | Single record |
| **Attribute (Column)** | Named field with a type |
| **Schema** | Structure definition (column names, types, constraints) |
| **Domain** | Set of valid values for an attribute |

---

## 2. Keys

### Primary Key (PK)

Uniquely identifies each row. Cannot be NULL.

```sql
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    email       TEXT NOT NULL
);
```

### Foreign Key (FK)

Links to primary key in another table — enforces referential integrity.

```sql
CREATE TABLE orders (
    order_id    INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id)
);
```

**DE impact:** Broken FKs = orphan records = failed joins in analytics.

### Natural vs Surrogate Keys

| Type | Example | When to Use |
|------|---------|-------------|
| **Natural** | email, SSN | Rarely as PK — can change |
| **Surrogate** | auto-increment ID, UUID | Preferred — stable, simple |

In warehouses, surrogate keys (especially integers) dominate for performance.

### Composite Key

Primary key spanning multiple columns:

```sql
PRIMARY KEY (order_id, product_id)  -- line item uniqueness
```

---

## 3. Constraints

```sql
CREATE TABLE products (
    product_id   INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    unit_price   REAL CHECK (unit_price > 0),
    category     TEXT UNIQUE
);
```

| Constraint | Purpose |
|------------|---------|
| `NOT NULL` | Required field |
| `UNIQUE` | No duplicates |
| `CHECK` | Custom validation |
| `DEFAULT` | Value if not provided |
| `REFERENCES` | Foreign key |

---

## 4. Indexes

Speed up reads, slow down writes.

```sql
CREATE INDEX idx_orders_date ON orders(order_date);
CREATE INDEX idx_orders_customer ON orders(customer_id);
```

**When to index:**
- Columns in `WHERE`, `JOIN`, `ORDER BY`
- Foreign keys (almost always)

**When NOT to index:**
- Small tables
- Columns with low cardinality (e.g. boolean)
- Tables with heavy write load and rare reads

---

## 5. Normalization

Organizing data to reduce redundancy.

### First Normal Form (1NF)

- Atomic values (no lists in cells)
- Each row unique

❌ `tags: "python,sql,spark"` → ✅ separate row or junction table

### Second Normal Form (2NF)

- 1NF + no partial dependency on composite key
- All non-key columns depend on the *whole* PK

### Third Normal Form (3NF)

- 2NF + no transitive dependency
- Non-key columns depend only on PK, not other non-key columns

❌ `orders(customer_id, customer_city)` where city depends on customer, not order

**DE trade-off:** OLTP systems normalize (3NF). Warehouses denormalize (star schema) for query speed. You'll learn both.

---

## 6. Entity-Relationship (ER) Basics

```
[Customer] 1 --- * [Order] * --- * [Product]
                  via [OrderItem]
```

- **1:1** — One customer, one profile
- **1:N** — One customer, many orders
- **N:M** — Many products in many orders (via junction table)

---

## 7. NULL Semantics

`NULL` = unknown/missing, not zero or empty string.

```sql
WHERE column IS NULL      -- correct
WHERE column = NULL       -- WRONG — always unknown
```

Three-valued logic: TRUE, FALSE, UNKNOWN (NULL comparisons).

---

## Key Takeaways

1. Primary keys identify rows; foreign keys maintain relationships.
2. Normalization reduces redundancy in transactional systems.
3. Indexes speed queries but cost write performance.
4. NULL is not a value — use `IS NULL` / `IS NOT NULL`.

**Setup:** Run `bash phase-01-foundations/scripts/setup_sqlite.sh` before exercises.

**Next:** [exercises.md](./exercises.md)

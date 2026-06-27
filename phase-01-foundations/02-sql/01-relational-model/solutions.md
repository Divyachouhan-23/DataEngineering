# Relational Model — Solutions

---

## Problem 1: Schema Exploration

```sql
.tables
-- customers  order_items  orders  products

.schema customers
-- customer_id PK, email UNIQUE

.schema orders
-- customer_id REFERENCES customers(customer_id)
```

**Relationships:**
- `customers` 1 → N `orders`
- `orders` 1 → N `order_items`
- `products` 1 → N `order_items`

---

## Problem 2: Normalization

**Violates:** 2NF and 3NF — customer attributes depend on customer_id, product attributes on product_id, not the full composite key.

**Normalized design:**

```sql
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    customer_name TEXT NOT NULL,
    customer_city TEXT
);

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    unit_price REAL NOT NULL
);

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    order_date DATE NOT NULL
);

CREATE TABLE order_items (
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    quantity INTEGER NOT NULL,
    unit_price REAL NOT NULL,
    PRIMARY KEY (order_id, product_id)
);
```

---

## Problem 3: Music Streaming Schema

```sql
CREATE TABLE users (
    user_id INTEGER PRIMARY KEY,
    username TEXT UNIQUE NOT NULL,
    signup_date DATE NOT NULL
);

CREATE TABLE songs (
    song_id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    artist TEXT NOT NULL,
    duration_seconds INTEGER NOT NULL
);

CREATE TABLE playlists (
    playlist_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    name TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL
);

CREATE TABLE playlist_songs (
    playlist_id INTEGER NOT NULL REFERENCES playlists(playlist_id),
    song_id INTEGER NOT NULL REFERENCES songs(song_id),
    added_at TIMESTAMP NOT NULL,
    PRIMARY KEY (playlist_id, song_id)
);

CREATE TABLE listen_events (
    event_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    song_id INTEGER NOT NULL REFERENCES songs(song_id),
    listened_at TIMESTAMP NOT NULL,
    duration_seconds INTEGER NOT NULL
);

CREATE INDEX idx_listen_user_time ON listen_events(user_id, listened_at);
```

N:M between playlists and songs resolved via `playlist_songs` junction table.

---

## Problem 4: Constraints

```sql
CREATE TABLE departments (
    department_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL
);

CREATE TABLE employees (
    employee_id   INTEGER PRIMARY KEY,
    email         TEXT NOT NULL UNIQUE,
    salary        REAL NOT NULL CHECK (salary > 0),
    department_id INTEGER NOT NULL REFERENCES departments(department_id),
    hire_date     DATE NOT NULL DEFAULT (date('now'))
);
```

---

## Problem 5: Index Strategy

**Existing indexes:** `idx_orders_customer`, `idx_orders_date`, `idx_order_items_order`, `idx_order_items_product`

**For customer orders by date:** Composite index is ideal:

```sql
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);
```

Existing separate indexes help, but composite avoids sort step.

**Index on `status`?** Probably not — low cardinality (4 values), unless almost all queries filter by status AND table is huge. Measure with EXPLAIN first.

---

## Problem 6: NULL Handling

```sql
SELECT * FROM customers WHERE city IS NULL;

SELECT
    SUM(CASE WHEN city IS NULL THEN 1 ELSE 0 END) AS missing_city,
    SUM(CASE WHEN city IS NOT NULL THEN 1 ELSE 0 END) AS has_city
FROM customers;

SELECT customer_id, COALESCE(city, 'Unknown') AS city FROM customers;
```

---

## Problem 7: Referential Integrity

```sql
INSERT INTO orders (order_id, customer_id, order_date, status)
VALUES (999, 9999, '2024-06-01', 'pending');
-- ERROR: FOREIGN KEY constraint failed
```

SQLite rejects the insert because `customer_id = 9999` doesn't exist in `customers`. This protects join integrity downstream.

---

## Problem 8: Email as PK

**For:**
- Naturally unique identifier
- No extra surrogate column needed
- Human-readable joins/debugging

**Against:**
- Emails change (marriage, company change) — updating PK cascades everywhere
- Performance: string PKs slower than integer PKs for joins/indexes
- Privacy: PK exposed in logs/URLs
- Length: indexes on long strings use more memory

**Verdict:** Use surrogate `customer_id` as PK; keep `email` as UNIQUE constraint.

---

## Why Warehouses Denormalize

Source OLTP systems normalize for write efficiency and integrity. Analytics queries join 10+ tables repeatedly — denormalized star schemas (Phase 1.3) pre-join dimensions to facts for read speed. ETL transforms 3NF → denormalized on load.

# Data Vault Modeling — Theory

Data Vault is an enterprise modeling approach used at large organizations (and FAANG-adjacent companies) for **auditable, scalable, source-agnostic** data warehouses. You should understand it even if Kimball is your daily tool.

---

## 1. Why Data Vault Exists

Kimball star schemas are great for analytics but struggle when:

- Integrating 50+ source systems with overlapping entities
- Need full audit trail of every change
- Agile development — new sources added constantly
- Parallel ETL loading without dependencies

Data Vault separates **business keys**, **relationships**, and **descriptive data** into distinct layer types.

---

## 2. Three Core Components

### Hub — Business Entity

Stores the **unique business key** of a core entity. One hub per entity.

```sql
CREATE TABLE hub_customer (
    customer_hk     BINARY(32) PRIMARY KEY,  -- hash key
    customer_id     INT NOT NULL,
    load_date       TIMESTAMP NOT NULL,
    record_source   VARCHAR(100) NOT NULL,
    UNIQUE (customer_id, record_source)
);
```

- **Hash key (HK):** MD5/SHA of business key — surrogate for joins
- **Business key:** Natural identifier from source
- **Load metadata:** When and from where

### Link — Relationship

Connects two or more hubs (many-to-many relationships).

```sql
CREATE TABLE link_customer_order (
    customer_order_hk  BINARY(32) PRIMARY KEY,
    customer_hk        BINARY(32) REFERENCES hub_customer,
    order_hk           BINARY(32) REFERENCES hub_order,
    load_date          TIMESTAMP,
    record_source      VARCHAR(100)
);
```

### Satellite — Descriptive Attributes

Stores descriptive data and **history** for a hub or link.

```sql
CREATE TABLE sat_customer_details (
    customer_hk     BINARY(32),
    load_date       TIMESTAMP,
    hash_diff       BINARY(32),      -- detect changes
    end_date        TIMESTAMP,       -- NULL = current
    first_name      VARCHAR,
    last_name       VARCHAR,
    city            VARCHAR,
    email           VARCHAR,
    PRIMARY KEY (customer_hk, load_date)
);
```

New row inserted when attributes change — similar to SCD Type 2 but standardized.

---

## 3. Data Vault Architecture Layers

```
Sources → Raw Vault (hubs/links/sats) → Business Vault → Information Mart (star schema)
```

| Layer | Purpose |
|-------|---------|
| **Raw Vault** | Exact reflection of sources, auditable |
| **Business Vault** | Business rules applied, computed fields |
| **Information Mart** | Kimball star schemas for reporting (end user facing) |

**Key insight:** Data engineers often build Raw Vault; analysts consume Information Marts (stars).

---

## 4. Hash Keys

```python
import hashlib

def hub_hash_key(business_key: str, entity: str) -> bytes:
    raw = f"{entity}|{business_key}"
    return hashlib.md5(raw.encode()).hexdigest()
```

Consistent hashing enables parallel loading — same business key always produces same hash key across ETL runs.

---

## 5. Data Vault vs Kimball

| Aspect | Kimball (Star) | Data Vault |
|--------|----------------|------------|
| Target user | Analysts, BI tools | Enterprise integration |
| History | SCD in dimensions | Built into satellites |
| Agility | Redesign stars when sources change | Add new hub/sat without breaking existing |
| Complexity | Lower | Higher |
| Audit trail | Limited | Complete |
| Query simplicity | High (few joins) | Low in raw vault (many joins) |

**At FAANG:** Internal platforms may use vault-like patterns for ingestion layers; product analytics often still uses star schemas on top.

---

## 6. When to Use Data Vault

**Use when:**
- Many source systems, frequent additions
- Regulatory audit requirements
- Large enterprise EDW (EDW = Enterprise Data Warehouse)

**Don't use when:**
- Small team, few sources, simple analytics
- Need fast time-to-value for BI

---

## Key Takeaways

1. Hubs = entities, Links = relationships, Satellites = attributes + history.
2. Raw Vault is auditable but not query-friendly — marts sit on top.
3. Hash keys enable parallel, idempotent loads.
4. Know the terminology for enterprise interviews even if you build stars daily.

**Next:** [exercises.md](./exercises.md)

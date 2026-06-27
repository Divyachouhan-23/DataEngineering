# OLTP vs OLAP — Theory

Data engineers connect **transactional systems** (OLTP) to **analytical systems** (OLAP). Understanding both models is essential for designing pipelines and choosing the right storage.

---

## 1. Definitions

| | OLTP | OLAP |
|---|------|------|
| **Full name** | Online Transaction Processing | Online Analytical Processing |
| **Purpose** | Run the business | Analyze the business |
| **Examples** | App database, payment system, inventory | Data warehouse, BI dashboards |
| **Users** | Applications, customers | Analysts, data scientists, executives |
| **Query pattern** | Many short reads/writes | Few heavy scans/aggregations |

---

## 2. Characteristic Comparison

| Dimension | OLTP | OLAP |
|-----------|------|------|
| **Schema** | Normalized (3NF) | Denormalized (star/snowflake) |
| **Data freshness** | Real-time | Batch/delayed (minutes to hours) |
| **Row count per query** | Small (1–1000 rows) | Large (millions–billions) |
| **Writes** | Frequent INSERT/UPDATE/DELETE | Bulk loads, append-heavy |
| **Consistency** | Strong ACID required | Eventual consistency often OK |
| **Storage** | Row-oriented (PostgreSQL, MySQL) | Column-oriented (Snowflake, BigQuery, Redshift) |
| **Indexes** | Many, fine-grained | Partition/cluster keys |
| **Typical DB** | PostgreSQL, MySQL, DynamoDB | Snowflake, BigQuery, Redshift |

---

## 3. The Data Engineer's Role

```
OLTP (Source)  ──ETL/ELT──►  OLAP (Warehouse)  ──►  Dashboards/ML
   3NF schema                  Star schema
   row storage                 column storage
   real-time                   batch/streaming
```

You **extract** from OLTP, **transform** to analytical model, **load** into OLAP.

**Never run heavy analytics directly on OLTP** — you'll slow down production apps.

---

## 4. ETL vs ELT in Context

| Pattern | Flow | When |
|---------|------|------|
| **ETL** | Transform before load | Traditional, limited warehouse compute |
| **ELT** | Load raw, transform in warehouse | Modern cloud warehouses (dbt on Snowflake) |

Modern FAANG pattern: **ELT** — load raw/staging, transform with SQL/dbt in the warehouse.

---

## 5. Operational Data Store (ODS)

Middle layer between OLTP and OLAP:

- Near-real-time copy of source data
- lightly cleaned, still normalized
- Used when warehouse refresh is too slow for some use cases

```
OLTP → ODS → Warehouse (OLAP)
```

---

## 6. Choosing the Right System

| Requirement | Choose |
|-------------|--------|
| Process customer checkout | OLTP (PostgreSQL) |
| Daily revenue dashboard | OLAP (BigQuery) |
| Real-time fraud detection | Stream processing + OLTP/Redis |
| Historical trend analysis | OLAP |
| High-write event logging | OLTP or event store (Kafka) |

---

## 7. Common Mistakes

| Mistake | Consequence |
|---------|-------------|
| Analytics queries on production DB | App slowdown, outages |
| Star schema in OLTP app | Update anomalies, slow writes |
| Expecting real-time warehouse | Wrong architecture — need streaming layer |
| Copying OLTP schema 1:1 to warehouse | 15-table joins for simple reports |

---

## 8. HTAP (Hybrid — Awareness)

New systems (SingleStore, Snowflake Unistore) blur OLTP/OLAP. Good to know they exist; most FAANG teams still maintain separate OLTP and OLAP systems.

---

## Key Takeaways

1. OLTP = run business; OLAP = analyze business.
2. DE sits between them — transform normalized → dimensional.
3. Never run heavy analytics on production OLTP.
4. Modern pattern is ELT into cloud columnar warehouses.

**Next:** [exercises.md](./exercises.md)

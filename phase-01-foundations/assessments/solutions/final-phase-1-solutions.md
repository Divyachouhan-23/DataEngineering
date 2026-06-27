# Final Phase 1 Assessment — Solutions

## Q1 — Mini ETL + Analytics

### Python

```python
import csv
import re
import sqlite3
import sys
from datetime import datetime
from pathlib import Path

DATE_PATTERN = re.compile(r"^\d{4}-\d{2}-\d{2}$")


def is_valid_row(row: dict) -> bool:
    email = (row.get("customer_email") or "").strip()
    if not email or email == "INVALID":
        print(f"Skip: invalid email in row {row}", file=sys.stderr)
        return False
    try:
        price = float(row["price"])
        if price <= 0:
            raise ValueError
    except (ValueError, KeyError):
        print(f"Skip: invalid price in row {row}", file=sys.stderr)
        return False
    if not row.get("product_name", "").strip():
        print(f"Skip: missing product in row {row}", file=sys.stderr)
        return False
    if not DATE_PATTERN.match(row.get("order_date", "")):
        print(f"Skip: invalid date in row {row}", file=sys.stderr)
        return False
    return True


def load_staging(csv_path: str, db_path: str) -> int:
    valid_rows = []
    with open(csv_path, newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            if is_valid_row(row):
                valid_rows.append(row)

    conn = sqlite3.connect(db_path)
    conn.execute("""
        CREATE TABLE IF NOT EXISTS staging_orders (
            order_id INT, customer_email TEXT, product_name TEXT,
            qty INT, price REAL, order_date TEXT, status TEXT
        )
    """)
    conn.execute("DELETE FROM staging_orders")
    for r in valid_rows:
        conn.execute(
            "INSERT INTO staging_orders VALUES (?,?,?,?,?,?,?)",
            (r["order_id"], r["customer_email"], r["product_name"],
             r["qty"], r["price"], r["order_date"], r["status"]),
        )
    conn.commit()
    conn.close()
    return len(valid_rows)
```

Valid rows: 1, 2 (rows 3, 4, 5 fail — missing product, invalid email, bad date)

### SQL

```sql
SELECT customer_email,
       ROUND(SUM(qty * price), 2) AS total_revenue
FROM staging_orders
WHERE status = 'delivered'
GROUP BY customer_email
ORDER BY total_revenue DESC;
```

Results: alice@email.com → 59.98, bob@email.com → 89.99

---

## Q2 — Customer Rank + Percent

```sql
WITH customer_spend AS (
    SELECT c.customer_id,
           c.first_name || ' ' || c.last_name AS name,
           SUM(oi.quantity * oi.unit_price) AS total_spend
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'delivered'
    GROUP BY c.customer_id, c.first_name, c.last_name
),
totals AS (
    SELECT SUM(total_spend) AS company_total FROM customer_spend
)
SELECT cs.name,
       ROUND(cs.total_spend, 2) AS total_spend,
       RANK() OVER (ORDER BY cs.total_spend DESC) AS spend_rank,
       ROUND(100.0 * cs.total_spend / t.company_total, 2) AS pct_of_total
FROM customer_spend cs
CROSS JOIN totals t
ORDER BY spend_rank;
```

---

## Q3 — Streaming Platform Design

### 1. Source Systems
- OLTP: user accounts DB (PostgreSQL)
- Event stream: click/watch events (Kafka)
- Content metadata: CMS (titles, genres)

### 2. Pipeline Architecture
```
App → Kafka (events) → Flink/Spark Streaming → staging
App DB → CDC → Kafka → hourly ETL → warehouse
CMS → batch API → dim tables daily

Warehouse: Snowflake/BigQuery (OLAP)
Dashboard: Looker/Tableau
```

Batch for daily aggregates (DAU, cohort retention); streaming optional for near-real-time.

### 3. Star Schema

| Table | Grain |
|-------|-------|
| `fct_watch_events` | One row per watch session/event |
| `fct_daily_user` | One row per user per day (for DAU) |
| `dim_user` | One row per user (SCD2) |
| `dim_title` | One row per title |
| `dim_genre` | One row per genre |
| `dim_date` | Standard calendar |

**DAU:** `COUNT(DISTINCT user_key) FROM fct_daily_user WHERE is_active=true AND date_key=X`

**Watch hours by genre:** join `fct_watch_events` → `dim_title` → `dim_genre`, SUM(duration)

**Cohort retention:** `dim_user.signup_cohort` + `fct_daily_user` activity months later

### 4. SCD Decision
**dim_user country/plan with SCD Type 2** — retention and revenue by region require knowing user's country at time of activity, not current country.

---

## Q4 — user_metrics Problems

| # | Problem | Better Approach |
|---|---------|-----------------|
| 1 | **Wide denormalized** — mixing user attrs with daily metrics | Separate `dim_user` and `fct_daily_user` |
| 2 | **Updated daily in place** — loses history | Append-only facts; SCD2 for dims |
| 3 | **dau_flag on user row** — DAU is daily grain, not user grain | `fct_daily_user` one row per user per day |
| 4 | **total_watch_hours cumulative on dim** — not additive correctly | Sum from `fct_watch_events` at query time or daily fact |
| 5 | **favorite_genre as single column** — loses multi-genre viewing | Bridge table or aggregate from watch events |
| 6 | **Doesn't scale** — one row per user OK for 1M, not for daily snapshots of 100M users | Partitioned fact tables by date |

**Better:** `dim_user` (SCD2) + `fct_daily_user` (user × day) + `fct_watch_events` (event grain) + `dim_date` + `dim_genre`

---

## Q5 — CAP Theorem

CAP: In a partition (network failure), you choose **Consistency** (all nodes see same data) or **Availability** (every request gets a response), not both.

**DynamoDB** (AP): prioritizes availability + partition tolerance; eventual consistency — good for high-write session data.

**PostgreSQL** (CP): strong consistency via ACID transactions; may reject writes during partition — good for financial/order data requiring accuracy.

---

## Q6 — Kafka Debugging Checklist

1. `nslookup kafka-broker.internal` — DNS resolves?
2. `nc -zv kafka-broker.internal 9092` — port open?
3. Check security group / firewall rules for 9092
4. Verify `bootstrap.servers` config in Airflow connection
5. Check Kafka broker health / logs — cluster up?
6. SSL/SASL credentials correct if auth enabled?
7. Recent infra change (VPC, DNS, cert expiry)?
8. Test from same network as Airflow worker (SSH to worker node)

---

## Q7 — Additive vs Semi-Additive

**Additive:** Can SUM across all dimensions. Example: `revenue`, `units_sold`.

**Semi-additive:** Can SUM across some dimensions, not all (usually not time). Example: `account_balance` — SUM across accounts for one day OK, but can't SUM balances across days for one account.

---

## Q8 — Rewrite

```sql
SELECT * FROM logs
WHERE user_id >= 'abc' AND user_id < 'abd'   -- prefix range if IDs sort lexically
  AND log_ts >= '2024-06-01 00:00:00'
  AND log_ts < '2024-06-02 00:00:00';
```

Avoid functions on indexed/partitioned columns. Exact prefix approach depends on ID format — may need normalized `user_id` column or hash bucket.

---

## Q9 — Behavioral (Sample Strong Answer)

Structure using STAR:
- **Situation:** Needed to learn SQL for analytics role
- **Task:** Query production data confidently in 8 weeks
- **Action:** Daily 1-hour practice, LeetCode SQL, built personal project analyzing public dataset, joined study group for accountability
- **Result:** Passed technical screen, could explain query plans

**Apply to Phase 2:** Same loop — theory → exercises → assessment → project. Block calendar time. Build one ETL pipeline while learning concepts.

---

## What's Next — Phase 2 Preview

You've built foundations. Phase 2 covers:

1. **ETL/ELT** — the job you'll do daily
2. **Database deep dives** — PostgreSQL, NoSQL selection
3. **File formats** — Parquet, Avro (Spark prep)

Start with: `phase-02-core-concepts/` (when published) or README Phase 2 section.

**Congratulations on completing Phase 1.**

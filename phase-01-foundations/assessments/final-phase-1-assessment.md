# Final Phase 1 Assessment

**Coverage:** All Phase 1 topics — integrated, scenario-based  
**Time limit:** 150 minutes  
**Pass score:** 80% (48/60 points)

> This simulates the combined depth FAANG expects before you touch Spark or cloud pipelines. Pass all three section assessments AND this final before Phase 2.

**Prerequisites:** Assessments 1, 2, 3 passed  
**Setup:** Python environment + SQLite database

---

## Section 1: Integrated Python + SQL (20 points)

### Q1 (10 pts) — Mini ETL + Analytics

Given `raw_orders.csv`:

```csv
order_id,customer_email,product_name,qty,price,order_date,status
1,alice@email.com,Mouse,2,29.99,2024-01-10,delivered
2,bob@email.com,Keyboard,1,89.99,2024-01-15,delivered
3,alice@email.com,,1,49.99,2024-02-01,delivered
4,INVALID,Mouse,1,29.99,2024-02-10,cancelled
5,bob@email.com,Mouse,3,29.99,bad-date,delivered
```

**Tasks:**
1. Write Python to load CSV, validate (non-empty email, valid price, valid date YYYY-MM-DD), skip invalid rows with logging
2. Load valid rows into SQLite staging table
3. Write SQL: total revenue by customer email for delivered orders only

### Q2 (10 pts) — SQL Analytics

Using `de_phase1.db`:

Write ONE query (CTEs allowed) returning each customer's:
- Name
- Total spend (delivered orders)
- Rank by spend (1 = highest spender)
- Percent of company total revenue

---

## Section 2: System Design + Modeling (20 points)

### Q3 (10 pts) — End-to-End Design

**Scenario:** You're the DE for a streaming platform. Product wants:
- Daily active users (DAU)
- Watch hours by genre
- User retention by signup cohort

Describe:
1. OLTP/source systems involved
2. Pipeline architecture (batch vs stream — high level)
3. Star schema tables (facts + dims + grains)
4. One SCD decision and why

### Q4 (10 pts) — Debug the Model

A team built this warehouse table:

```sql
CREATE TABLE user_metrics (
    user_id INT,
    user_name TEXT,
    signup_date DATE,
    country TEXT,
    total_watch_hours FLOAT,
    favorite_genre TEXT,
    last_login DATE,
    dau_flag BOOLEAN
);
```

One row per user, updated daily.

List **5 problems** with this design for FAANG-scale analytics and propose a better approach.

---

## Section 3: Short Answer + Scenario (20 points)

### Q5 (4 pts)
Explain CAP theorem in 3-4 sentences. How does it apply to choosing DynamoDB vs PostgreSQL?

### Q6 (4 pts)
Your Airflow DAG failed at 3 AM. The log shows `Connection timed out` to `kafka-broker.internal:9092`. List a 6-step debugging checklist.

### Q7 (4 pts)
What's the difference between additive and semi-additive measures? Give one example of each.

### Q8 (4 pts)
Rewrite for index/partition friendliness:

```sql
SELECT * FROM logs WHERE SUBSTR(user_id, 1, 3) = 'abc' AND DATE(log_ts) = '2024-06-01';
```

### Q9 (4 pts)
**Behavioral:** Describe a time you learned a technical skill from scratch (or hypothetically). How would you apply that process to mastering Phase 2?

*(Graded on structure: goal, plan, practice, feedback loop — no "correct" answer)*

---

## Scoring

| Section | Points |
|---------|--------|
| 1: Python + SQL | 20 |
| 2: Design + Modeling | 20 |
| 3: Short Answer | 20 |
| **Total** | **60** |

| Score | Result |
|-------|--------|
| 48–60 | **Phase 1 Complete** — proceed to Phase 2 |
| 36–47 | Review weak areas, retake in 1 week |
| < 36 | Re-study Phase 1, redo assessments 1–3 |

→ [Solutions](./solutions/final-phase-1-solutions.md)

---

## Phase 1 Completion Certificate (Self-Issued)

When you pass, add to your notes:

```
Phase 1 Foundations — Completed [DATE]
Final Score: __/60
Ready for Phase 2: ETL/ELT, databases, file formats
```

Then tell your mentor (or accountability partner). External validation helps.

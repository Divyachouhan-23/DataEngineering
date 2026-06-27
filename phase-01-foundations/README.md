# Phase 1: Foundations (Weeks 1–4)

Welcome to Phase 1. This is the most important phase in your entire Data Engineering journey — every FAANG interview and every production pipeline assumes you have these skills on autopilot.

## How This Phase Is Organized

```
phase-01-foundations/
├── MENTOR-GUIDE.md          ← Start here: study plan, mindset, checkpoints
├── 01-programming-cs/     ← Week 1–2
├── 02-sql/                  ← Week 2–3
├── 03-data-modeling/        ← Week 3–4
├── assessments/             ← Test yourself before moving on
├── datasets/                ← Sample data for SQL exercises
└── scripts/                 ← Setup helpers
```

## Learning Loop (Use for Every Sub-Topic)

1. **Read** `theory.md` — understand the *why*, not just the syntax
2. **Try** `exercises.md` — attempt every problem *before* looking at solutions
3. **Compare** `solutions.md` — understand *why* the solution works, not just what it is
4. **Reflect** — can you explain this concept to someone else in 2 minutes?

## Module Map

### Section 1.1 — Programming & Computer Science (Week 1–2)

| # | Module | Est. Time | Outcome |
|---|--------|-----------|---------|
| 01 | [Python](./01-programming-cs/01-python/theory.md) | 3 days | Write clean Python for ETL scripts |
| 02 | [Data Structures & Algorithms](./01-programming-cs/02-data-structures-algorithms/theory.md) | 3 days | Reason about performance at scale |
| 03 | [Git & Version Control](./01-programming-cs/03-git/theory.md) | 1 day | Collaborate on pipeline code safely |
| 04 | [Linux & CLI](./01-programming-cs/04-linux-cli/theory.md) | 2 days | Debug jobs on servers and in Docker |
| 05 | [Networking Basics](./01-programming-cs/05-networking/theory.md) | 1 day | Understand how data moves between systems |

→ **Checkpoint:** [Assessment 1 — Programming & CS](./assessments/assessment-1-programming-cs.md)

### Section 1.2 — SQL Mastery (Week 2–3)

| # | Module | Est. Time | Outcome |
|---|--------|-----------|---------|
| 01 | [Relational Model](./02-sql/01-relational-model/theory.md) | 1 day | Design normalized schemas |
| 02 | [SQL Fundamentals](./02-sql/02-sql-fundamentals/theory.md) | 2 days | Write joins, aggregations, CTEs fluently |
| 03 | [Advanced SQL](./02-sql/03-advanced-sql/theory.md) | 2 days | Window functions, pivots, recursive queries |
| 04 | [Query Optimization](./02-sql/04-query-optimization/theory.md) | 1 day | Read execution plans, tune slow queries |

→ **Checkpoint:** [Assessment 2 — SQL](./assessments/assessment-2-sql.md)

### Section 1.3 — Data Modeling (Week 3–4)

| # | Module | Est. Time | Outcome |
|---|--------|-----------|---------|
| 01 | [Conceptual & Logical Modeling](./03-data-modeling/01-conceptual-logical-modeling/theory.md) | 1 day | Draw ER diagrams, identify entities |
| 02 | [Dimensional Modeling (Kimball)](./03-data-modeling/02-dimensional-modeling/theory.md) | 2 days | Build star/snowflake schemas |
| 03 | [Slowly Changing Dimensions](./03-data-modeling/03-scd/theory.md) | 1 day | Handle historical attribute changes |
| 04 | [Data Vault Modeling](./03-data-modeling/04-data-vault/theory.md) | 1 day | Understand enterprise-scale modeling |
| 05 | [OLTP vs OLAP](./03-data-modeling/05-oltp-vs-olap/theory.md) | 1 day | Pick the right model for the job |

→ **Checkpoint:** [Assessment 3 — Data Modeling](./assessments/assessment-3-data-modeling.md)

### Final Gate

→ [Final Phase 1 Assessment](./assessments/final-phase-1-assessment.md) — pass this before starting Phase 2

**Pass criteria:** ≥ 80% on each assessment + all exercises attempted.

## Quick Setup

```bash
# Python environment
python3 -m venv .venv && source .venv/bin/activate
pip install -r phase-01-foundations/requirements.txt

# SQL practice database (SQLite)
bash phase-01-foundations/scripts/setup_sqlite.sh
```

## Progress Tracker

Copy this into your notes and check off as you go:

- [ ] 01-python — theory + exercises
- [ ] 02-data-structures-algorithms — theory + exercises
- [ ] 03-git — theory + exercises
- [ ] 04-linux-cli — theory + exercises
- [ ] 05-networking — theory + exercises
- [ ] Assessment 1 passed
- [ ] 01-relational-model — theory + exercises
- [ ] 02-sql-fundamentals — theory + exercises
- [ ] 03-advanced-sql — theory + exercises
- [ ] 04-query-optimization — theory + exercises
- [ ] Assessment 2 passed
- [ ] 01-conceptual-logical-modeling — theory + exercises
- [ ] 02-dimensional-modeling — theory + exercises
- [ ] 03-scd — theory + exercises
- [ ] 04-data-vault — theory + exercises
- [ ] 05-oltp-vs-olap — theory + exercises
- [ ] Assessment 3 passed
- [ ] Final Phase 1 Assessment passed

---

**Next phase:** [Phase 2 — Core Data Engineering Concepts](../README.md#phase-2-core-data-engineering-concepts-weeks-58) *(unlock after final assessment)*

# Mentor Guide — Phase 1

> *"You don't rise to the level of your goals. You fall to the level of your training."*

I'm structuring this phase the way I'd onboard a junior engineer onto a data platform team at a top tech company. Read this once before you start, and revisit it whenever you feel stuck.

---

## Your 4-Week Schedule

Assume **15–20 hours/week**. Adjust proportionally if you have more or less time.

| Week | Focus | Mon–Wed | Thu–Fri | Weekend |
|------|-------|---------|---------|---------|
| **1** | Python + DSA | Python theory + exercises | DSA theory + exercises | Git module + Assessment 1 prep |
| **2** | Linux, Networking, SQL start | Linux + Networking modules | Relational model + SQL fundamentals | Assessment 1 + SQL fundamentals exercises |
| **3** | SQL deep dive | Advanced SQL | Query optimization | Assessment 2 prep + take Assessment 2 |
| **4** | Data modeling | Conceptual + dimensional modeling | SCD + Data vault + OLTP/OLAP | Assessment 3 + Final assessment |

### Daily Routine (90-minute block)

1. **20 min** — Re-read yesterday's theory (active recall: close the tab, write key points from memory)
2. **45 min** — New exercises (no peeking at solutions)
3. **15 min** — Compare solutions, note what you missed
4. **10 min** — Write one "explain it simply" sentence in your own notes

---

## What "Done" Looks Like for Each Skill

| Skill | You're ready when… |
|-------|-------------------|
| **Python** | You can write a script that reads a CSV, validates rows, handles bad data, and writes JSON — without Googling basic syntax |
| **DSA** | You can explain why a hash map lookup is O(1) and why nested loops on large datasets are dangerous in Spark |
| **Git** | You can create a branch, make commits, open a PR, resolve a merge conflict |
| **Linux** | You can `grep` a log file for errors, check disk usage, and kill a stuck process |
| **SQL** | You can solve a medium LeetCode SQL problem in 25 minutes with correct joins and window functions |
| **Data modeling** | Given a business scenario, you can sketch a star schema and explain your fact grain |

---

## Common Mistakes (Learn From Others)

1. **Skipping SQL to "get to the fun stuff" (Spark, Airflow)** — This is the #1 mistake. FAANG SQL interviews are hard. Spend the time now.
2. **Reading solutions before trying** — You learn nothing. Struggle for at least 20 minutes first.
3. **Memorizing syntax without understanding** — Ask "why does this query need a window function?" not "what's the syntax for ROW_NUMBER?"
4. **Ignoring Big-O for DSA** — At FAANG scale, O(n²) on 1 billion rows is not a minor issue; it's a production incident.
5. **Not setting up a real SQL environment** — Run the setup script. Typing queries in a real DB builds muscle memory.

---

## When You're Stuck

| Situation | What to do |
|-----------|------------|
| Exercise makes no sense | Re-read the theory section it references. Google one hint, not the full answer. |
| Solution works but you don't know why | Add a comment to every line explaining what it does. Rewrite from scratch. |
| Failed an assessment | Review wrong answers, redo related exercises, retake after 3 days. |
| Overwhelmed by volume | Focus on Python + SQL first. They're 70% of Phase 1's interview value. |

---

## FAANG Connection — Why Phase 1 Matters

| Phase 1 Topic | Where It Shows Up on the Job |
|---------------|------------------------------|
| Python | Every ETL script, Airflow operator, data validation job |
| SQL | 60%+ of your daily work; every analytics request starts here |
| Data modeling | Designing warehouse tables that don't break at scale |
| DSA / Big-O | Spark job tuning, choosing the right join strategy |
| Linux | SSH into EMR nodes, debug Airflow workers, read container logs |
| Git | All pipeline code lives in repos; PRs are how you ship |
| Networking | Understanding why your Kafka consumer lagged or S3 upload failed |

---

## Stretch Goals (If You're Ahead of Schedule)

- Complete 10 [LeetCode SQL](https://leetcode.com/problemset/database/) easy/medium problems
- Build a Python CLI tool that validates a CSV against a JSON schema
- Draw an ER diagram and star schema for an app you use daily (Spotify, Uber, etc.)
- Read Chapter 1–3 of *Designing Data-Intensive Applications* (sets up Phase 3 beautifully)

---

## Reflection Prompts (End of Each Week)

1. What concept clicked this week?
2. What do I still explain poorly?
3. One problem I solved without looking at the solution?
4. Am I on track for the 4-week schedule?

Be honest with yourself. Phase 2 assumes Phase 1 is solid — not "I skimmed it."

Good luck. Do the work.

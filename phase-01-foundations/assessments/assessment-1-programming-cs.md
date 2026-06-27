# Assessment 1: Programming & Computer Science

**Coverage:** Python, DSA, Git, Linux, Networking  
**Time limit:** 90 minutes  
**Pass score:** 80% (32/40 points)

> Attempt without notes first. Use this as a gate before starting SQL modules if you rushed through Section 1.1.

---

## Part A: Python (12 points)

### A1 (3 pts)
What is the output?

```python
data = {"a": 1, "b": 2}
result = {k: v * 2 for k, v in data.items() if v > 1}
print(result)
```

### A2 (4 pts)
Write a function `parse_positive_ints(values: list[str]) -> list[int]` that returns only valid positive integers, skipping invalid entries silently.

Test: `parse_positive_ints(["10", "-3", "x", "0", "7"])` → `[10, 7]`

### A3 (5 pts)
Write `group_by_key(records: list[dict], key: str) -> dict` that groups records by the given key field.

Example: `[{"city": "NYC", "v": 1}, {"city": "LA", "v": 2}, {"city": "NYC", "v": 3}]`  
→ `{"NYC": [{"city": "NYC", "v": 1}, ...], "LA": [...]}`

---

## Part B: Data Structures & Algorithms (10 points)

### B1 (3 pts)
What is the time complexity of looking up a key in a Python `dict`? Why?

### B2 (4 pts)
Write a function `has_duplicate(nums: list[int]) -> bool` that returns True if any value appears twice. Target O(n) time.

### B3 (3 pts)
You need to find the top 3 customers by order count from 100 million orders. Would you:
- (a) Load all orders into Python and sort
- (b) Use SQL GROUP BY with LIMIT
- (c) Nested loop comparison

Choose and explain in 2-3 sentences.

---

## Part C: Git (6 points)

### C1 (2 pts)
Put in order: `commit`, `push`, `add`, `pull`, `merge` — typical workflow for contributing a feature.

### C2 (2 pts)
What's the difference between `git merge` and `git rebase`?

### C3 (2 pts)
You accidentally committed a `.env` file but haven't pushed. List steps to fix.

---

## Part D: Linux & CLI (6 points)

### D1 (2 pts)
Write a command to find all lines containing "TIMEOUT" in `etl.log` and count them.

### D2 (2 pts)
What does `set -euo pipefail` do in a bash script? (One sentence each for `-e`, `-u`, `-o pipefail`)

### D3 (2 pts)
Explain `tail -f` vs `cat` for log files.

---

## Part E: Networking (6 points)

### E1 (2 pts)
HTTP 429 means ___? What should your pipeline do?

### E2 (2 pts)
Why is TCP preferred over UDP for database connections?

### E3 (2 pts)
A query to `db-prod.internal:5432` times out. Name 3 non-credential causes.

---

## Scoring Rubric

| Section | Points |
|---------|--------|
| A: Python | 12 |
| B: DSA | 10 |
| C: Git | 6 |
| D: Linux | 6 |
| E: Networking | 6 |
| **Total** | **40** |

**Results:**
- 32–40: Pass — proceed to Assessment 2
- 24–31: Review weak sections, retake in 3 days
- < 24: Re-do Section 1.1 modules before continuing

→ [Solutions](./solutions/assessment-1-solutions.md)

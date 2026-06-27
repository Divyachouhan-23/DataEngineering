# Assessment 1 — Solutions

## Part A: Python

### A1
```python
{'b': 4}
```
Only `b: 2` passes `v > 1`, doubled to 4.

### A2
```python
def parse_positive_ints(values: list[str]) -> list[int]:
    result = []
    for v in values:
        try:
            n = int(v)
            if n > 0:
                result.append(n)
        except ValueError:
            continue
    return result
```

### A3
```python
from collections import defaultdict


def group_by_key(records: list[dict], key: str) -> dict:
    groups = defaultdict(list)
    for record in records:
        groups[record[key]].append(record)
    return dict(groups)
```

---

## Part B: DSA

### B1
**O(1) average time.** Hash map uses hash function to compute bucket index — direct lookup without scanning all keys.

### B2
```python
def has_duplicate(nums: list[int]) -> bool:
    seen = set()
    for n in nums:
        if n in seen:
            return True
        seen.add(n)
    return False
```

### B3
**(b) SQL GROUP BY with LIMIT**

Loading 100M rows into Python (a) will OOM or take hours. Nested loops (c) are O(n²). SQL pushes aggregation to the database/distributed engine — designed for this scale.

---

## Part C: Git

### C1
`pull` → (branch) → `add` → `commit` → `push` → (PR) → `merge`

### C2
**Merge** creates a merge commit combining branches, preserving history. **Rebase** replays your commits on top of another branch, creating linear history but rewriting commit SHAs.

### C3
1. Remove from tracking: `git rm --cached .env`
2. Add `.env` to `.gitignore`
3. Commit the fix
4. If secrets were real, rotate them immediately
5. If already pushed: need history rewrite (BFG/filter-repo) + rotate secrets

---

## Part D: Linux

### D1
```bash
grep -c "TIMEOUT" etl.log
# or
grep "TIMEOUT" etl.log | wc -l
```

### D2
- `-e`: Exit immediately if any command fails
- `-u`: Treat unset variables as error
- `-o pipefail`: Pipeline fails if any command in pipe fails

### D3
**`cat`** dumps entire file (bad for huge logs). **`tail -f`** shows last lines and **follows** new output in real-time — essential for watching live pipeline logs.

---

## Part E: Networking

### E1
**Too Many Requests** — rate limited. Back off (respect `Retry-After` header), reduce request frequency, implement exponential backoff.

### E2
TCP guarantees reliable, ordered delivery with retransmission. Database transactions require no lost or reordered packets. UDP has no delivery guarantee.

### E3
Any three of:
1. Security group / firewall blocking port 5432
2. Wrong hostname / DNS failure
3. Database in different VPC without peering
4. RDS instance down or in maintenance
5. Network ACL blocking traffic
6. Connection pool exhausted (shows as timeout sometimes)

---

## Mentor Feedback Guide

| Score Range | Action |
|-------------|--------|
| Missed A2/A3 | Re-do Python exercises 1, 2, 8 |
| Missed B2 | Re-do DSA hash map problems |
| Missed C3 | Re-do Git exercise 5 (undo mistakes) |
| Missed D1 | Re-do Linux grep exercises |
| Missed E1/E3 | Re-read networking theory sections 5 and 9 |

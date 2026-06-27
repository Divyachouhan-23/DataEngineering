# Python for Data Engineering — Theory

Python is the default language for data pipelines, orchestration glue code, and validation scripts. You do not need to be a software engineer — you need to write **correct, readable, maintainable** Python that handles messy data gracefully.

---

## 1. Why Python in Data Engineering?

| Use Case | Example |
|----------|---------|
| ETL scripts | Read S3 CSV → transform → load to warehouse |
| API ingestion | Paginate REST API, handle rate limits |
| Data validation | Check null rates, schema conformance |
| Airflow operators | Custom Python callables in DAGs |
| PySpark | Distributed transforms at scale (Phase 3) |

---

## 2. Core Syntax You Must Know

### Variables & Types

```python
name: str = "orders"
row_count: int = 1_000_000
is_valid: bool = True
price: float = 29.99
tags: list[str] = ["batch", "daily"]
metadata: dict[str, str] = {"source": "api", "version": "v2"}
```

**Data engineering note:** Use type hints. They catch bugs early and make code reviewable.

### Control Flow

```python
for row in rows:
    if row["status"] == "cancelled":
        continue
    process(row)

while has_next_page:
    page = fetch_page(token)
    token = page["next_token"]
```

### Functions

```python
def clean_email(email: str) -> str:
    return email.strip().lower()

def load_records(path: str, *, encoding: str = "utf-8") -> list[dict]:
    """Load CSV rows as dicts. Raises FileNotFoundError if path missing."""
    ...
```

Use `*args`/`**kwargs` sparingly. Prefer explicit parameters in pipeline code.

### Error Handling

```python
try:
    data = json.loads(raw)
except json.JSONDecodeError as exc:
    logger.error("Invalid JSON in row %s: %s", row_id, exc)
    dead_letter.append(raw)
```

**Rule:** Never use bare `except:`. Catch specific exceptions. Log context.

---

## 3. Working with Data

### Reading Files

```python
import csv
import json
from pathlib import Path

def read_csv(path: Path) -> list[dict[str, str]]:
    with path.open(newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))
```

### List Comprehensions & Generators

```python
# Good for small/medium in-memory transforms
valid = [r for r in rows if r["amount"] and float(r["amount"]) > 0]

# Better for large files — lazy, memory-efficient
def valid_rows(rows):
    for r in rows:
        if r.get("amount") and float(r["amount"]) > 0:
            yield r
```

At FAANG scale, memory matters. Prefer generators when processing files line-by-line.

### Dictionaries for Lookups

```python
products_by_id = {p["id"]: p for p in products}
name = products_by_id.get(999, {}).get("name", "Unknown")
```

O(1) lookup — you'll use this pattern constantly in enrichment steps.

---

## 4. Object-Oriented Python (Practical Subset)

```python
class DataValidator:
    def __init__(self, required_fields: list[str]):
        self.required_fields = required_fields

    def validate(self, record: dict) -> list[str]:
        return [f for f in self.required_fields if not record.get(f)]
```

Use classes when you have **state + behavior** (validators, clients, connectors). Don't over-OOP simple scripts.

---

## 5. Virtual Environments & Packaging

```bash
python3 -m venv .venv
source .venv/bin/activate      # macOS/Linux
pip install pandas requests
pip freeze > requirements.txt
```

**Why it matters:** Production pipelines pin dependencies. `requirements.txt` or `poetry.lock` ensures reproducibility.

---

## 6. Modules & Project Structure

```
my_pipeline/
├── src/
│   ├── extract.py
│   ├── transform.py
│   └── load.py
├── tests/
│   └── test_transform.py
├── requirements.txt
└── main.py
```

```python
# main.py
from src.transform import normalize_dates

if __name__ == "__main__":
    normalize_dates(...)
```

---

## 7. Common Patterns in DE Code

### Idempotent writes

```python
def upsert_key(record: dict) -> str:
    return f"{record['source_id']}:{record['event_date']}"
```

Same input → same output. Critical for retry-safe pipelines.

### Defensive parsing

```python
def safe_float(value: str | None, default: float = 0.0) -> float:
    try:
        return float(value) if value else default
    except ValueError:
        return default
```

Real-world data is dirty. Always assume it.

---

## 8. What FAANG Interviewers Look For

- Clean, readable code (not clever one-liners)
- Proper error handling with logging
- Awareness of memory (generators vs loading everything)
- Type hints on public functions
- Tests for transform logic

---

## Key Takeaways

1. Python is a tool for moving and validating data — prioritize clarity over cleverness.
2. Handle bad data explicitly; don't let exceptions crash entire batch jobs.
3. Use virtual environments and pin dependencies from day one.
4. Generators and dict lookups are your friends at scale.

**Next:** [exercises.md](./exercises.md)

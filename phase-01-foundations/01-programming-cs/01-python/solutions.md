# Python — Solutions

Study these only after attempting the exercises yourself.

---

## Problem 1: Clean and Filter Records

```python
def clean_records(records: list[dict]) -> list[dict]:
    cleaned = []
    for record in records:
        email = (record.get("email") or "").strip().lower()
        if not email:
            continue
        try:
            age = int(record["age"])
        except (ValueError, KeyError, TypeError):
            continue
        if record.get("country") != "US":
            continue
        cleaned.append({**record, "email": email, "age": age})
    return cleaned
```

**Why:** Data engineers reject bad rows rather than silently corrupting data. Lowercasing emails ensures dedup consistency.

---

## Problem 2: Aggregate Order Totals

```python
def order_totals(items: list[dict]) -> dict[int, float]:
    totals: dict[int, float] = {}
    for item in items:
        order_id = item["order_id"]
        line_total = item["qty"] * item["price"]
        totals[order_id] = round(totals.get(order_id, 0.0) + line_total, 2)
    return totals
```

**Result:** `{101: 69.97, 102: 119.98}`

---

## Problem 3: CSV to JSON Transformer

```python
import csv
import json
from pathlib import Path


def csv_to_json(csv_path: str, json_path: str) -> int:
    source = Path(csv_path)
    if not source.exists():
        raise FileNotFoundError(f"CSV not found: {csv_path}")

    with source.open(newline="", encoding="utf-8") as f:
        rows = list(csv.DictReader(f))

    Path(json_path).write_text(json.dumps(rows, indent=2), encoding="utf-8")
    return len(rows)
```

---

## Problem 4: DataValidator Class

```python
class DataValidator:
    def __init__(self, required_fields: list[str]):
        self.required_fields = required_fields

    def validate(self, record: dict) -> list[str]:
        missing = []
        for field in self.required_fields:
            value = record.get(field)
            if value is None or (isinstance(value, str) and not value.strip()):
                missing.append(field)
        return missing
```

---

## Problem 5: Retry with Backoff

```python
import time
from typing import Callable, TypeVar

T = TypeVar("T")


def fetch_with_retry(
    fetch_fn: Callable[[], T],
    max_retries: int = 3,
    base_delay: float = 1.0,
) -> T:
    last_exc: Exception | None = None
    for attempt in range(max_retries):
        try:
            return fetch_fn()
        except Exception as exc:
            last_exc = exc
            if attempt < max_retries - 1:
                time.sleep(base_delay * (2**attempt))
    raise last_exc  # type: ignore[misc]
```

Exponential backoff prevents hammering a failing API — standard pattern in ingestion pipelines.

---

## Problem 6: Idempotent Dedup

```python
from typing import Callable


def deduplicate(records: list[dict], key_fn: Callable[[dict], object]) -> list[dict]:
    seen: dict[object, dict] = {}
    for record in records:
        seen[key_fn(record)] = record
    return list(seen.values())
```

Python 3.7+ dicts preserve insertion order, so `list(seen.values())` returns records in last-seen order per key.

```python
deduplicate(events, key_fn=lambda r: r["user_id"])
# [{"user_id": 2, ...}, {"user_id": 1, "status": "inactive", ...}]
```

---

## Problem 7: Read Large File Line-by-Line

```python
def count_errors(log_path: str) -> int:
    count = 0
    with open(log_path, encoding="utf-8") as f:
        for line in f:
            if "ERROR" in line:
                count += 1
    return count
```

Memory usage stays constant regardless of file size.

---

## Problem 8: Mini ETL Pipeline

```python
import csv
import json
import sys
from pathlib import Path


def run_mini_etl(input_csv: str, output_json: str, required_fields: list[str]) -> tuple[int, int]:
    validator = DataValidator(required_fields)
    valid_rows: list[dict] = []
    invalid_count = 0

    with Path(input_csv).open(newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            errors = validator.validate(row)
            if errors:
                print(f"Invalid row {row}: missing {errors}", file=sys.stderr)
                invalid_count += 1
            else:
                valid_rows.append(row)

    Path(output_json).write_text(json.dumps(valid_rows, indent=2), encoding="utf-8")
    return len(valid_rows), invalid_count
```

This is the skeleton of every production ingestion job: validate early, quarantine bad data, load clean data.

---

## Optional: pytest Tests

```python
# tests/test_transform.py
from your_module import clean_records, order_totals, DataValidator


def test_clean_records_filters_invalid():
    raw = [{"id": "1", "email": "  A@B.COM ", "age": "30", "country": "US"}]
    assert clean_records(raw) == [{"id": "1", "email": "a@b.com", "age": 30, "country": "US"}]


def test_order_totals():
    items = [{"order_id": 101, "product": "x", "qty": 2, "price": 10.0}]
    assert order_totals(items) == {101: 20.0}
```

Run with: `pytest phase-01-foundations/01-programming-cs/01-python/tests/`

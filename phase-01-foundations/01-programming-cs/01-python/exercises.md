# Python — Exercises

Attempt every problem before opening [solutions.md](./solutions.md).

---

## Problem 1: Clean and Filter Records

You receive raw customer records from an API:

```python
raw_records = [
    {"id": "1", "email": "  Alice@Email.COM  ", "age": "30", "country": "US"},
    {"id": "2", "email": "bob@email.com", "age": "not_a_number", "country": "US"},
    {"id": "3", "email": "", "age": "25", "country": "UK"},
    {"id": "4", "email": "carol@email.com", "age": "28", "country": "US"},
]
```

**Task:** Write `clean_records(records: list[dict]) -> list[dict]` that:

1. Strips and lowercases emails
2. Removes records with empty emails
3. Parses `age` as int; skip records where age is invalid
4. Returns only US customers

---

## Problem 2: Aggregate Order Totals

Given order line items:

```python
order_items = [
    {"order_id": 101, "product": "mouse", "qty": 2, "price": 29.99},
    {"order_id": 101, "product": "cable", "qty": 1, "price": 9.99},
    {"order_id": 102, "product": "keyboard", "qty": 1, "price": 89.99},
    {"order_id": 102, "product": "mouse", "qty": 1, "price": 29.99},
]
```

**Task:** Write `order_totals(items: list[dict]) -> dict[int, float]` returning `{order_id: total_amount}` rounded to 2 decimal places.

---

## Problem 3: CSV to JSON Transformer

**Task:** Write a function `csv_to_json(csv_path: str, json_path: str) -> int` that:

1. Reads a CSV file with headers
2. Writes a JSON array to the output path
3. Returns the number of rows written
4. Raises `FileNotFoundError` if CSV doesn't exist

Test with a sample CSV you create.

---

## Problem 4: DataValidator Class

**Task:** Implement a `DataValidator` class:

```python
validator = DataValidator(required_fields=["order_id", "amount", "currency"])
errors = validator.validate({"order_id": "123", "amount": "50.00"})
# errors == ["currency"]

errors = validator.validate({"order_id": "", "amount": "50.00", "currency": "USD"})
# errors == ["order_id"]
```

Empty strings and `None` count as missing.

---

## Problem 5: Retry with Backoff

API calls fail intermittently. **Task:** Write `fetch_with_retry(fetch_fn, max_retries=3, base_delay=1.0)` that:

1. Calls `fetch_fn()` (no arguments)
2. On exception, waits `base_delay * 2**attempt` seconds and retries
3. Raises the last exception if all retries fail

---

## Problem 6: Idempotent Dedup

**Task:** Write `deduplicate(records: list[dict], key_fn) -> list[dict]` that keeps the **last** occurrence of each duplicate key (simulating "latest event wins").

```python
events = [
    {"user_id": 1, "status": "active", "ts": "2024-01-01"},
    {"user_id": 2, "status": "active", "ts": "2024-01-02"},
    {"user_id": 1, "status": "inactive", "ts": "2024-01-03"},
]
# Expected: user 1 → inactive, user 2 → active
```

---

## Problem 7: Read Large File Line-by-Line

**Task:** Write `count_errors(log_path: str) -> int` that counts lines containing `"ERROR"` without loading the entire file into memory.

Create a test log file with mixed INFO/ERROR lines.

---

## Problem 8: Mini ETL Pipeline

**Task:** Combine skills into `run_mini_etl(input_csv, output_json, required_fields)`:

1. Read CSV
2. Validate each row with `DataValidator`
3. Log invalid rows to stderr (print is fine)
4. Write valid rows to JSON
5. Return `(valid_count, invalid_count)`

This mirrors a real DE pattern: extract → validate → load.

---

## Reflection Questions

1. In Problem 1, why skip invalid ages instead of defaulting to 0?
2. In Problem 6, why keep the *last* duplicate instead of the first?
3. Which problems would break on a 10 GB file if you loaded everything into a list?

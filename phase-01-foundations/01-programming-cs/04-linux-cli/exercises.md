# Linux & CLI — Exercises

Create a practice folder: `mkdir -p linux-practice/logs linux-practice/data`

---

## Problem 1: Navigation & Inspection

1. Create the directory structure above
2. Create `data/orders.csv` with 10 lines (header + 9 rows)
3. Print line count, first 3 lines, last 2 lines
4. Find total size of `linux-practice/` directory

---

## Problem 2: grep Log Analysis

Create `logs/pipeline.log`:

```
2024-06-01 10:00:01 INFO  Starting ETL job
2024-06-01 10:00:05 INFO  Loaded 1000 rows
2024-06-01 10:00:08 ERROR Failed to parse row 523
2024-06-01 10:00:09 WARN  Retrying row 523
2024-06-01 10:00:10 ERROR Failed to parse row 789
2024-06-01 10:00:15 INFO  Job completed with 2 errors
2024-06-01 10:05:01 INFO  Starting ETL job
2024-06-01 10:05:03 ERROR Connection timeout to database
```

**Tasks:**
1. Count ERROR lines
2. Extract all ERROR lines to `logs/errors.log`
3. Find lines containing both "ERROR" and "row"

---

## Problem 3: awk Column Extraction

Given `data/orders.csv`:

```csv
order_id,customer_id,amount,status
101,1,150.00,delivered
102,2,89.50,delivered
103,1,200.00,cancelled
104,3,45.00,delivered
105,2,320.00,delivered
```

1. Print all `order_id` values
2. Sum `amount` for `delivered` orders only
3. Count orders per `customer_id`

---

## Problem 4: Shell Script — Daily Batch Wrapper

Write `run_daily.sh` that:

1. Takes a date argument (`YYYY-MM-DD`)
2. Exits with usage message if no argument
3. Uses `set -euo pipefail`
4. Echoes "Running ETL for $DATE"
5. Creates `output/$DATE/` directory
6. Exits with code 1 if date format is wrong (hint: regex or `date -d` validation)

Make it executable with `chmod +x`.

---

## Problem 5: Process Management

1. Start `sleep 300` in background, note PID
2. List it with `ps`
3. Kill it gracefully
4. Verify it's gone

**Question:** Difference between `kill` and `kill -9`?

---

## Problem 6: Pipes Pipeline

One command chain that:
1. Reads `logs/pipeline.log`
2. Filters ERROR lines
3. Counts them

Do it without intermediate files.

---

## Problem 7: sed Find-and-Replace

You have `queries/extract.sql` with `old_database.table_name`. Use `sed` to produce a new version replacing `old_database` with `prod_analytics` — without modifying the original (redirect to new file).

---

## Problem 8: Disk Space Check Script

Write a script that:
1. Checks available disk space on `/` (or `$HOME` on macOS)
2. Warns if available space is below 10 GB (parse `df -h` output)

---

## Scenario Questions

1. An Airflow task log is 50 GB. How do you inspect the last 100 lines without downloading the whole file?
2. Your cron job works manually but fails in cron. What's the #1 cause?
3. How would you find which process is using port 5432?

---

## Reflection

Which commands would you use daily as a DE? Which are for debugging emergencies?

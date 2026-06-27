# Linux & CLI — Solutions

---

## Problem 1: Navigation & Inspection

```bash
mkdir -p linux-practice/logs linux-practice/data
# create orders.csv ...
wc -l linux-practice/data/orders.csv        # 10
head -3 linux-practice/data/orders.csv
tail -2 linux-practice/data/orders.csv
du -sh linux-practice/                       # e.g. 12K
```

---

## Problem 2: grep Log Analysis

```bash
grep -c "ERROR" logs/pipeline.log                    # 3
grep "ERROR" logs/pipeline.log > logs/errors.log
grep "ERROR" logs/pipeline.log | grep "row"          # 2 lines
```

Alternative for count only: `grep -c ERROR logs/pipeline.log`

---

## Problem 3: awk

```bash
# Order IDs (skip header)
awk -F',' 'NR>1 {print $1}' data/orders.csv

# Sum delivered amounts
awk -F',' 'NR>1 && $4=="delivered" {sum+=$3} END {printf "%.2f\n", sum}' data/orders.csv
# 605.50

# Count per customer
awk -F',' 'NR>1 {count[$2]++} END {for (c in count) print c, count[c]}' data/orders.csv
```

---

## Problem 4: run_daily.sh

```bash
#!/usr/bin/env bash
set -euo pipefail

DATE="${1:-}"
if [[ -z "$DATE" ]]; then
    echo "Usage: $0 <YYYY-MM-DD>" >&2
    exit 1
fi

if ! [[ "$DATE" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
    echo "Invalid date format: $DATE" >&2
    exit 1
fi

echo "Running ETL for $DATE"
mkdir -p "output/$DATE"
echo "Output directory: output/$DATE"
```

```bash
chmod +x run_daily.sh
./run_daily.sh 2024-06-01    # success
./run_daily.sh               # usage error, exit 1
```

---

## Problem 5: Process Management

```bash
sleep 300 &
echo $!          # PID e.g. 12345
ps -p 12345
kill 12345       # SIGTERM — graceful
ps -p 12345      # should fail / no output
```

**`kill` vs `kill -9`:** SIGTERM allows cleanup (close files, flush buffers). SIGKILL (`-9`) forces immediate termination — use only when process is stuck.

---

## Problem 6: Pipe Pipeline

```bash
grep "ERROR" logs/pipeline.log | wc -l
# 3
```

---

## Problem 7: sed

```bash
sed 's/old_database/prod_analytics/g' queries/extract.sql > queries/extract_prod.sql
```

Always redirect to new file — avoid `-i` until you're confident.

---

## Problem 8: Disk Space Script

```bash
#!/usr/bin/env bash
set -euo pipefail

THRESHOLD_GB=10
AVAILABLE=$(df -g / | awk 'NR==2 {print $4}')   # macOS: df -g
# Linux alternative: df -BG / | awk 'NR==2 {print $4}' | tr -d 'G'

if [[ "$AVAILABLE" -lt "$THRESHOLD_GB" ]]; then
    echo "WARNING: Only ${AVAILABLE}GB free on /" >&2
    exit 1
fi
echo "Disk OK: ${AVAILABLE}GB available"
```

---

## Scenario Answers

### 1. Inspect last 100 lines of 50 GB log

```bash
tail -n 100 huge.log
# or on remote server:
ssh user@host "tail -n 100 /path/to/huge.log"
```

Never `cat` a 50 GB file.

### 2. Cron job fails but manual run works

**#1 cause: environment differences.** Cron runs with minimal `PATH` and no shell profile.

Fix:
- Use absolute paths: `/usr/bin/python3` not `python3`
- Set env vars in crontab or script
- Redirect output: `>> /var/log/etl.log 2>&1`

### 3. Process on port 5432

```bash
lsof -i :5432
# or
ss -tlnp | grep 5432    # Linux
netstat -an | grep 5432 # macOS
```

---

## Daily DE Command Cheat Sheet

| Situation | Command |
|-----------|---------|
| Job failed, find why | `grep ERROR /var/log/airflow/dag_id/task/attempt.log` |
| Disk full | `df -h && du -sh /*` |
| Script won't run | `ls -l script.sh` → check `x` permission |
| Quick row count | `wc -l file.csv` |
| Follow live log | `tail -f pipeline.log` |

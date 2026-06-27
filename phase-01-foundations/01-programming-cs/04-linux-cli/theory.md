# Linux & CLI — Theory

Data pipelines run on Linux servers, Docker containers, EMR clusters, and Airflow workers. You will SSH into machines, read logs, and debug jobs at 2 AM. The CLI is your primary interface.

---

## 1. Why Linux for Data Engineers

| Task | CLI Tool |
|------|----------|
| Check disk space before large ingest | `df -h` |
| Find error lines in logs | `grep ERROR pipeline.log` |
| Monitor running ETL process | `top` / `htop` |
| Fix script permissions | `chmod +x run_etl.sh` |
| Schedule batch jobs | `cron` (or Airflow later) |

---

## 2. Essential Commands

### Navigation & Files

```bash
pwd                          # print working directory
ls -lah                      # list all files with sizes
cd /var/log                  # change directory
mkdir -p data/raw/2024       # create nested dirs
cp source.csv backup/        # copy
mv old.csv new.csv           # rename/move
rm file.csv                  # delete (careful!)
cat file.csv | head -5       # first 5 lines
tail -f pipeline.log         # follow log in real-time
wc -l data.csv               # count lines
```

### File Permissions

```bash
ls -l script.sh
# -rwxr-xr-- 1 user group 1024 Jan 1 12:00 script.sh
#  ^^^ ^^^ ^^^
#  owner group others

chmod +x script.sh             # make executable
chmod 644 config.yaml          # rw-r--r--
```

**DE context:** Airflow scripts and entrypoints must be executable.

### Pipes & Redirection

```bash
command > output.log 2>&1      # stdout + stderr to file
command | grep "ERROR"         # pipe output to next command
command &                      # run in background
```

---

## 3. Text Processing — grep, awk, sed

### grep — Search

```bash
grep "ERROR" app.log                    # lines containing ERROR
grep -i "failed" app.log                # case insensitive
grep -c "ERROR" app.log                 # count matches
grep -r "NullPointer" /var/log/         # recursive search
grep -E "ERROR|WARN" app.log            # regex OR
```

### awk — Column Processing

```bash
# Print column 3 where column 2 > 100
awk -F',' '$2 > 100 {print $3}' data.csv

# Sum column 4
awk -F',' '{sum += $4} END {print sum}' orders.csv
```

CSV processing in prod uses Spark/Python — but awk is invaluable for quick log/TSV analysis on servers.

### sed — Stream Editing

```bash
sed 's/old_table/new_table/g' query.sql   # replace all
sed -n '10,20p' huge.log                  # print lines 10-20
```

---

## 4. Process Management

```bash
ps aux | grep python           # find processes
kill 12345                     # send SIGTERM (graceful)
kill -9 12345                  # SIGKILL (force — last resort)
nohup python etl.py &          # survive terminal close
jobs                           # list background jobs
```

**DE context:** Killing stuck Spark executors, restarting Airflow workers.

---

## 5. System Monitoring

```bash
df -h                          # disk usage by filesystem
du -sh data/                   # directory size
free -h                        # memory (Linux)
top                            # live process monitor
lsof -i :8080                  # what's using port 8080
```

Before loading 500 GB to disk, check `df -h`. Obvious but often forgotten.

---

## 6. Shell Scripting Basics

```bash
#!/usr/bin/env bash
set -euo pipefail    # exit on error, undefined vars, pipe failures

INPUT="${1:?Usage: $0 <input.csv>}"
OUTPUT="output/processed.csv"

mkdir -p output
python transform.py "$INPUT" "$OUTPUT"
echo "Done: $OUTPUT"
```

| Flag | Meaning |
|------|---------|
| `set -e` | Exit immediately if any command fails |
| `set -u` | Error on undefined variables |
| `set -o pipefail` | Pipeline fails if any stage fails |

**Always start production scripts with `set -euo pipefail`.**

### Variables & Loops

```bash
DATE=$(date +%Y-%m-%d)
for file in data/raw/*.csv; do
    echo "Processing $file"
    python etl.py "$file"
done
```

---

## 7. Environment Variables

```bash
export DATABASE_URL="postgresql://localhost/de"
echo $DATABASE_URL
env | grep AWS
```

Secrets in prod come from env vars or secret managers — never hardcoded.

---

## 8. SSH & Remote Work

```bash
ssh user@emr-master-node
scp local.csv user@server:/tmp/
ssh -i key.pem ec2-user@1.2.3.4
```

You'll SSH into cloud instances to debug failed jobs.

---

## Key Takeaways

1. `grep`, `awk`, `head`/`tail` are your log-debugging toolkit.
2. Always check disk/memory before large operations.
3. Use `set -euo pipefail` in every shell script.
4. Understand file permissions — scripts must be executable.

**Next:** [exercises.md](./exercises.md)

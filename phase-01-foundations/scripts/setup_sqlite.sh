#!/usr/bin/env bash
# Creates a local SQLite database for Phase 1 SQL exercises.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATASET="${SCRIPT_DIR}/../datasets/ecommerce.sql"
DB="${SCRIPT_DIR}/../datasets/de_phase1.db"

if ! command -v sqlite3 &>/dev/null; then
  echo "Error: sqlite3 is not installed. Install it and re-run."
  exit 1
fi

rm -f "$DB"
sqlite3 "$DB" < "$DATASET"

echo "Database ready: $DB"
echo "Connect with: sqlite3 $DB"

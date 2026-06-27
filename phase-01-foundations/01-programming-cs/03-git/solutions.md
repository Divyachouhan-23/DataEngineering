# Git — Solutions

---

## Problem 1: First Commit

```bash
mkdir git-practice && cd git-practice
git init
echo "# Git Practice" > README.md
git add README.md
git commit -m "docs: initial commit"
git log --oneline
```

**File states:**
- **Untracked** — Git doesn't know about the file
- **Staged** — Added via `git add`, ready to commit
- **Committed** — Saved in Git history
- **Modified** — Changed since last commit (unstaged)

---

## Problem 2: Branching Workflow

```bash
git checkout -b feature/add-config
echo "env: dev" > config.yaml
git add config.yaml
git commit -m "feat: add config file"
git checkout main
# config.yaml absent
git merge feature/add-config
# config.yaml present
```

---

## Problem 3: Merge Conflict Resolution

```bash
# After conflict in pipeline.py:
# Edit file to: VERSION = 2
git add pipeline.py
git commit -m "merge: resolve version conflict, use v2"
```

Always verify merged code runs/tests pass after conflict resolution.

---

## Problem 4: Selective Staging

```bash
git add -p pipeline.py
# y = stage hunk, n = skip, s = split
```

Use when one file has unrelated changes that belong in separate commits.

---

## Problem 5: Undo Commands

| Situation | Command |
|-----------|---------|
| Discard unstaged changes | `git restore filename` |
| Unstage file | `git restore --staged filename` |
| Fix last commit message | `git commit --amend -m "correct message"` |
| Undo last commit, keep changes | `git reset --soft HEAD~1` |

---

## Problem 6: Sample PR Description

```markdown
## Summary
Adds validation to reject order records with null `customer_id` before
warehouse load. Prevents orphan fact rows that broke the customer join
in the daily sales mart.

## Test plan
- [ ] Run unit tests: `pytest tests/test_orders.py`
- [ ] Run ETL locally on sample CSV with 3 null customer_id rows
- [ ] Verify invalid rows logged to dead-letter, valid rows loaded
- [ ] Confirm row count in staging matches expectation

## Rollback
Revert this PR and re-run the daily batch for affected dates.
```

---

## Problem 7: .gitignore

```gitignore
.venv/
.env
__pycache__/
*.pyc
data/raw/
*.parquet
.DS_Store
credentials.json
```

Verify: `git status` should not show ignored files.

---

## Problem 8: History Commands

- **`git blame`** — Shows who last modified each line and in which commit
- **Find bug introducer:** `git bisect` or `git log -p -- path/to/file` to walk history

---

## Scenario Answers

### 1. Committed AWS credentials

1. **Immediately rotate/revoke** the exposed credentials in AWS IAM
2. Remove file from tracking: `git rm --cached credentials.json`
3. Add to `.gitignore`
4. If pushed: use `git filter-repo` or BFG Repo Cleaner to purge from history
5. Force push is required after history rewrite — coordinate with team

**Never just delete and commit — secrets persist in Git history.**

### 2. Branch 20 commits behind main

```bash
git checkout feature/my-branch
git fetch origin
git rebase origin/main    # or merge origin/main
# resolve conflicts if any
git push --force-with-lease origin feature/my-branch  # after rebase only
```

Rebase keeps linear history; merge is safer if others share your branch.

### 3. Merge vs Rebase

| | Merge | Rebase |
|---|-------|--------|
| History | Preserves branching | Linear, replayed commits |
| Safety | Non-destructive | Rewrites commit SHAs |
| Use when | Shared branches, main integration | Cleaning up local feature branch before PR |

**Golden rule:** Don't rebase commits that others have pulled.

---

## Mentor Note

At FAANG, your PR is often the first impression. Clean commits, good descriptions, and responding thoughtfully to review comments matter as much as the code.

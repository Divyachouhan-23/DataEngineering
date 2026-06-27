# Git & Version Control — Theory

Every data pipeline, dbt project, and Airflow DAG lives in Git. You will never "just edit prod." You branch, commit, review, merge — same as software engineers.

---

## 1. Why Git Matters for Data Engineers

- **Reproducibility:** Know exactly which code version produced which dataset
- **Collaboration:** Multiple engineers on the same pipeline repo
- **Code review:** Catch SQL bugs before they hit production
- **Rollback:** Revert a bad deploy in minutes
- **CI/CD:** Automated tests run on every PR (Phase 5)

---

## 2. Core Concepts

| Term | Meaning |
|------|---------|
| **Repository (repo)** | Project folder tracked by Git |
| **Commit** | Snapshot of changes with message |
| **Branch** | Independent line of development |
| **Merge** | Combine branch changes into another |
| **Remote** | Shared repo (GitHub, GitLab) |
| **PR / MR** | Request to merge your branch after review |

---

## 3. Essential Commands

```bash
# Setup
git clone https://github.com/org/data-pipelines.git
git config user.name "Your Name"   # once per machine
git config user.email "you@email.com"

# Daily workflow
git status                        # what's changed?
git diff                          # see changes
git add src/transform.py          # stage file
git commit -m "fix: handle null dates in transform"
git push origin feature/fix-dates

# Branching
git checkout -b feature/add-kafka-source   # create + switch
git checkout main
git pull origin main                       # get latest
git merge feature/add-kafka-source
```

---

## 4. Branching Strategy (Industry Standard)

```
main (production-ready)
  └── develop (integration)
        └── feature/daily-sales-etl (your work)
        └── fix/null-customer-id
```

**Rules at top companies:**
- Never commit directly to `main`
- One feature/fix per branch
- PR requires at least one approval
- CI must pass before merge

---

## 5. Writing Good Commit Messages

```
feat: add incremental load for orders table
fix: correct timezone conversion in events ETL
refactor: extract validation into shared module
docs: update README for local setup
```

Format: `type: imperative description` — helps team scan history.

---

## 6. Merge Conflicts

Happen when two people edit the same lines.

```bash
git merge feature/x
# CONFLICT in transform.py
```

Open the file — you'll see:

```
<<<<<<< HEAD
result = df.filter(col("status") == "active")
=======
result = df.filter(col("status").isin("active", "pending"))
>>>>>>> feature/x
```

**Resolution:** Pick correct code (or combine), remove markers, `git add`, `git commit`.

---

## 7. Interactive Rebase (Keep History Clean)

```bash
git rebase -i HEAD~3   # squash last 3 commits before PR
```

Squash "WIP" commits into one clean commit before review.

---

## 8. .gitignore for DE Projects

```gitignore
.env
*.pem
credentials.json
.venv/
__pycache__/
*.parquet
data/raw/
.DS_Store
```

**Never commit secrets or large data files.**

---

## 9. PR Best Practices

1. Small, focused PRs (< 400 lines)
2. Description: what, why, how to test
3. Link to ticket/JIRA issue
4. Respond to review comments promptly
5. Squash merge to keep main history clean

---

## Key Takeaways

1. Git is non-negotiable — practice daily.
2. Branch per feature, PR for every change.
3. Commit messages are documentation.
4. Never commit secrets or raw production data.

**Next:** [exercises.md](./exercises.md)

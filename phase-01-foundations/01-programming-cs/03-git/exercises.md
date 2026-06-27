# Git — Exercises

Do these in a **practice repo** (create an empty folder, `git init`). Do not experiment on production repos.

---

## Problem 1: First Commit

1. Create a folder `git-practice/`
2. Initialize git, add a `README.md`, commit with message `docs: initial commit`
3. Run `git log --oneline` and verify

**Question:** What states can a file be in? (untracked, staged, committed)

---

## Problem 2: Branching Workflow

1. Create branch `feature/add-config`
2. Add `config.yaml` with sample content, commit
3. Switch to `main`, verify `config.yaml` doesn't exist
4. Merge `feature/add-config` into `main`
5. Verify file exists on `main`

---

## Problem 3: Simulate a Merge Conflict

1. On `main`, create `pipeline.py` with: `VERSION = 1`
2. Commit, create branch `feature/bump-version`
3. On `feature/bump-version`, change to `VERSION = 2`, commit
4. Switch to `main`, change to `VERSION = 1.1`, commit
5. Merge `feature/bump-version` into `main` — conflict!
6. Resolve to `VERSION = 2`, complete merge

---

## Problem 4: Staging Selectively

Create a file with two functions. Stage and commit only one function's changes using `git add -p` (patch mode).

**Question:** When would you stage partial changes?

---

## Problem 5: Undo Mistakes

Practice each scenario:

1. **Unstaged changes you want to discard:** `git checkout -- file` or `git restore file`
2. **Staged but not committed:** `git reset HEAD file`
3. **Last commit message wrong:** `git commit --amend -m "new message"` (only if not pushed!)
4. **View what changed:** `git diff` and `git diff --staged`

---

## Problem 6: Write a PR Description

Given this change: "Added validation for null customer_id in orders ETL", write a PR description with:

- Summary (2 sentences)
- Test plan (checklist)
- Rollback plan (1 sentence)

---

## Problem 7: .gitignore

Create `.gitignore` for a Python data project. Verify that `.venv/` and `.env` are not tracked after `git add .`

---

## Problem 8: Read Git History

After several commits, run:

```bash
git log --oneline --graph --all
git show HEAD
git blame pipeline.py
```

**Questions:**
- What does `git blame` show?
- How would you find who introduced a bug?

---

## Scenario Questions (Written Answers)

1. You committed AWS credentials accidentally. What do you do? (Hint: not just `git revert`)
2. Your branch is 20 commits behind `main`. What's the safest update strategy?
3. What's the difference between `merge` and `rebase`?

Write answers before checking solutions.

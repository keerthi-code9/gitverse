[← Wrong Branch](./wrong-branch.md) | [Module 07](./README.md) | [Next: Undo Pushed Changes →](./undo-pushed-changes.md)

# Scenario 05 — Merge Conflict Simulation

## Scenario Overview

Two branches modified the same configuration file and a shared helper module concurrently, creating both a **content conflict** and a **modify/delete conflict** during integration.

---

## Initial Repository State

`main` at `C1` containing `settings.py` and `legacy.py`, with two diverged branches: `main` (`C2`) and `feat/cleanup` (`F1`).

## Commands to Reproduce the Problem (Isolated Temp Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'MAX_RETRIES = 3\nTIMEOUT = 10\n' > settings.py
printf 'def old_fn(): return 1\n' > legacy.py
git add . && git commit -m "C1: initial config and legacy helper"

git switch -c feat/cleanup
printf 'MAX_RETRIES = 5\nTIMEOUT = 10\n' > settings.py
git rm legacy.py
git add settings.py && git commit -m "F1: bump retries and remove legacy.py"

git switch main
printf 'MAX_RETRIES = 4\nTIMEOUT = 15\n' > settings.py
printf 'def old_fn(): return 2\n' > legacy.py
git add . && git commit -m "C2: bump timeout and update legacy.py"

# Trigger multi-kind merge conflict!
git merge feat/cleanup || true
```

## What You Should Observe

`git status` reports:
- `both modified: settings.py` (content conflict on `MAX_RETRIES`)
- `deleted by them: legacy.py` (modify/delete conflict: `main` edited `legacy.py` while `feat/cleanup` deleted it!)

## Diagnostic Steps

```bash
git status
git ls-files -u
# Inspect base (:1), ours (:2), theirs (:3) for settings.py:
git show :1:settings.py
git show :2:settings.py
git show :3:settings.py
```

## Recovery Procedure

1. Resolve `settings.py` by choosing the combined desired settings (`MAX_RETRIES = 5`, `TIMEOUT = 15`) and removing all conflict markers (`<<<<<<<`, `=======`, `>>>>>>>`).
2. Decide on `legacy.py`: suppose the team decided `legacy.py` really should be removed—stage its deletion with `git rm legacy.py` (or keep `main`'s version with `git add legacy.py`).
3. Complete the merge commit!

```bash
printf 'MAX_RETRIES = 5\nTIMEOUT = 15\n' > settings.py
git add settings.py
git rm legacy.py
git commit -m "Merge feat/cleanup: combine settings and remove legacy.py"
```

*(If at any point before committing you realize you merged the wrong branch, cancel cleanly with `git merge --abort`.)*

## Verification Procedure

```bash
git status
grep -n "<<<<<<" settings.py || echo "No conflict markers left"
git log --oneline --graph -4
```

**Representative Output:**

```text
On branch main
nothing to commit, working tree clean
No conflict markers left
*   8a2f1c0 (HEAD -> main) Merge feat/cleanup: combine settings and remove legacy.py
|\
| * 4d9e3b1 (feat/cleanup) F1: bump retries and remove legacy.py
* | 6c7b2a4 C2: bump timeout and update legacy.py
|/
* 1a2b3c4 C1: initial config and legacy helper
```

Clean up afterward: `cd ~ && rm -rf "$WORK_DIR"`.

## Why This Solution Works

`git ls-files -u` exposes all three merge stages (`:1:`, `:2:`, `:3:`) so you never guess what the original code looked like. Staging each resolved path (`git add` for kept/edited files, `git rm` for deleted files) clears the unmerged index entries so `git commit` records the 2-parent merge commit cleanly.

[Module 07](./README.md) | [Next: Accidentally Deleted Files →](./accidentally-deleted-files.md)

# Scenario 01 — Wrong Commit

## Scenario Overview

You made a local commit (not pushed yet), and immediately realize one of three things went wrong:
1. Typo in the commit message or forgot to include a test file.
2. Bundled an unrelated scratch edit into the commit.
3. Need to split the last commit into two cleaner commits.

---

## Initial Repository State

A clean local repository on `main` with baseline commit `C1` (`app.py`).

## Commands to Reproduce the Problem (Isolated Temp Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'def add(a, b): return a + b\n' > app.py
git add app.py && git commit -m "C1: initial calculator"

# Problem: prematurely commit app.py without test_app.py AND typo in message + accidental debug.tmp
printf 'def sub(a, b): return a - b\n' >> app.py
printf 'TEMP_DEBUG=1\n' > debug.tmp
git add app.py debug.tmp
git commit -m "Add subtratcion featre"
```

*(Or run `./scripts/setup-lab.sh wrong-commit` / `.\scripts\setup-lab.ps1 -Scenario wrong-commit`.)*

## What You Should Observe

`git log --oneline -2` shows `"Add subtratcion featre"`, and `git show --stat HEAD` reveals that `debug.tmp` snuck into the commit while `test_app.py` was left out.

## Diagnostic Steps

```bash
git status
git log -n 2 --stat
git branch -vv    # Confirm whether commit has been pushed to any remote
```

Because there is no remote (or `main` is `[ahead 1]`), the commit is strictly **local and unpushed**, so amending/resetting is completely safe.

## Recovery Procedure

Using `git reset --mixed HEAD~1` (default) lets us uncommit cleanly, drop `debug.tmp`, add `test_app.py`, and recommit cleanly:

```bash
# 1. Undo the last commit pointer & unstage files (Working Directory edits stay safe!)
git reset --mixed HEAD~1

# 2. Remove the unwanted debug.tmp and create the forgotten test_app.py
rm debug.tmp
printf 'assert True\n' > test_app.py

# 3. Stage the intended files and commit with a clear message
git add app.py test_app.py
git commit -m "feat(calc): add subtraction function and unit test"
```

*(Alternative for a simple missing file or message typo only: stage the forgotten file and run `git commit --amend -m "New message"`.)*

## Verification Procedure

```bash
git status
git log --oneline -2
git show --stat HEAD
```

**Representative Output:**

```text
On branch main
nothing to commit, working tree clean
8d2a1c4 (HEAD -> main) feat(calc): add subtraction function and unit test
1a2b3c4 C1: initial calculator
 app.py      | 1 +
 test_app.py | 1 +
```

Clean up afterward: `cd ~ && rm -rf "$WORK_DIR"`.

## Why This Solution Works

`git reset --mixed HEAD~1` moves `.git/refs/heads/main` back to `C1` and resets `.git/index` to `C1`, **without touching your Working Directory**. That keeps all your `app.py` edits safe on disk so you can remove `debug.tmp`, include `test_app.py`, and build a clean replacement commit.

> **When NOT to use this:** If the wrong commit was already pushed to a shared `main` branch, use [`git revert`](./undo-pushed-changes.md) instead of `reset` or `--amend`.

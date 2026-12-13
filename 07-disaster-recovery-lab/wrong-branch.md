[← Lost Commit](./lost-commit.md) | [Module 07](./README.md) | [Next: Merge Conflict Simulation →](./merge-conflict-simulation.md)

# Scenario 04 — Wrong Branch

## Scenario Overview

You forgot to create or switch to a feature branch and made two local commits directly on `main`. Now `main` has experimental commits that belong on `feat/payments`, and you want `main` restored cleanly back to its baseline!

---

## Initial Repository State

`main` at `C1` (`README.md`), with clean working tree.

## Commands to Reproduce the Problem (Isolated Temp Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf '# Shop\n' > README.md && git add README.md && git commit -m "C1: baseline main"

# Disaster: forgot to branch and made 2 feature commits directly onto main!
printf 'pay()\n' > payments.py && git add payments.py && git commit -m "C2: start payments"
printf 'refund()\n' >> payments.py && git add payments.py && git commit -m "C3: add refund"
```

## What You Should Observe

`git log --oneline` shows `C1`, `C2`, and `C3` all sitting on `main`, and no `feat/payments` branch exists.

## Diagnostic Steps

```bash
git status
git log --oneline -4
```

Verify that `C2` and `C3` have **not** been pushed to a shared `origin/main` yet (`git branch -vv`). *(If they were already pushed, do not rewrite `main`—instead create `feat/payments` at `HEAD`, then `git revert` `C3` and `C2` on `main`.)*

## Recovery Procedure (Unpushed Local Commits)

In three clean commands:
1. Create `feat/payments` at current `HEAD` (`C3`) **without switching yet** (`git branch feat/payments`).
2. Move `main` backward two commits to `C1` (`git reset --hard HEAD~2`).
3. Switch to `feat/payments` (`git switch feat/payments`).

```bash
# Make sure working tree is clean first (`git status`)!
git branch feat/payments
git reset --hard HEAD~2
git switch feat/payments
```

## Verification Procedure

```bash
git log --oneline --graph --all --decorate
ls -la
```

**Representative Output:**

```text
* 7f2c9a1 (HEAD -> feat/payments) C3: add refund
* 4b8e1d0 C2: start payments
* 1a2b3c4 (main) C1: baseline main
```

Clean up afterward: `cd ~ && rm -rf "$WORK_DIR"`.

## Why This Solution Works

1. `git branch feat/payments` pins a brand-new branch pointer at `C3` *before* moving `main`—so `C2` and `C3` are never orphaned!
2. `git reset --hard HEAD~2` moves `main` back to `C1` and updates the Working Directory cleanly.
3. `git switch feat/payments` restores `payments.py` and puts you right where you meant to be from the start.

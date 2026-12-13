[← Merge Conflict Simulation](./merge-conflict-simulation.md) | [Module 07](./README.md) | [Next: Accidentally Exposed Secrets →](./accidentally-exposed-secrets.md)

# Scenario 06 — Undo Pushed Changes

## Scenario Overview

A buggy commit (or a broken merged feature PR) has **already been pushed to the shared `origin/main` branch**, and teammates may have already pulled it. You need to undo the change safely **without rewriting shared history**.

---

## Initial Repository State

A simulated shared bare remote `origin.git` with two developer clones (`dev1` and `dev2`). `dev1` pushed `C1` (stable), `C2` (buggy `DIVISOR = 0`), and `C3` (valid docs update) to `origin/main`. `dev2` has already pulled `C3`.

## Commands to Reproduce the Problem (Isolated Temp Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main origin.git
git clone origin.git dev1
git -C dev1 commit --allow-empty -m "C0: init" >/dev/null
printf 'DIVISOR = 2\n' > dev1/math.py && git -C dev1 add math.py && git -C dev1 commit -m "C1: stable math"
printf 'DIVISOR = 0\n' > dev1/math.py && git -C dev1 add math.py && git -C dev1 commit -m "C2: buggy zero divisor"
printf '# Math\n' > dev1/README.md && git -C dev1 add README.md && git -C dev1 commit -m "C3: add docs"
git -C dev1 push -u origin main

git clone origin.git dev2
```

## What You Should Observe

Both `origin.git` and `dev2` contain `C2` (`DIVISOR = 0`) and `C3`. Using `git reset --hard` + `git push --force` would break `dev2` and violate branch protection!

## Diagnostic Steps

```bash
cd "$WORK_DIR/dev1"
git log --oneline -4
git show HEAD~1    # Inspect C2 to verify it introduced DIVISOR = 0
```

## Recovery Procedure

Use **`git revert`** to create a safe forward commit reversing `C2` while keeping `C3`, then push normally:

```bash
git revert --no-edit HEAD~1
git push origin main

# Teammate dev2 pulls cleanly without any history conflict!
cd "$WORK_DIR/dev2"
git pull --ff-only
```

## Verification Procedure

```bash
cat "$WORK_DIR/dev1/math.py"
cat "$WORK_DIR/dev2/math.py"
cat "$WORK_DIR/dev2/README.md"
git -C "$WORK_DIR/dev2" log --oneline -4
```

**Representative Output (`dev2`):**

```text
DIVISOR = 2
DIVISOR = 2
# Math
9a4f1c2 (HEAD -> main, origin/main) Revert "C2: buggy zero divisor"
7e3b2d1 C3: add docs
5c8a1f0 C2: buggy zero divisor
2b1c4e9 C1: stable math
```

Clean up afterward: `cd ~ && rm -rf "$WORK_DIR"`.

## Why This Solution Works

`git revert` computes the inverse patch of `C2` and records it as a brand-new commit `9a4f1c2` on top of `C3`. Because history is strictly append-only (no commit hashes changed), `origin.git` accepts a normal `git push` and `dev2` updates via fast-forward `git pull --ff-only` with zero merge friction.

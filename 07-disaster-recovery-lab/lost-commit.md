[← Accidentally Deleted Files](./accidentally-deleted-files.md) | [Module 07](./README.md) | [Next: Wrong Branch →](./wrong-branch.md)

# Scenario 03 — Lost Commit

## Scenario Overview

You ran `git reset --hard HEAD~2` (or `git branch -D feat/critical`) and watched hours of committed work vanish from `git log` and your Working Directory.

---

## Initial Repository State

A local repository on `main` with `C1` (`base.txt`), plus feature branch `feat/critical` with two commits (`F1`, `F2`) that were never merged.

## Commands to Reproduce the Problem (Isolated Temp Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'base\n' > base.txt && git add base.txt && git commit -m "C1: base"

git switch -c feat/critical
printf 'step 1\n' > engine.py && git add engine.py && git commit -m "F1: engine core"
printf 'step 2\n' >> engine.py && git add engine.py && git commit -m "F2: critical algorithm"

# Disaster: accidentally reset hard AND force-delete the branch!
git switch main
git branch -D feat/critical
```

## What You Should Observe

`git branch` lists only `main`, `engine.py` is gone from disk, and `git log --oneline --all` shows only `C1: base`.

## Diagnostic Steps

Do **not** run `git gc`! Immediately check the local reflog:

```bash
git reflog -n 10
```

**Representative Output:**

```text
1a2b3c4 (HEAD -> main) HEAD@{0}: checkout: moving from feat/critical to main
9f8e7d6 HEAD@{1}: commit: F2: critical algorithm
4c5d6e7 HEAD@{2}: commit: F1: engine core
...
```

Notice `9f8e7d6` (`F2: critical algorithm`) right there at `HEAD@{1}`!

## Recovery Procedure

Create a branch directly at the lost commit hash (safest approach—non-destructive!):

```bash
LOST_HASH=$(git reflog -n 5 --grep-reflog="commit: F2" --format="%H" | head -n 1)
git switch -c feat/critical "$LOST_HASH"
```

## Verification Procedure

```bash
git branch -v
git log --oneline
cat engine.py
```

**Representative Output:**

```text
* feat/critical 9f8e7d6 F2: critical algorithm
  main          1a2b3c4 C1: base
9f8e7d6 (HEAD -> feat/critical) F2: critical algorithm
4c5d6e7 F1: engine core
1a2b3c4 C1: base
step 1
step 2
```

Clean up afterward: `cd ~ && rm -rf "$WORK_DIR"`.

## Why This Solution Works

Deleting `feat/critical` with `-D` only removed the 41-byte pointer file `.git/refs/heads/feat/critical`. The commit objects `F1` and `F2` (plus their trees and blobs) stayed inside `.git/objects/`, and `.git/logs/HEAD` recorded the exact hash of `F2` when `HEAD` was pointing there. Attaching a new branch pointer to `9f8e7d6` restores the entire chain `F2 → F1 → C1` instantly.

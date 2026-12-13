[← Wrong Commit](./wrong-commit.md) | [Module 07](./README.md) | [Next: Lost Commit →](./lost-commit.md)

# Scenario 02 — Accidentally Deleted Files

## Scenario Overview

You deleted a tracked file from your project folder (`rm app.py`), or worse, committed the deletion several commits ago and just noticed you need that file back.

---

## Initial Repository State

A local repository on `main` containing `README.md`, `app.py`, and `config.json`.

## Commands to Reproduce the Problem (Isolated Temp Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf '# Project\n' > README.md
printf 'print("critical logic")\n' > app.py
printf '{"env": "prod"}\n' > config.json
git add . && git commit -m "C1: initial project"

# Case A: Uncommitted accidental deletion on disk
rm app.py

# Case B: Deletion was also committed in C2, followed by C3
git rm config.json && git commit -m "C2: accidentally remove config.json"
printf 'docs\n' >> README.md && git add README.md && git commit -m "C3: update README"
```

## What You Should Observe

- `ls -la` shows both `app.py` and `config.json` are missing.
- `git status` reports `deleted: app.py` (because `app.py` was not committed as deleted yet, whereas `config.json` was deleted in `C2` so `git status` says nothing about it).

## Diagnostic Steps

```bash
git status
# Find which commit last modified or deleted config.json:
git log --oneline --full-history -- config.json
```

`git log -- config.json` reveals commit `C2` deleted `config.json`, meaning its parent `C2~1` (here `C1`) still holds the intact file!

## Recovery Procedure

```bash
# Recover Case A (deleted in Working Directory, still in HEAD):
git restore app.py

# Recover Case B (deleted in an earlier commit C2): restore from C2~1 (parent of deleting commit)
DEL_COMMIT=$(git log -n 1 --format="%H" -- config.json)
git restore --source="${DEL_COMMIT}~1" -- config.json
git status -s
git commit -m "Restore config.json deleted in earlier commit"
```

## Verification Procedure

```bash
ls -la
cat app.py
cat config.json
git status
```

**Representative Output:**

```text
print("critical logic")
{"env": "prod"}
On branch main
nothing to commit, working tree clean
```

Clean up afterward: `cd ~ && rm -rf "$WORK_DIR"`.

## Why This Solution Works

Every committed file remains safely stored as a blob inside `.git/objects/` referenced by historical tree objects.
- `git restore app.py` reads the blob from `.git/index` (`HEAD`) and writes it back to the Working Directory.
- `git restore --source=<commit> -- config.json` fetches the blob directly from an older commit's tree without moving `HEAD` or rewriting history!

*(Caveat: A brand-new file that was **never staged (`git add`) and never committed** has no blob in `.git/objects/` and cannot be recovered by Git.)*

[← git cherry-pick](./git-cherry-pick.md) | [Module 06](./README.md) | [Next: git revert →](./git-revert.md)

# `git reflog`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Explain what the **reflog** is and how it differs from `git log`.
- Read `HEAD@{n}` entries to locate commits orphaned by `git reset --hard`, `git rebase`, `git commit --amend`, or `git branch -D`.
- Recover lost committed work cleanly using `git branch` or `git switch -c`.
- Understand the limits of `reflog` (local-only, expires over time, cannot recover work that was never committed).

---

## B. Prerequisites

- [Module 02 — `git reset`](../02-essential-commands/git-reset.md)
- [Module 03 — Rebasing](../03-branching-and-merging/rebasing.md)

---

## C. Conceptual Explanation

### What Is `git reflog`?

When beginners accidentally run `git reset --hard HEAD~2` or `git branch -D feat/important`, `git log` stops showing those commits—leading them to panic that their code is gone forever.

**In reality, Git rarely deletes committed objects immediately.** Every time `HEAD` or a branch tip moves on your machine (commit, switch, reset, rebase, amend, merge), Git appends a timestamped entry to a local journal called the **Reference Log (`reflog`)**—your personal "undo history" for pointer movements!

### `git log` vs. `git reflog`

| Feature | `git log` | `git reflog` |
| :--- | :--- | :--- |
| **What it shows** | Public commit ancestry reachable from `HEAD` or a branch | Private chronological log of where `HEAD` (or a branch) pointed on **your** machine |
| **Shared when you `git push`?** | Yes | **No** (strictly local to `.git/logs/`) |
| **Survives `git reset --hard`?** | Drops reset commits from view | **Yes**—records both before and after! |
| **Retention** | Permanent while reachable | Default 90 days for reachable entries, 30 days for unreachable entries before `git gc` prunes them |

---

## D. Internal Working

Git appends plain-text lines to **`.git/logs/HEAD`** and **`.git/logs/refs/heads/<branch>`** whenever refs move. Each line records:
`<old-hash> <new-hash> <author> <timestamp> <action-summary>`

Because the actual commit, tree, and blob objects remain inside `.git/objects/` as long as a reflog entry still references them, checking out or creating a branch at `HEAD@{2}` or `<old-hash>` restores the entire snapshot instantaneously!

> **Important Limitation:** `git reflog` can **only** recover snapshots that were **committed** (or stashed). Uncommitted Working Directory edits wiped by `git reset --hard` or `git restore` were never recorded as commits in `.git/logs/HEAD`.

---

## E. Visual Explanation

```mermaid
flowchart TD
    ACC["Accidental: git reset --hard HEAD~1 or git branch -D"] --> LOG["git log hides commit C3"]
    ACC --> REFLOG["git reflog STILL lists C3 at HEAD@{1}"]
    REFLOG --> RECOVER["git switch -c rescued HEAD@{1} (or git reset --hard hash)"]
    RECOVER --> SAFE["Commit C3 restored cleanly!"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git reflog                    # Show HEAD movement history (newest first)
git reflog show <branch>      # Show movements for a specific branch
git switch -c rescue <hash>   # Safest recovery: create a branch at the lost commit
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > app.py && git add app.py && git commit -m "C1: initial"
printf 'important feature\n' >> app.py && git add app.py && git commit -m "C2: critical work"

# Accidental hard reset wipes C2 from git log!
git reset --hard HEAD~1
git log --oneline             # C2 is gone from log!

# Recover using reflog into a safe branch
git reflog -n 5
git switch -c rescued HEAD@{1}
git log --oneline
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
1a2b3c4 (HEAD -> main) C1: initial
1a2b3c4 (HEAD -> main) HEAD@{0}: reset: moving to HEAD~1
9e8d7c6 HEAD@{1}: commit: C2: critical work
1a2b3c4 HEAD@{2}: commit (initial): C1: initial
Switched to a new branch 'rescued'
9e8d7c6 (HEAD -> rescued) C2: critical work
1a2b3c4 (main) C1: initial
```

### What Changed

After `git reset --hard HEAD~1` moved `main` back to `1a2b3c4`, `git reflog` revealed `9e8d7c6` at `HEAD@{1}`, and `git switch -c rescued HEAD@{1}` restored `C2` safely on a branch without risking further resets.

### Common Mistakes

- **Running `git gc --prune=now` while trying to recover:** Forces immediate deletion of unreachable objects! Never run manual garbage collection when recovering lost work.
- **Confusing `HEAD@{1}` with `HEAD~1`:** `HEAD~1` means "1 parent commit back in history"; `HEAD@{1}` means "where `HEAD` pointed 1 local action ago."

---

## G. Practical Exercise

Complete **Exercise 06.3: Rescue a Hard-Reset Commit via `git reflog`** in [Module 06 Exercises](./exercises/README.md#exercise-063-rescue-a-hard-reset-commit-via-git-reflog).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `git reflog` is empty in a freshly cloned repo | Reflog only tracks **local** pointer moves since cloning | Inspect `git log --all` instead; reflog is local-only |
| Deleted branch and lost its hash | Forgot the tip hash printed on `git branch -D` | Run `git reflog` to find the last commit before switching away, then `git branch <name> <hash>` |

---

## I. Knowledge Check

Verify your answers in [Module 06 Answer Key](./exercises/answers.md#git-reflog).

1. **Conceptual:** What is the difference between `HEAD~1` and `HEAD@{1}`?
2. **Multiple Choice:** Can `git reflog` recover a brand-new uncommitted file you created, never staged or committed, and wiped with `git reset --hard`?
   - A) Yes, reflog saves every keystroke automatically
   - B) No—reflog only tracks pointer moves to **committed** (or stashed) objects
   - C) Only if pushed to GitHub first
   - D) Only on Linux
3. **Practical Task:** Make a commit, accidentally `git reset --hard HEAD~1`, locate the commit in `git reflog`, and rescue it onto a branch.

---

## References

- [Git Documentation — `git-reflog`](https://git-scm.com/docs/git-reflog)

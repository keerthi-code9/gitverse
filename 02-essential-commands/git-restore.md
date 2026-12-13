[← git show](./git-show.md) | [Module 02](./README.md) | [Next: git reset →](./git-reset.md)

# `git restore`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Unstage a file safely using `git restore --staged <file>` without losing Working Directory edits.
- Discard unwanted Working Directory edits using `git restore <file>`—and recognize when that discard is **irreversible**.
- Restore a file from a specific historical commit (`--source=<commit>`).
- Clearly distinguish `git restore` from the older multi-purpose `git checkout` command.

---

## B. Prerequisites

- [git status](./git-status.md)
- [git add](./git-add.md)

---

## C. Conceptual Explanation

Before Git 2.23 (2019), one overloaded command—`git checkout`—handled **both** switching branches *and* overwriting working files (`git checkout -- file.txt`). Beginners frequently mixed them up and accidentally wiped uncommitted edits!

Git split `git checkout` into two focused, clearer commands:
- **`git switch`** → Switch and create **branches** (covered in [Module 03](../03-branching-and-merging/switching-branches.md)).
- **`git restore`** → Restore **file contents** in the Working Directory and/or Staging Area.

### `git restore` vs. `git checkout`

| Task | Modern `git restore` | Legacy `git checkout` |
| :--- | :--- | :--- |
| Discard unstaged changes in `app.py` | `git restore app.py` | `git checkout -- app.py` |
| Unstage `app.py` (keep working edits) | `git restore --staged app.py` | `git reset HEAD app.py` |
| Restore `app.py` from commit `abc123` | `git restore --source=abc123 app.py` | `git checkout abc123 -- app.py` |
| Switch to branch `feature` | *(Not supported—use `git switch feature`)* | `git checkout feature` |

> **Safety Warning for `git restore <file>`:**
> - **What it changes:** Overwrites `<file>` in your Working Directory with the copy from the Staging Area (or `--source`).
> - **Reversible?** **NO** for unstaged Working Directory changes! If you never staged or committed those edits, Git has no record of them—they are permanently overwritten on disk.
> - **Impact:** Default `git restore <file>` touches **only the Working Directory** (`--worktree`). Adding `--staged` touches **only the Index**. Adding both (`--staged --worktree`) resets both.
> - **When NOT to use it:** Never run `git restore .` before reviewing `git diff` to be certain you don't need any of those edits.

---

## D. Internal Working

- `git restore --staged <file>` copies the file's entry (mode + blob hash) from `HEAD` back into `.git/index`. Your Working Directory file is completely untouched!
- `git restore <file>` (same as `--worktree`) reads the blob referenced in `.git/index` (or `--source=<rev>` if specified) and writes those bytes directly over `<file>` in the Working Directory.
- Untracked files are untouched by `git restore`.

---

## E. Visual Explanation

### How `git restore` Targets Index vs. Working Directory

```mermaid
flowchart LR
    HEAD["HEAD (Last Commit)"] -->|"git restore --staged file"| IDX["Staging Area (.git/index)"]
    IDX -->|"git restore file (irreversible to unstaged edits)"| WD["Working Directory"]
    HEAD -->|"git restore --source=HEAD --staged --worktree file"| WD
```

---

## F. Command Demonstrations

### Syntax

```bash
git restore --staged <file>                 # Unstage file (safe: keeps working edits)
git restore <file>                          # Discard working edits (destructive to unstaged edits!)
git restore --source=<rev> <file>           # Restore file to Working Directory from a past commit
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'stable\n' > app.py
git add app.py && git commit -m "Stable baseline"

# Case 1: Staged by mistake -> unstage safely
printf 'experimental\n' > app.py
git add app.py
git status -s
git restore --staged app.py
git status -s
cat app.py    # Still shows 'experimental'!

# Case 2: Discard unstaged edit -> irreversible overwrite from Index
git restore app.py
cat app.py    # Back to 'stable'
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
M  app.py
 M app.py
experimental
stable
```

### What Changed

1. `git restore --staged app.py` moved `app.py` from `M ` (staged) back to ` M` (unstaged), preserving `experimental` in the Working Directory.
2. `git restore app.py` overwrote `app.py` on disk with `stable` from `.git/index`, permanently discarding `experimental`.

### Related Commands

- `git switch`: Modern companion command for switching branches.
- `git stash`: Temporarily shelve dirty edits *safely* instead of discarding them!

### Common Mistakes

- **Running `git restore .` instead of `git restore --staged .`:** Omitting `--staged` wipes all unstaged edits across every modified file instead of just unstaging them!
- **Expecting `git restore` to delete untracked files:** `git restore` only restores tracked paths.

---

## G. Practical Exercise

Complete **Exercise 02.8: Unstage Safely vs. Discard Working Edits** in [Module 02 Exercises](./exercises/README.md#exercise-028-unstage-safely-vs-discard-working-edits).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `error: pathspec 'foo.txt' did not match any file(s) known to git` | File is untracked or deleted/not in source tree | Untracked files aren't tracked by `restore`; check `git status` |
| Need your discarded edits back after `git restore <file>` | If edits were *staged* earlier (`git add`) before restoring, the blob may still exist in `.git/objects/` | Inspect `git fsck --lost-found`; if never staged or committed, Git cannot recover them (check editor local history/undo) |

---

## I. Knowledge Check

Verify your answers in [Module 02 Answer Key](./exercises/answers.md#git-restore).

1. **Conceptual:** Why did Git introduce `git restore` and `git switch` in Git 2.23 instead of keeping everything inside `git checkout`?
2. **Multiple Choice:** Which command safely unstages `config.json` **without** deleting your edits in the Working Directory?
   - A) `git restore config.json`
   - B) `git restore --staged config.json`
   - C) `git reset --hard`
   - D) `git rm config.json`
3. **Practical Task:** In a disposable repo, stage a modified file, unstage it with `--staged`, verify the working edits stayed intact, and then restore the file to `HEAD`.

---

## References

- [Git Documentation — `git-restore`](https://git-scm.com/docs/git-restore)
- [Git Documentation — `git-checkout`](https://git-scm.com/docs/git-checkout)

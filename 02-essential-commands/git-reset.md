[← git restore](./git-restore.md) | [Module 02](./README.md) | [Next: git rm →](./git-rm.md)

# `git reset`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Explain how `git reset` moves the current branch pointer (`HEAD`) backward or forward.
- Contrast `--soft`, `--mixed` (default), and `--hard` across Git's three trees (`HEAD`, Index, Working Directory).
- Recognize when `git reset` is reversible via `git reflog` vs. when `--hard` permanently destroys uncommitted work.
- Contrast `git reset` (rewrites local branch history) with [`git revert`](../06-advanced-git/git-revert.md) (adds a safe undo commit for shared branches).

---

## B. Prerequisites

- [git restore](./git-restore.md)
- [Module 01 — Git Workflow](../01-git-fundamentals/06-git-workflow.md)

---

## C. Conceptual Explanation

`git reset` moves the **current branch pointer** to a specified commit—most commonly to undo one or more recent **local, unpushed** commits.

Depending on which flag you pass, `git reset` optionally updates the Staging Area and Working Directory to match that target commit:

| Flag | Moves Branch Pointer (`HEAD`)? | Updates Staging Area (Index)? | Updates Working Directory? | Typical Use Case |
| :--- | :---: | :---: | :---: | :--- |
| `--soft` | Yes | **No** | **No** | Undo commit(s) while keeping all changes already staged (e.g., to squash or rewrite commit message) |
| `--mixed` *(default)* | Yes | **Yes** (matches target commit) | **No** | Undo commit(s) and unstage changes, keeping edits in Working Directory to re-stage selectively |
| `--hard` | Yes | **Yes** | **Yes** (**overwrites!**) | Completely discard recent commits *and* all tracked uncommitted edits |

### `git reset` vs. `git revert`

- **`git reset`** **moves the branch pointer backward**, removing commits from the branch's visible history (history rewrite). Safe **only** for local commits you have not shared.
- **`git revert`** creates a **new forward commit** that applies the inverse diff of a past commit. It preserves history and is the safe choice for shared/pushed branches (covered in [Module 06 — `git revert`](../06-advanced-git/git-revert.md)).

> **Safety Warning for `git reset --hard`:**
> - **What it changes:** Moves the branch pointer, resets `.git/index`, and **overwrites all tracked files in your Working Directory** to match the target commit.
> - **Reversible?** Previous **commits** remain recoverable locally for ~30–90 days via [`git reflog`](../06-advanced-git/git-reflog.md). **Uncommitted** Working Directory changes wiped by `--hard` are **NOT reversible**!
> - **When NOT to use it:** Never run `git reset` on commits already pushed to a shared branch (`main`), and never run `git reset --hard` while holding unsaved/uncommitted work you might want to keep.

---

## D. Internal Working

Suppose branch `main` points to `C3` (parent `C2`, parent `C1`), and you run `git reset <mode> HEAD~1`:

1. **Step 1 (all modes):** Git updates `.git/refs/heads/main` to `C2` (and records the previous value `C3` in `.git/logs/refs/heads/main` and `.git/logs/HEAD` for `reflog`). If `--soft`, Git stops right here!
2. **Step 2 (`--mixed` and `--hard`):** Git overwrites `.git/index` with the tree snapshot of `C2`. If `--mixed`, Git stops here—so any changes between `C2` and `C3` still exist in your Working Directory as unstaged modifications.
3. **Step 3 (`--hard` only):** Git also overwrites every tracked file in the Working Directory with `C2`'s tree snapshot.

---

## E. Visual Explanation

### Impact of `--soft`, `--mixed`, and `--hard` on the Three Trees

```mermaid
flowchart TD
    CMD["git reset [mode] HEAD~1 (Move main from C3 to C2)"]
    CMD --> SOFT["--soft: Move HEAD/main to C2 (Index & Working Dir keep C3 changes staged)"]
    CMD --> MIXED["--mixed (default): Move HEAD/main + reset Index to C2 (Working Dir keeps changes unstaged)"]
    CMD --> HARD["--hard: Move HEAD/main + reset Index + overwrite Working Dir to C2 (DESTRUCTIVE to uncommitted edits)"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git reset [--soft | --mixed | --hard] [<commit>]
git reset [<commit>] [--] <path>...    # Path form: resets Index entries only (prefer 'git restore --staged')
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > app.py && git add app.py && git commit -m "C1: baseline"
printf 'v2\n' > app.py && git add app.py && git commit -m "C2: experimental"

# Soft reset: undo C2, keep v2 staged
git reset --soft HEAD~1
git status -s
git log --oneline

# Recommit as C2b, then test --mixed
git commit -m "C2b: cleaner commit"
git reset --mixed HEAD~1
git status -s
cat app.py     # Working Directory still has v2!

cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
M  app.py
a1b2c3d C1: baseline
 M app.py
v2
```

Notice:
- After `--soft HEAD~1`, `git status -s` printed `M  app.py` (staged).
- After `--mixed HEAD~1`, `git status -s` printed ` M app.py` (unstaged), and `app.py` on disk still held `v2`.

### What Changed

The `main` pointer moved from `C2` back to `C1` without discarding the `v2` file contents on disk.

### Related Commands

- `git reflog`: Recover commits after an accidental `git reset --hard`.
- `git revert`: Undo a commit safely on a shared branch without rewriting history.

### Common Mistakes

- **Using `git reset --hard` when `--mixed` or `--soft` was enough:** Habits like typing `--hard` reflexively destroy uncommitted work needlessly.
- **Resetting commits already pushed to GitHub:** Creates diverging history with teammates and blocks normal `git push`.

---

## G. Practical Exercise

Complete **Exercise 02.9: Compare `--soft` and `--mixed` Safely** in [Module 02 Exercises](./exercises/README.md#exercise-029-compare---soft-and---mixed-safely).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| Accidentally ran `git reset --hard HEAD~1` and lost a committed feature | Branch pointer moved backward | Immediately run `git reflog`, find the previous commit hash, and run `git reset --hard <old-hash>` (see [Module 07 — Lost Commit](../07-disaster-recovery-lab/lost-commit.md)) |
| `git push` rejected after `git reset` | Local branch diverged from remote because history was rewritten | If branch is shared, do not force-push; re-sync or use `git revert` instead |

---

## I. Knowledge Check

Verify your answers in [Module 02 Answer Key](./exercises/answers.md#git-reset).

1. **Conceptual:** Which of the three trees (`HEAD`, Index, Working Directory) does each `git reset` mode (`--soft`, `--mixed`, `--hard`) modify?
2. **Multiple Choice:** You committed too early and want to undo the last local commit while keeping all its file changes **already staged** so you can quickly add one more line and recommit. Which command fits best?
   - A) `git reset --hard HEAD~1`
   - B) `git reset --soft HEAD~1`
   - C) `git restore HEAD~1`
   - D) `git rm --cached`
3. **Practical Task:** In a disposable repo with two commits, run `git reset --soft HEAD~1`, verify `git status -s`, then recommit with an improved message.

---

## References

- [Git Documentation — `git-reset`](https://git-scm.com/docs/git-reset)
- [Pro Git Book — Chapter 7.7: Git Tools - Reset Demystified](https://git-scm.com/book/en/v2/Git-Tools-Reset-Demystified)

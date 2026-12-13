[← Creating Branches](./creating-branches.md) | [Module 03](./README.md) | [Next: Merging Branches →](./merging-branches.md)

# Switching Branches

## A. Learning Objectives

After completing this lesson, you will be able to:

- Switch branches cleanly using `git switch` and jump back to the previous branch (`git switch -`).
- Compare **`git switch`** vs. **`git checkout`** clearly.
- Understand what happens when you switch branches with **uncommitted changes** in your Working Directory.
- Recognize **detached `HEAD`** and safely escape it or save work from it.

---

## B. Prerequisites

- [Creating Branches](./creating-branches.md)
- [Module 02 — `git restore`](../02-essential-commands/git-restore.md)

---

## C. Conceptual Explanation

Switching branches updates your Working Directory so you see the exact file snapshot at the tip of the target branch.

### `git switch` vs. `git checkout`

| Operation | Modern `git switch` | Legacy `git checkout` |
| :--- | :--- | :--- |
| Switch to existing branch `dev` | `git switch dev` | `git checkout dev` |
| Create & switch to `feat/x` | `git switch -c feat/x` | `git checkout -b feat/x` |
| Switch back to previous branch | `git switch -` | `git checkout -` |
| Inspect a commit (detached `HEAD`) | `git switch --detach <hash>` | `git checkout <hash>` |
| Overwrite a modified file | *(Refuses—use `git restore`)* | `git checkout -- <file>` |

Why prefer `git switch`? Because `git switch` **only switches branches**—you can never accidentally wipe a modified file due to a typo that happens to match a filename!

### Switching with Uncommitted Changes

- If your uncommitted edits touch files that are **identical** on both the current branch and target branch, Git carries your uncommitted edits along cleanly.
- If your uncommitted edits touch a file that **differs** between the two branches, Git **refuses to switch** so your uncommitted work is not overwritten! Commit them, `git stash` them, or discard them intentionally first.

---

## D. Internal Working

When you run `git switch target-branch`:

1. Git checks for conflicts between uncommitted local changes and files that differ between `HEAD` and `target-branch`.
2. Git updates `.git/index` and your Working Directory files so they match `target-branch`'s tree snapshot (while deleting files that existed only on the old branch and creating files from `target-branch`).
3. Git rewrites `.git/HEAD` to `ref: refs/heads/target-branch`.

If you run `git switch --detach <commit-hash>`, `.git/HEAD` receives the raw 40-character commit hash instead of a `ref:` pointer—entering **detached `HEAD`** state.

---

## E. Visual Explanation

### Normal Attached `HEAD` vs. Detached `HEAD`

```mermaid
flowchart LR
    subgraph Attached["Attached HEAD (Normal Branch Work)"]
        H1["HEAD"] -->|"ref: refs/heads/main"| M1["main"] --> C2A["C2"]
    end

    subgraph Detached["Detached HEAD (Inspecting Specific Commit)"]
        H2["HEAD"] -->|"raw hash C1"| C1B["C1"]
        M2["main"] --> C2B["C2"]
    end
```

If you create a new commit `C_exp` while detached, `HEAD` moves to `C_exp`, **but no branch points to `C_exp`**. Switching back to `main` leaves `C_exp` orphaned unless you create a branch there (`git switch -c save-work`)!

---

## F. Command Demonstrations

### Syntax

```bash
git switch <branch>
git switch -                    # Return to the previously checked-out branch
git switch --detach <commit>    # Inspect a specific commit in detached HEAD
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > app.txt && git add app.txt && git commit -m "C1: v1"
printf 'v2\n' > app.txt && git add app.txt && git commit -m "C2: v2"

# Inspect C1 in detached HEAD safely
git switch --detach HEAD~1
cat app.txt

# Save an experiment from detached HEAD into a real branch!
git switch -c rescue-experiment
git branch -v

# Jump back to main quickly
git switch -
git switch main
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
HEAD is now at 1a2b3c4 C1: v1
v1
Switched to a new branch 'rescue-experiment'
  main              9f8e7d6 C2: v2
* rescue-experiment 1a2b3c4 C1: v1
```

### What Changed

We inspected `C1` safely in detached `HEAD`, anchored a real branch (`rescue-experiment`) at that point, and switched back to `main`.

### Related Commands

- `git stash`: Temporarily shelve conflicting uncommitted edits before switching branches.

### Common Mistakes

- **Panicking in detached `HEAD`:** Nothing is broken! If you made no commits, simply run `git switch main`. If you *did* make commits while detached, run `git switch -c my-saved-work` before switching away.

---

## G. Practical Exercise

Complete **Exercise 03.3: Switch Branches, Trigger Dirty-Tree Protection, and Recover from Detached `HEAD`** in [Module 03 Exercises](./exercises/README.md#exercise-033-switch-branches-trigger-dirty-tree-protection-and-recover-from-detached-head).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `error: Your local changes to the following files would be overwritten by checkout` | Target branch modifies the same file you have uncommitted edits in | Commit on current branch, run `git stash`, or intentionally discard with `git restore` |
| `You are in 'detached HEAD' state` | Checked out a tag, remote branch (`origin/main`), or raw commit hash | Run `git switch main` to exit, or `git switch -c <new-branch>` to keep commits made there |

---

## I. Knowledge Check

Verify your answers in [Module 03 Answer Key](./exercises/answers.md#switching-branches).

1. **Conceptual:** Why does Git sometimes allow switching branches with uncommitted changes and sometimes block it?
2. **Multiple Choice:** You accidentally made two commits while in **detached `HEAD`** state. What is the cleanest way to save them before returning to `main`?
   - A) Run `git reset --hard main`
   - B) Run `git switch -c saved-commits`
   - C) Delete `.git/HEAD`
   - D) Run `git switch main` immediately
3. **Practical Task:** Enter detached `HEAD` at `HEAD~1`, create a commit, rescue it onto a branch with `git switch -c`, then switch back to `main`.

---

## References

- [Git Documentation — `git-switch`](https://git-scm.com/docs/git-switch)
- [Git Documentation — `git-checkout`](https://git-scm.com/docs/git-checkout)

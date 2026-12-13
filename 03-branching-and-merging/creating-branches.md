[← Understanding Branches](./understanding-branches.md) | [Module 03](./README.md) | [Next: Switching Branches →](./switching-branches.md)

# Creating Branches

## A. Learning Objectives

After completing this lesson, you will be able to:

- Create branches both from `HEAD` and from any historical commit.
- Create and switch to a branch in a single command (`git switch -c`).
- Apply clean, team-friendly branch naming conventions.
- Rename branches (`git branch -m`) and safely delete merged (`-d`) vs. unmerged (`-D`) branches.

---

## B. Prerequisites

- [Understanding Branches](./understanding-branches.md)

---

## C. Conceptual Explanation

Creating a branch establishes a dedicated workspace for one task—a feature, bug fix, documentation update, or experiment. Keeping each task on its own branch keeps `main` clean and makes Pull Requests easy to review.

### Branch Naming Conventions

Most teams use prefixes separated by `/` to categorize work:
- `feature/<short-desc>` (or `feat/...`) — e.g., `feature/oauth-login`
- `fix/<short-desc>` — e.g., `fix/null-header-crash`
- `docs/<short-desc>` — e.g., `docs/api-examples`
- `hotfix/<short-desc>` — urgent production patches

*(Avoid spaces, special shell characters, and vague names like `test2` or `my-branch`.)*

### Safe Deletion (`-d` vs. `-D`)

- **`git branch -d <branch>`** (lowercase `-d`): **Safe delete.** Git verifies that all commits on `<branch>` are already merged into your current branch (or upstream). If unmerged commits exist, Git aborts with an error so you don't accidentally lose work.
- **`git branch -D <branch>`** (uppercase `-D`): **Force delete.** Deletes the pointer immediately even if commits on it were never merged. Use only when intentionally discarding an abandoned experiment!

---

## D. Internal Working

- `git switch -c feat/ui` creates `.git/refs/heads/feat/ui` (creating the `feat/` directory under `.git/refs/heads/`!) pointing to the current `HEAD` commit, then updates `.git/HEAD` to `ref: refs/heads/feat/ui`.
- Note a subtle filesystem constraint: because `feat/ui` creates a directory named `feat/`, you **cannot** simultaneously have a branch named `feat` and another branch named `feat/ui` (a path cannot be both a file and a folder in `.git/refs/heads/`).
- `git branch -d feat/ui` unlinks `.git/refs/heads/feat/ui`—the commits themselves still exist in `.git/objects/` until garbage-collected later, though they become unreachable if `-D` was used on unmerged work.

---

## E. Visual Explanation

```mermaid
flowchart TD
    B["On branch main at C2"] -->|"git switch -c feat/search"| C["New branch feat/search created at C2 and HEAD attached"]
    C -->|"Commit C3"| D["feat/search moves to C3 (main stays at C2)"]
    D -->|"Merged back + git branch -d feat/search"| E["Pointer feat/search removed cleanly"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git branch <new-branch> [<start-point>]    # Create without switching
git switch -c <new-branch> [<start-point>] # Create AND switch immediately
git branch -m <old-name> <new-name>        # Rename a branch
git branch -d <branch>                     # Safe delete (must be merged)
git branch -D <branch>                     # Force delete (even if unmerged!)
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'base\n' > app.py && git add app.py && git commit -m "Initial commit"

# Create and switch immediately
git switch -c feat/greeting
printf 'hi\n' > greet.py && git add greet.py && git commit -m "Add greeting"

# Rename branch
git branch -m feat/greeting feat/hello
git branch -v

# Switch back to main and test safe delete (-d)
git switch main
git branch -d feat/hello || true   # Blocked because unmerged!
git branch -D feat/hello           # Force delete abandoned experiment
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
Switched to a new branch 'feat/greeting'
* feat/hello 4a2b8c1 Add greeting
  main       1f9e3d0 Initial commit
Switched to branch 'main'
error: the branch 'feat/hello' is not fully merged
hint: If you are sure you want to delete it, run 'git branch -D feat/hello'
Deleted branch feat/hello (was 4a2b8c1).
```

### What Changed

`feat/greeting` was created, renamed to `feat/hello`, protected from accidental deletion by `-d`, and intentionally deleted with `-D`.

### Related Commands

- `git checkout -b <name>`: Legacy equivalent of `git switch -c <name>`.

### Common Mistakes

- **Branching off the wrong branch:** `git switch -c feat/b` branches from *wherever `HEAD` currently is*. If you forgot to switch back to `main` first, `feat/b` will accidentally inherit commits from `feat/a`! Always check `git branch` or pass the start point explicitly: `git switch -c feat/b main`.
- **Trying to delete the branch you are currently on:** Git blocks deleting the active branch (`Cannot delete branch ... checked out`). Switch to `main` first.

---

## G. Practical Exercise

Complete **Exercise 03.2: Create, Rename, and Safely Delete Branches** in [Module 03 Exercises](./exercises/README.md#exercise-032-create-rename-and-safely-delete-branches).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `fatal: cannot lock ref 'refs/heads/feat/ui': 'refs/heads/feat' exists` | Tried creating `feat/ui` while branch `feat` already exists | Rename or delete `feat` first, or choose a distinct prefix |
| Accidentally ran `git branch -D` on a branch you needed | Pointer deleted before merging | Run `git reflog`, find the commit hash (`was <hash>` printed by Git!), and recreate with `git branch <name> <hash>` |

---

## I. Knowledge Check

Verify your answers in [Module 03 Answer Key](./exercises/answers.md#creating-branches).

1. **Conceptual:** Why can't Git simultaneously hold a branch named `release` and another branch named `release/v1`?
2. **Multiple Choice:** You are currently on `feat/a` and want to create a clean new branch `feat/b` starting from `main` (not `feat/a`). Which command does this in one step?
   - A) `git switch -c feat/b`
   - B) `git switch -c feat/b main`
   - C) `git branch -d main feat/b`
   - D) `git init -b feat/b`
3. **Practical Task:** Create an unmerged branch with 1 commit, switch to `main`, confirm `git branch -d` protects it, then clean up with `-D`.

---

## References

- [Git Documentation — `git-branch`](https://git-scm.com/docs/git-branch)
- [Git Documentation — `git-switch`](https://git-scm.com/docs/git-switch)

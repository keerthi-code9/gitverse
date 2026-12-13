[Module 06](./README.md) | [Next: git cherry-pick →](./git-cherry-pick.md)

# `git stash`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Temporarily shelve uncommitted Working Directory and Staging Area edits with `git stash push -m "..."`.
- Include untracked files safely with `-u` (`--include-untracked`) without losing newly created files.
- Contrast **`git stash pop`** vs. **`git stash apply`**, and turn a stash into a branch (`git stash branch`).
- Decide between **`git stash`** vs. **creating a temporary WIP commit**.

---

## B. Prerequisites

- [Module 03 — Switching Branches](../03-branching-and-merging/switching-branches.md)

---

## C. Conceptual Explanation

Suppose you are halfway through editing three files on `feat/dashboard` when a teammate asks you to switch to `main` immediately to check an urgent bug. Your changes aren't ready for a clean commit, and switching branches directly is blocked because your edits conflict with `main`.

`git stash` takes your dirty Working Directory + Index changes, packs them onto a hidden **stash stack**, and resets your Working Directory to a clean `HEAD` so you can switch branches freely. Later, you restore those edits with `git stash pop` (applies and removes from stack) or `git stash apply` (applies while keeping a backup on the stack).

### `git stash` vs. Creating a Temporary Commit

| Criterion | `git stash` | Temporary WIP Commit (`git commit -m "WIP"`) |
| :--- | :--- | :--- |
| **Speed for quick context switch** | Very fast (no branch history noise) | Fast, requires `git reset HEAD~1` (or `rebase -i`) later |
| **Visibility & safety across days** | Easy to forget old stashes (`stash@{4}`) and they **cannot** be pushed to GitHub | Visible in `git log`, tied to a specific branch, can be backed up by pushing to a private branch |
| **Best suited for** | Short interruptions (minutes–hours) before returning to the same task | End-of-day backup, multi-day pauses, or work you might switch machines to finish |

---

## D. Internal Working

Under the hood, `git stash` does **not** use magic outside Git's object model—it actually creates **2 (or 3 with `-u`) hidden commit objects**!
1. One commit records the **Staging Area (Index)** state.
2. One merge-like commit records the **Working Directory** state (pointing to both `HEAD` and the Index commit).
3. If `-u` is passed, a third commit records **untracked** files.

Git saves the latest stash pointer in **`.git/refs/stash`** and keeps older stashes in **`.git/logs/refs/stash`** (`stash@{0}`, `stash@{1}`, ...)!

> **Safety Warning for `git stash drop` / `git stash clear`:**
> - **What they change:** Remove stash entries from `.git/logs/refs/stash`.
> - **Reversible?** Once dropped or cleared, stashes disappear from `git stash list`! *(In emergencies, the dangling stash commit hash can sometimes be found via `git fsck --unreachable` before `git gc`, so avoid dropping stashes until you've verified your code is restored.)*

---

## E. Visual Explanation

```mermaid
flowchart LR
    DIRTY["Dirty Working Tree + Index"] -->|"git stash push -u -m msg"| CLEAN["Clean Working Tree (at HEAD)"]
    DIRTY -->|"Creates stash commits in"| STK["Stash Stack (refs/stash -> stash@{0})"]
    STK -->|"git stash apply (keeps stash)"| RESTORE["Edits reapplied"]
    STK -->|"git stash pop (applies + drops if no conflict)"| RESTORE
```

---

## F. Command Demonstrations

### Syntax

```bash
git stash push -m "description"       # Stash tracked edits with a clear label
git stash push -u -m "description"    # Also stash untracked new files!
git stash list                        # View stash stack
git stash show -p stash@{0}           # Inspect diff inside a stash
git stash pop                         # Apply stash@{0} and drop it (if clean)
git stash apply stash@{1}             # Apply specific stash WITHOUT dropping it
git stash branch new-feat stash@{0}   # Create a branch from stash (great if conflicts arise!)
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > app.py && git add app.py && git commit -m "Base"

# Half-finished work + new untracked file
printf 'v1 + wip\n' > app.py
printf 'draft helper\n' > helper.py
git stash push -u -m "wip: helper draft"
git status                            # Clean!
git stash list

# Restore on a new branch cleanly
git stash pop
git status -s
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
Saved working directory and index state On main: wip: helper draft
nothing to commit, working tree clean
stash@{0}: On main: wip: helper draft
M  app.py
?? helper.py
```

### What Changed

Both the modification to `app.py` and the untracked `helper.py` were temporarily stored in `stash@{0}`, cleaning the Working Directory, then cleanly restored via `git stash pop`.

### Common Mistakes

- **Running plain `git stash` expecting untracked new files to be saved:** Plain `git stash` ignores untracked files! Always pass `-u` (`--include-untracked`) when you created new files you want shelved.
- **Popping onto the wrong branch and hitting conflicts:** If `git stash pop` hits a conflict, Git intentionally **keeps** the stash on the stack so you don't lose work—use `git stash branch <new-branch>` if you want to isolate it cleanly.
- **Stashing with `--all` (`-a`) carelessly:** `--all` even stashes `.gitignore`d files like `node_modules/` or `.env`, which can be slow and messy. Stick to `-u` unless you truly need ignored files stashed.

---

## G. Practical Exercise

Complete **Exercise 06.1: Shelve Tracked + Untracked Work Safely** in [Module 06 Exercises](./exercises/README.md#exercise-061-shelve-tracked--untracked-work-safely).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `git stash pop` left conflict markers and didn't drop `stash@{0}` | Current branch conflicts with stashed edits | Resolve conflicts normally, or abort and run `git stash branch rescue-stash` |
| Stashed a new file without `-u`, file remained in Working Directory | Default `git stash` skips untracked files | Run `git stash push -u -m "..."` next time |

---

## I. Knowledge Check

Verify your answers in [Module 06 Answer Key](./exercises/answers.md#git-stash).

1. **Conceptual:** When is creating a temporary WIP commit on a private branch safer than leaving work in `git stash` for several weeks?
2. **Multiple Choice:** Which flag tells `git stash push` to also include **untracked** new files?
   - A) `--tracked`
   - B) `-u` (`--include-untracked`)
   - C) `--force`
   - D) `--soft`
3. **Practical Task:** Stash both a modified file and a new untracked file using `-u -m`, inspect `git stash list` and `git stash show -p`, then pop it back cleanly.

---

## References

- [Git Documentation — `git-stash`](https://git-scm.com/docs/git-stash)

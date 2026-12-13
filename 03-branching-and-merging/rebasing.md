[← Merge Conflicts](./merge-conflicts.md) | [Module 03](./README.md) | [Next: Module 04 →](../04-github-and-remote-repositories/README.md)

# Rebasing

## A. Learning Objectives

After completing this lesson, you will be able to:

- Explain what `git rebase` does conceptually and internally (replaying commits onto a new base).
- Compare **`git merge`** vs. **`git rebase`** across history clarity, traceability, and conflict handling.
- Apply the **Golden Rule of Rebasing**: never rebase commits that have already been pushed to a shared branch.
- Continue (`--continue`), skip (`--skip`), or safely cancel (`--abort`) a rebase that hits conflicts.

---

## B. Prerequisites

- [Merging Branches](./merging-branches.md)
- [Merge Conflicts](./merge-conflicts.md)

---

## C. Conceptual Explanation

Suppose you branched `feat/search` from `main` on Monday. By Wednesday, teammates merged three commits into `main`. You want your feature branch up to date with `main` before opening a Pull Request.

You have two choices:
1. **`git merge main` (into `feat/search`):** Preserves exact chronological topology and creates a merge commit tying `main` into `feat/search`.
2. **`git rebase main` (while on `feat/search`):** Takes your `feat/search` commits, temporarily sets them aside, moves `feat/search` to the tip of `main`, and **replays** your commits one by one on top—creating a clean, straight-line history!

### `git merge` vs. `git rebase`

| Aspect | `git merge` | `git rebase` |
| :--- | :--- | :--- |
| **History shape** | Preserves true branching & merge commits | Linear, sequential history |
| **Rewrites commit hashes?** | **No** (existing commits untouched) | **Yes** (replayed commits get brand-new hashes!) |
| **Safe on shared/public branches?** | **Yes** | **No** (breaks teammates' histories) |
| **Conflict resolution** | Resolve all conflicts once in one merge commit | May need to resolve per replayed commit |
| **Best suited for** | Integrating finished PRs into `main`; updating shared branches | Cleaning up your own **local/private** feature branch before review |

> **The Golden Rule of Rebasing:**
> **Never rebase commits that exist outside your local machine on a shared branch.** Because rebase generates brand-new commit hashes, rebasing shared history forces collaborators into messy duplicate commits and sync errors.

---

## D. Internal Working

When you are on `feat` (commits `F1`, `F2` branched from `C1`) and run `git rebase main` (where `main` is at `C3`):

1. Git finds the commits unique to `feat` (`main..feat` = `F1`, `F2`).
2. Git detaches `HEAD` to `C3` (`main`).
3. Git applies the diff of `F1` onto `C3` and creates a **new commit `F1'`** (new parent `C3`, new committer timestamp, **new hash**!).
4. Git applies the diff of `F2` onto `F1'` and creates **`F2'`**.
5. Git moves the `feat` branch pointer from `F2` to `F2'` and reattaches `HEAD` to `feat`.

Notice that the old commits `F1` and `F2` were not destroyed immediately—they still sit in `.git/objects/` and `.git/reflog` until garbage collection!

---

## E. Visual Explanation

### Merge vs. Rebase

```mermaid
flowchart LR
    subgraph Before["Before Integration"]
        C1["C1"] <--"parent"-- C2["C2 (main)"]
        C1 <--"parent"-- F1["F1 (feat)"]
    end

    subgraph AfterMerge["Option A: git merge feat (from main)"]
        M_C1["C1"] <-- M_C2["C2"]
        M_C1 <-- M_F1["F1"]
        M_C2 <-- M1["Merge M1 (main)"]
        M_F1 <-- M1
    end

    subgraph AfterRebase["Option B: git rebase main (from feat)"]
        R_C1["C1"] <-- R_C2["C2 (main)"]
        R_C2 <-- R_F1P["F1' (new hash, feat)"]
    end
```

---

## F. Command Demonstrations

### Syntax

```bash
git switch feat/my-branch
git rebase main
git rebase --continue   # After resolving a conflict during rebase
git rebase --abort      # Cancel rebase and restore branch to exact pre-rebase commit
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'base\n' > app.txt && git add app.txt && git commit -m "C1: base"

git switch -c feat/ui
printf 'button\n' > ui.txt && git add ui.txt && git commit -m "F1: add button"

git switch main
printf 'docs\n' > README.md && git add README.md && git commit -m "C2: add README"

# Rebase feat/ui onto updated main
git switch feat/ui
git log --oneline -1              # Hash BEFORE rebase
git rebase main
git log --oneline --graph --all   # Linear history; F1' has a NEW hash!

# Optional: now main can fast-forward cleanly!
git switch main
git merge feat/ui
git log --oneline --graph
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
3b9c1a0 F1: add button
Successfully rebased and updated refs/heads/feat/ui.
* 8f4e2d1 (HEAD -> feat/ui) F1: add button
* 5a7c9e0 (main) C2: add README
* 1c2d3e4 C1: base
Updating 5a7c9e0..8f4e2d1
Fast-forward
```

Notice `F1`'s hash changed (`3b9c1a0` → `8f4e2d1`), history became linear, and `main` fast-forwarded cleanly!

### What Changed

`feat/ui` was replayed onto `C2` (`5a7c9e0`), creating commit `8f4e2d1`.

### Related Commands

- `git rebase -i <base>`: Interactive rebase to reorder, squash, or reword commits (covered in [Module 06 — Interactive Rebase](../06-advanced-git/interactive-rebase.md)).
- `git pull --rebase`: Fetch remote changes and rebase local unpushed commits cleanly on top.

### Common Mistakes

- **Rebasing `main` onto `feat` instead of `feat` onto `main`:** Always check `git branch` first! You run `git rebase main` *while checked out on `feat`*.
- **Running `git push` after rebasing an already-pushed private PR branch without `--force-with-lease`:** Plain `git push` rejects rewritten history; if it is strictly your own private PR branch, use `--force-with-lease` (never blindly `--force` on shared branches).

---

## G. Practical Exercise

Complete **Exercise 03.6: Linearize Feature History with `git rebase`** in [Module 03 Exercises](./exercises/README.md#exercise-036-linearize-feature-history-with-git-rebase).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| Rebase stops mid-way with `CONFLICT` | Replayed commit clashes with new `main` commits | Fix markers, run `git add <file>`, then `git rebase --continue` (do NOT run `git commit`!) |
| Rebase goes wrong and feels confusing | Multiple conflicts or wrong target branch | Run `git rebase --abort`—restores your branch completely to pre-rebase state |

---

## I. Knowledge Check

Verify your answers in [Module 03 Answer Key](./exercises/answers.md#rebasing).

1. **Conceptual:** Why do replayed commits get **different commit hashes** after `git rebase` even if the file diff looks identical?
2. **Multiple Choice:** Why should you **never** rebase commits already pushed to a shared `main` branch?
   - A) `git rebase` deletes `.gitignore`
   - B) Rebasing rewrites commit hashes, causing teammates' branches to diverge and duplicate commits
   - C) GitHub forbids linear history
   - D) `git rebase` disables SSH keys
3. **Multiple Choice:** During a rebase conflict, after editing and running `git add <file>`, what command continues the rebase?
   - A) `git commit -m "fix"`
   - B) `git rebase --continue`
   - C) `git merge --continue`
   - D) `git switch main`
4. **Practical Task:** In a disposable repo where `main` and `feat` diverged, rebase `feat` onto `main` and verify `main` can then fast-forward merge `feat`.

---

## References

- [Git Documentation — `git-rebase`](https://git-scm.com/docs/git-rebase)
- [Pro Git Book — Chapter 3.6: Git Branching - Rebasing](https://git-scm.com/book/en/v2/Git-Branching-Rebasing)

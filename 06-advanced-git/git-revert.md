[← git reflog](./git-reflog.md) | [Module 06](./README.md) | [Next: git tags →](./git-tags.md)

# `git revert`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Undo a commit safely on a **shared branch** using `git revert`.
- Clearly contrast **`git reset`** vs. **`git revert`**.
- Revert a **merge commit** properly by specifying the mainline parent (`-m 1`).

---

## B. Prerequisites

- [Module 02 — `git reset`](../02-essential-commands/git-reset.md)
- [Module 03 — Merging Branches](../03-branching-and-merging/merging-branches.md)

---

## C. Conceptual Explanation

Suppose you merged a feature into `main` and pushed it to GitHub. Two hours later, monitoring shows that commit `C3` introduced a bug in production.

If you used `git reset --hard HEAD~1` on `main`, you would **rewrite shared history**, breaking every teammate's local clone and being blocked by branch protection!

Instead, **`git revert <commit>`** creates a **brand-new forward commit** whose diff is the exact inverse of `<commit>`:
- Lines added in `C3` are removed in `R1`.
- Lines deleted in `C3` are restored in `R1`.
- History moves **forward**, so `git push origin main` works smoothly with zero force-pushing!

### `git reset` vs. `git revert`

| Aspect | `git reset` | `git revert` |
| :--- | :--- | :--- |
| **How it undoes** | Moves branch pointer backward (erases commit from branch history) | Adds a **new** commit applying the opposite changes |
| **Rewrites history?** | **Yes** | **No** (append-only, safe!) |
| **Safe on pushed / shared branches?** | **No** | **Yes** |
| **Can undo an older commit in the middle of history?** | Removes everything after it too | **Yes**—targets a single commit cleanly |

---

## D. Internal Working

When you run `git revert C3`:
1. Git computes the diff from `C3^` (C3's parent) → `C3`, inverts it (`C3` → `C3^`), and performs a 3-way merge onto current `HEAD`.
2. Git creates a new commit `R1` titled `Revert "<original subject>"` with `This reverts commit <full-hash>.` in the body.
3. For a **merge commit** `M1` (which has **two** parents: parent `1` = `main` before merge, parent `2` = `feat`), Git cannot guess which parent line you want to keep—you must pass **`-m 1`** to tell Git *"keep mainline parent 1 and undo everything brought in from parent 2."*

*(Caveat to remember: if you revert a feature merge on `main` and later fix the feature branch and re-merge it, you must revert the revert first or cherry-pick/rebase, because `main` already considers the old feature commits ancestors!)*

---

## E. Visual Explanation

### `git reset` (Rewrites History) vs. `git revert` (Safe Forward Undo)

```mermaid
flowchart LR
    subgraph Reset["git reset --hard C2 (Unsafe if C3 was pushed)"]
        RC1["C1"] <-- RC2["C2 (HEAD -> main)"]
    end

    subgraph Revert["git revert C3 (Safe for shared branches)"]
        VC1["C1"] <-- VC2["C2"] <-- VC3["C3 (buggy)"] <-- VR1["R1: Revert C3 (HEAD -> main)"]
    end
```

---

## F. Command Demonstrations

### Syntax

```bash
git revert <commit>              # Create inverse commit immediately (opens editor unless --no-edit)
git revert --no-edit <commit>    # Use default "Revert ..." message without opening editor
git revert -n <commit>           # Stage inverse changes without committing yet
git revert -m 1 <merge-commit>   # Revert a merge commit relative to mainline parent #1
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'line 1\n' > app.txt && git add app.txt && git commit -m "C1: stable"
printf 'line 2 buggy\n' >> app.txt && git add app.txt && git commit -m "C2: introduce bug"
printf 'line 3 ok\n' >> docs.txt && git add docs.txt && git commit -m "C3: add docs"

# Revert C2 (in the middle of history!) safely without losing C3
git revert --no-edit HEAD~1
cat app.txt
cat docs.txt
git log --oneline
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
[main 7e4a2b1] Revert "C2: introduce bug"
 1 file changed, 1 deletion(-)
line 1
line 3 ok
7e4a2b1 (HEAD -> main) Revert "C2: introduce bug"
9c1d3e5 C3: add docs
5b8a7f0 C2: introduce bug
1a2b3c4 C1: stable
```

### What Changed

`C2`'s buggy line was cleanly removed in new commit `7e4a2b1`, while `C3` (`docs.txt`) remained completely intact and history moved strictly forward.

### Common Mistakes

- **Forgetting `-m 1` on a merge commit:** Fails with `error: commit ... is a merge but no -m option was given`. Inspect `git show <merge-hash>` to confirm parent 1 is your mainline (`main`) and pass `git revert -m 1 <merge-hash>`.

---

## G. Practical Exercise

Complete **Exercise 06.4: Revert a Buggy Commit in the Middle of Shared History** in [Module 06 Exercises](./exercises/README.md#exercise-064-revert-a-buggy-commit-in-the-middle-of-shared-history).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `CONFLICT` during `git revert` | Later commits edited the same lines as the commit being reverted | Edit conflict markers, `git add <file>`, run `git revert --continue` (or `git revert --abort` to cancel) |
| `error: commit ... is a merge but no -m option was given` | Target commit has 2+ parents | Pass `-m 1` (almost always parent 1 = receiving branch like `main`) |

---

## I. Knowledge Check

Verify your answers in [Module 06 Answer Key](./exercises/answers.md#git-revert).

1. **Conceptual:** Why is `git revert` preferred over `git reset` once a commit has been pushed to `main`?
2. **Multiple Choice:** Why does reverting a **merge commit** require `-m 1`?
   - A) To delete branch 1 automatically
   - B) A merge commit has multiple parents, so Git needs to know which parent represents the mainline to revert back toward
   - C) To force-push afterward
   - D) To skip commit messages
3. **Practical Task:** In a disposable repo with 3 commits, revert commit #2 using `--no-edit` and verify commit #3 stays intact.

---

## References

- [Git Documentation — `git-revert`](https://git-scm.com/docs/git-revert)

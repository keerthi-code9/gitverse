[← git stash](./git-stash.md) | [Module 06](./README.md) | [Next: git reflog →](./git-reflog.md)

# `git cherry-pick`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Copy a specific commit from one branch onto your current branch using `git cherry-pick`.
- Use `-x` to record the original source commit hash when backporting bug fixes to release branches.
- Resolve cherry-pick conflicts (`--continue`) or cancel cleanly (`--abort`).

---

## B. Prerequisites

- [Module 03 — Merging Branches](../03-branching-and-merging/merging-branches.md)

---

## C. Conceptual Explanation

Sometimes you need **just one specific commit** from another branch without merging the whole branch. For example:
- A developer fixed a critical crash inside a larger unfinished `feat/v2-redesign` branch, and you need *only* that bug-fix commit on `main` or `release/1.x` right now.
- You accidentally committed a fix onto the wrong branch and want to copy it onto the right branch.

`git cherry-pick <commit-hash>` takes the diff introduced by `<commit-hash>` and applies it as a **brand-new commit** on top of your current `HEAD`.

---

## D. Internal Working

Suppose commit `F2` on `feat` has parent `F1`. When you stand on `main` (`C3`) and run `git cherry-pick F2`:
1. Git performs a three-way merge using `F1` (parent of `F2`) as the base, `C3` (`HEAD`) as ours, and `F2` as theirs.
2. If no conflicts occur, Git writes a **new commit `F2'`** whose parent is `C3`, keeping `F2`'s original author and message—**with a brand-new commit hash**!
3. If `-x` is passed (`git cherry-pick -x F2`), Git appends `(cherry picked from commit <full-hash>)` to the commit message for auditability.

---

## E. Visual Explanation

```mermaid
flowchart LR
    C1["C1"] <-- C2["C2 (main)"]
    C1 <-- F1["F1 (unfinished feature)"] <-- F2["F2 (critical bug fix)"] <-- F3["F3 (feat)"]
    C2 <-- F2P["F2' (cherry-picked onto main, new hash)"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git cherry-pick <commit-hash>
git cherry-pick -x <commit-hash>     # Append source hash note (great for release backports)
git cherry-pick -n <commit-hash>     # Apply diff to Working Tree/Index without auto-committing
git cherry-pick --continue / --abort
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > app.py && git add app.py && git commit -m "C1: base"

git switch -c feat/redesign
printf 'wip\n' > ui.py && git add ui.py && git commit -m "F1: unfinished UI"
printf 'fix=true\n' > fix.py && git add fix.py && git commit -m "F2: critical bug fix"
FIX_HASH=$(git rev-parse HEAD)

# Switch to main and grab ONLY F2 (without F1!)
git switch main
git cherry-pick -x "$FIX_HASH"
git log --oneline -2
git show --no-patch HEAD
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
[main 8e2c4a1] F2: critical bug fix
 Author: Your Name <you@example.com>
 Date: ...
 1 file changed, 1 insertion(+)
 create mode 100644 fix.py
8e2c4a1 (HEAD -> main) F2: critical bug fix
a1b2c3d C1: base
    F2: critical bug fix

    (cherry picked from commit 5d9f3e2...)
```

### What Changed

`main` gained `fix.py` (`8e2c4a1`) without pulling in the unfinished `ui.py` (`F1`), and `-x` documented the original commit hash.

### Common Mistakes

- **Overusing `cherry-pick` instead of merging:** Copying the same commits repeatedly across branches creates duplicate commit hashes (`F2` and `F2'`), which can confuse future merges if they touch adjacent lines. Prefer `git merge` for normal feature integration, reserving `cherry-pick` for targeted hotfixes and backports.

---

## G. Practical Exercise

Complete **Exercise 06.2: Backport a Single Bug Fix with `git cherry-pick -x`** in [Module 06 Exercises](./exercises/README.md#exercise-062-backport-a-single-bug-fix-with-git-cherry-pick--x).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `CONFLICT` during `git cherry-pick` | Chosen commit modifies lines different on `HEAD` | Edit markers, `git add <file>`, run `git cherry-pick --continue` (or `--abort` to cancel) |
| `The previous cherry-pick is now empty` | Those exact changes are already present on current branch | Run `git cherry-pick --skip` |

---

## I. Knowledge Check

Verify your answers in [Module 06 Answer Key](./exercises/answers.md#git-cherry-pick).

1. **Conceptual:** Does `git cherry-pick` reuse the exact same commit hash on the target branch? Why or why not?
2. **Multiple Choice:** Why is `-x` recommended when cherry-picking a fix from `main` onto a `release/1.x` branch?
   - A) It skips conflict checks
   - B) It appends `(cherry picked from commit <hash>)` to trace back to the original commit
   - C) It deletes the commit from `main`
   - D) It pushes automatically to GitHub
3. **Practical Task:** Cherry-pick a single commit from an unmerged feature branch onto `main` using `-x` in a disposable repo.

---

## References

- [Git Documentation — `git-cherry-pick`](https://git-scm.com/docs/git-cherry-pick)

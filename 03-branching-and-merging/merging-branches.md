[← Switching Branches](./switching-branches.md) | [Module 03](./README.md) | [Next: Merge Conflicts →](./merge-conflicts.md)

# Merging Branches

## A. Learning Objectives

After completing this lesson, you will be able to:

- Integrate a feature branch back into a target branch using `git merge`.
- Distinguish **Fast-Forward merges** from **Three-Way merges** and predict which one Git will perform.
- Use `--no-ff` intentionally when teams want an explicit merge commit preserving feature-branch history.

---

## B. Prerequisites

- [Switching Branches](./switching-branches.md)

---

## C. Conceptual Explanation

Once work on `feat/login` is tested and complete, you want to integrate those changes back into `main`. `git merge <source-branch>` always merges `<source-branch>` **into the branch you currently have checked out**.

Git chooses one of two merge strategies automatically depending on the shape of the DAG:

1. **Fast-Forward Merge:** Possible when `main` has **not** received any new commits since `feat/login` branched off. Because `main` is a direct ancestor of `feat/login`, Git simply slides the `main` pointer forward to match `feat/login`—no merge commit is needed!
2. **Three-Way Merge:** Required when **both** `main` and `feat/login` have new commits since their common ancestor (*merge base*). Git compares three snapshots—the **common ancestor**, **`main` tip**, and **`feat/login` tip**—and creates a brand-new **merge commit** having **two parents**.

### When to Force a Merge Commit (`--no-ff`)

Even when a fast-forward is possible, many teams pass `git merge --no-ff feat/login` (similar to GitHub's "Create a merge commit" button) so history explicitly records *when* the feature branch was integrated and makes reverting the entire feature (`git revert -m 1`) straightforward.

---

## D. Internal Working

### Fast-Forward
`main` = `C2`, `feat` = `C4` (`C4 → C3 → C2`). Merge base of `(C2, C4)` is `C2` itself. Git updates `.git/refs/heads/main` to `C4`, updates Index and Working Directory, and finishes without creating any new commit object.

### Three-Way Merge
`main` = `C3` (parent `C2`), `feat` = `C4` (parent `C2`). Merge base is `C2`.
1. Git diffs `C2 → C3` (changes on `main`) and `C2 → C4` (changes on `feat`).
2. If changes touch different files or non-overlapping lines, Git combines both diffs automatically.
3. Git writes a new tree and creates merge commit `M1` with **two** `parent` lines (`parent C3` and `parent C4`), then advances `main` to `M1`.

---

## E. Visual Explanation

### 1. Fast-Forward Merge

```mermaid
flowchart LR
    subgraph Before["Before Fast-Forward (main has no new commits)"]
        C1A["C1"] <--"parent"-- C2A["C2 (main)"]
        C2A <--"parent"-- C3A["C3"]
        C3A <--"parent"-- C4A["C4 (feat)"]
    end

    subgraph After["After Fast-Forward (main pointer slides to C4)"]
        C1B["C1"] <--"parent"-- C2B["C2"]
        C2B <--"parent"-- C3B["C3"]
        C3B <--"parent"-- C4B["C4 (main, feat)"]
    end
```

### 2. Three-Way Merge

```mermaid
flowchart LR
    C1["C1"] <--"parent"-- C2["C2 (Merge Base)"]
    C2 <--"parent"-- C3["C3 (main before merge)"]
    C2 <--"parent"-- C4["C4 (feat)"]
    C3 <--"parent 1"-- M1["M1 (Merge Commit, HEAD -> main)"]
    C4 <--"parent 2"-- M1
```

---

## F. Command Demonstrations

### Syntax

```bash
git switch main
git merge <source-branch>          # Fast-forward if possible, else 3-way merge
git merge --no-ff <source-branch>  # Always create a merge commit
git merge --ff-only <source-branch># Succeed ONLY if fast-forward is possible
```

### Reproducible Example (Disposable Directory — Three-Way Merge)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'line 1\n' > app.txt && git add app.txt && git commit -m "C1: base"

# Feature branch adds a new file
git switch -c feat/docs
printf '# Docs\n' > README.md && git add README.md && git commit -m "C2: add README"

# Meanwhile main also advances independently
git switch main
printf 'line 2\n' >> app.txt && git add app.txt && git commit -m "C3: update app"

# Three-way merge into main
git merge feat/docs -m "Merge feat/docs into main"
git log --oneline --graph --all
git branch -d feat/docs
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
Merge made by the 'ort' strategy.
 README.md | 1 +
 1 file changed, 1 insertion(+)
 create mode 100644 README.md
*   9d4e2a1 (HEAD -> main) Merge feat/docs into main
|\
| * 5c1b7e0 (feat/docs) C2: add README
* | 3a8f4d2 C3: update app
|/
* 1e2c3b4 C1: base
Deleted branch feat/docs (was 5c1b7e0).
```

### What Changed

Because `main` and `feat/docs` diverged at `C1` without overlapping edits, Git's `ort` merge strategy created merge commit `9d4e2a1` with two parents (`3a8f4d2` and `5c1b7e0`). Afterward, `git branch -d feat/docs` safely deleted the merged branch pointer.

### Related Commands

- `git merge-base <b1> <b2>`: Prints the common ancestor commit hash.
- `git branch --merged`: Lists branches already merged into the current branch.

### Common Mistakes

- **Merging in the wrong direction:** Always `git switch` to the **receiving** branch (`main`) first, then run `git merge feat/docs`.
- **Forgetting to clean up merged branches:** Leaving dozens of old merged branches clutters `git branch`. Delete merged feature branches with `git branch -d`.

---

## G. Practical Exercise

Complete **Exercise 03.4: Fast-Forward vs. Three-Way Merge** in [Module 03 Exercises](./exercises/README.md#exercise-034-fast-forward-vs-three-way-merge).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `fatal: Not possible to fast-forward, aborting.` | Used `--ff-only` when branches diverged | Either run regular `git merge` (3-way) or rebase the feature branch first |
| Merge opened an editor asking for a commit message | Default 3-way merge opens your configured editor for the merge commit message | Save and close the editor (or pass `-m "..."` / `--no-edit`) |

---

## I. Knowledge Check

Verify your answers in [Module 03 Answer Key](./exercises/answers.md#merging-branches).

1. **Conceptual:** Under what exact DAG condition can Git perform a **fast-forward** merge instead of a **three-way** merge?
2. **Multiple Choice:** Why is a **three-way merge** named "three-way" instead of "two-way"?
   - A) It requires three developers to approve
   - B) It compares three snapshots: the common ancestor (merge base) plus both branch tips
   - C) It creates three separate merge commits
   - D) It only merges up to three files
3. **Practical Task:** Perform a fast-forward merge in one disposable repo and a three-way merge in another, viewing both with `git log --oneline --graph`.

---

## References

- [Git Documentation — `git-merge`](https://git-scm.com/docs/git-merge)
- [Pro Git Book — Chapter 3.2: Git Branching - Basic Branching and Merging](https://git-scm.com/book/en/v2/Git-Branching-Basic-Branching-and-Merging)

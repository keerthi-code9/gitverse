[← git init](./git-init.md) | [Module 02](./README.md) | [Next: git add →](./git-add.md)

# `git status`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Read both standard (`git status`) and short (`git status -s` / `-sb`) output formats fluently.
- Interpret the two status columns (Index vs. `HEAD`, and Working Tree vs. Index).
- Spot untracked, staged, unstaged, and partially staged (`MM` / `AM`) files immediately.

---

## B. Prerequisites

- [git init](./git-init.md)
- [Module 01 — Working Directory](../01-git-fundamentals/03-working-directory.md)

---

## C. Conceptual Explanation

`git status` is your **dashboard command**. It tells you:
1. Which branch you are on (or whether `HEAD` is detached).
2. Whether your local branch is ahead/behind a tracked remote branch.
3. Which changes are **staged** (ready for the next commit).
4. Which tracked files are **modified** in your Working Directory but not staged.
5. Which **untracked** files exist (excluding files matched by `.gitignore`).

Running `git status` frequently is one of the best habits in software engineering—it is 100% read-only and prevents surprises before committing, switching branches, or merging.

---

## D. Internal Working

`git status` performs two tree comparisons simultaneously:
1. **`HEAD` tree vs. `.git/index`:** Produces `"Changes to be committed"` (Column 1 in `-s` format).
2. **`.git/index` vs. Working Directory:** Produces `"Changes not staged for commit"` and `"Untracked files"` (Column 2 in `-s` format).

To avoid hashing every file on disk every time, Git checks file `mtime` and byte size cached in `.git/index`, only reading and hashing files whose metadata changed.

---

## E. Visual Explanation

### Reading `git status -s` Two-Column Codes

```mermaid
flowchart LR
    HEAD["HEAD (Last Commit)"] -->|"Column 1 (X): Staged changes"| IDX["Staging Area (.git/index)"]
    IDX -->|"Column 2 (Y): Unstaged changes"| WD["Working Directory"]
```

| Code (`XY`) | Meaning |
| :--- | :--- |
| `A ` | New file staged in Index |
| `M ` | Tracked file modified and staged |
| ` M` | Tracked file modified in Working Directory, not staged |
| `MM` | Modified, staged, and then modified *again* in Working Directory |
| `D ` | Deletion staged in Index |
| `??` | Untracked file |
| `!!` | Ignored file (shown only with `--ignored`) |

---

## F. Command Demonstrations

### Syntax

```bash
git status [-s | --short] [-b | --branch] [-u | --untracked-files=<mode>] [--ignored]
```

- `-s` / `--short`: Compact two-column output.
- `-b` / `--branch`: Include branch and upstream tracking info in short format.
- `--ignored`: Also display files ignored by `.gitignore`.

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > file.txt
git add file.txt && git commit -m "Initial commit"

printf 'v2\n' > file.txt
git add file.txt
printf 'v3\n' > file.txt          # Edited AGAIN after staging!
printf 'new\n' > extra.txt

git status -sb
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
## main
MM file.txt
?? extra.txt
```

Notice `MM file.txt`! Column 1 (`M`) shows `v1 -> v2` is staged, while Column 2 (`M`) shows `v2 -> v3` is unstaged in the Working Directory.

### What Changed

Nothing changed—`git status` is purely diagnostic.

### Related Commands

- `git diff`: Inspect the line-by-line details behind `M` states.

### Common Mistakes

- **Running `git commit` when seeing `MM`:** Only the staged version (`v2`) will be committed, leaving `v3` uncommitted. Always re-run `git add` if you edited a file after staging it.

---

## G. Practical Exercise

Complete **Exercise 02.2: Decode `git status -sb` Output** in [Module 02 Exercises](./exercises/README.md#exercise-022-decode-git-status--sb-output).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `fatal: not a git repository (or any of the parent directories): .git` | Terminal is outside any Git repository | `cd` into your repository directory |
| File not appearing in `git status` | Matched by `.gitignore` or `.git/info/exclude` | Check with `git status --ignored` or `git check-ignore -v <file>` |

---

## I. Knowledge Check

Verify your answers in [Module 02 Answer Key](./exercises/answers.md#git-status).

1. **Conceptual:** What do the two character columns in `git status -s` compare?
2. **Multiple Choice:** What does `M  app.py` (with `M` in column 1 and a space in column 2) mean?
   - A) `app.py` has unstaged edits only
   - B) `app.py` is untracked
   - C) `app.py` is modified and all edits are staged for commit
   - D) `app.py` was deleted
3. **Practical Task:** Create an `AM` status (`A` in column 1, `M` in column 2) in a disposable repo and verify it with `git status -s`.

---

## References

- [Git Documentation — `git-status`](https://git-scm.com/docs/git-status)

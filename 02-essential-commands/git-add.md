[← git status](./git-status.md) | [Module 02](./README.md) | [Next: git commit →](./git-commit.md)

# `git add`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Stage individual files, directories, patterns, and interactive hunks (`git add -p`).
- Distinguish `git add .`, `git add -u`, and `git add -A`.
- Avoid staging unintended build outputs, logs, or secrets.

---

## B. Prerequisites

- [git status](./git-status.md)
- [Module 01 — Staging Area](../01-git-fundamentals/04-staging-area.md)

---

## C. Conceptual Explanation

`git add` promotes snapshots from your Working Directory into the Staging Area (Index). Beginners often think `git add` only means "add a brand-new file," when in fact it means **"stage the current contents of this path for the next commit"**—whether the file is brand-new, modified, or deleted!

### Staging Modes Compared

| Command | Stages New Files? | Stages Modifications? | Stages Deletions? | Scope |
| :--- | :---: | :---: | :---: | :--- |
| `git add <file>` | Yes | Yes | Yes (if `<file>` deleted) | Specific file/folder |
| `git add .` | Yes | Yes | Yes | Current directory & subdirectories |
| `git add -u` | **No** | Yes | Yes | Already-tracked files only |
| `git add -A` | Yes | Yes | Yes | Entire repository regardless of current subfolder |
| `git add -p` | **No** | Interactive hunks | No | Hunk-by-hunk inside tracked files |

---

## D. Internal Working

When `git add <file>` executes:
1. Git checks `.gitignore` rules (unless `-f` is forced for an ignored file).
2. Git reads the Working Directory bytes of `<file>`, prepends the blob header (`blob <size>\0`), hashes and zlib-compresses it, and writes the **blob object** to `.git/objects/`.
3. Git updates `.git/index` so `<file>` points to that new blob hash.

When you use `git add -p` (patch mode) and accept only *some* hunks of a file, Git constructs a temporary in-memory patched version of the file containing **only** your accepted hunks, hashes *that* as a blob in `.git/objects/`, and points `.git/index` to it—while leaving your Working Directory untouched!

---

## E. Visual Explanation

```mermaid
flowchart TD
    WD["Working Directory File (Hunk 1 + Hunk 2)"] -->|"git add -p (stage Hunk 1 only)"| IDX["Index (.git/index -> Blob with Hunk 1)"]
    WD -->|"Hunk 2 remains"| UNSTAGED["Unstaged Diff in Working Directory"]
    IDX -->|"git commit"| CMT["Commit Snapshot (contains Hunk 1 only)"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git add [<options>] [--] <pathspec>...
```

- `-p` / `--patch`: Interactively choose hunks (`y` = yes, `n` = no, `s` = split into smaller hunks, `q` = quit).
- `-u` / `--update`: Stage modified and deleted tracked files only (ignores untracked files).
- `-A` / `--all`: Stage all changes across the entire repository.
- `-n` / `--dry-run`: Preview what *would* be staged without modifying `.git/index`.

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'line 1\n' > app.txt
git add app.txt && git commit -m "Initial file"

printf 'line 1 edited\n' > app.txt
printf 'temp notes\n' > scratch.txt
git add -n .      # Dry run preview
git add -u        # Stage only tracked modifications (skips scratch.txt)
git status -s
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
add 'app.txt'
add 'scratch.txt'
M  app.txt
?? scratch.txt
```

Notice `git add -n .` previewed both files, while `git add -u` staged **only** `app.txt` and left `scratch.txt` untracked.

### What Changed

`.git/index` updated `app.txt` to point to the new blob containing `line 1 edited\n`; `scratch.txt` stayed untracked.

### Related Commands

- `git restore --staged <file>`: Unstages a file from `.git/index`.

### Common Mistakes

- **Running `git add .` blindly:** Frequently commits `.env`, `node_modules/`, or debug files. Always run `git status` or `git add -n .` first.
- **Expecting `git add -p` to show brand-new untracked files:** `-p` works on tracked files. Stage new files explicitly or run `git add -N <newfile>` (intent-to-add) first.

---

## G. Practical Exercise

Complete **Exercise 02.3: Selective Staging with `-u` and `-n`** in [Module 02 Exercises](./exercises/README.md#exercise-023-selective-staging-with--u-and--n).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `The following paths are ignored by one of your .gitignore files` | File matches a `.gitignore` pattern | Keep it ignored if intended (e.g., `.env`, build files), or review `.gitignore` |
| `fatal: pathspec 'foo.txt' did not match any files` | Filename typo or wrong current subdirectory | Check `pwd` and `ls` for the exact path |

---

## I. Knowledge Check

Verify your answers in [Module 02 Answer Key](./exercises/answers.md#git-add).

1. **Conceptual:** When using `git add -p` to stage half of a file, how can `.git/index` hold a different version of the file than your Working Directory?
2. **Multiple Choice:** Which command stages modifications and deletions to **already-tracked** files while ignoring untracked files?
   - A) `git add .`
   - B) `git add -A`
   - C) `git add -u`
   - D) `git add -f`
3. **Practical Task:** Preview staging with `git add -n .` in a disposable repository before staging selectively.

---

## References

- [Git Documentation — `git-add`](https://git-scm.com/docs/git-add)

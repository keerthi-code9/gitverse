[← git log](./git-log.md) | [Module 02](./README.md) | [Next: git show →](./git-show.md)

# `git diff`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Read unified diff output (`---`, `+++`, `@@ -a,b +c,d @@`, `-` deletions, `+` additions).
- Compare **Working Tree vs. Index** (`git diff`), **Index vs. `HEAD`** (`git diff --staged`), and **Commit vs. Commit** (`git diff A B`).
- Summarize changes quickly with `--stat` and `--name-only`.

---

## B. Prerequisites

- [git status](./git-status.md)
- [git add](./git-add.md)

---

## C. Conceptual Explanation

While `git status` tells you *which* files changed, `git diff` shows **exactly which lines changed**. Reviewing diffs before staging and before committing catches typos, stray debug statements, and accidental deletions before they enter history.

---

## D. Internal Working

`git diff` computes line-by-line differences between two tree/blob snapshots:

- `git diff` (no args): Compares `.git/index` → Working Directory.
- `git diff --staged` (alias `--cached`): Compares `HEAD` → `.git/index`.
- `git diff HEAD`: Compares `HEAD` → Working Directory (both staged + unstaged combined).
- `git diff <commitA> <commitB>`: Compares the tree of `<commitA>` → tree of `<commitB>`.

---

## E. Visual Explanation

```mermaid
flowchart LR
    HEAD["HEAD (Last Commit)"] -->|"git diff --staged"| IDX["Staging Area (.git/index)"]
    IDX -->|"git diff"| WD["Working Directory"]
    HEAD -->|"git diff HEAD"| WD
```

---

## F. Command Demonstrations

### Syntax

```bash
git diff [--staged | --cached] [--stat] [--word-diff] [<commit1> [<commit2>]] [-- <path>...]
```

- `--staged`: Compare Index against `HEAD`.
- `--stat`: Show changed file names and `+`/`-` bar chart instead of full line diffs.
- `--word-diff`: Highlight changed words inline rather than whole lines (great for Markdown prose!).

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'line 1\nline 2\nline 3\n' > notes.txt
git add notes.txt && git commit -m "Initial notes"

printf 'line 1\nline 2 updated\nline 3\nline 4\n' > notes.txt
git diff
git add notes.txt
git diff             # Empty! Working tree matches Index
git diff --staged    # Shows the staged diff against HEAD
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output (`git diff` before staging):**

```text
diff --git a/notes.txt b/notes.txt
index 8e3a1b2..4c9f0d1 100644
--- a/notes.txt
+++ b/notes.txt
@@ -1,3 +1,4 @@
 line 1
-line 2
+line 2 updated
 line 3
+line 4
```

**How to read `@@ -1,3 +1,4 @@`:** Old version (`-`) started at line 1 for 3 lines; new version (`+`) starts at line 1 for 4 lines.

### What Changed

Nothing changed—`git diff` is read-only.

### Related Commands

- `git show <commit>`: Shows the diff introduced by one specific commit vs. its parent.

### Common Mistakes

- **Panicking when `git diff` shows nothing after `git add`:** Plain `git diff` only shows *unstaged* changes; pass `--staged` to see staged changes.
- **Confusing `git diff A..B` with `git diff A...B`:** `A..B` compares tips of `A` and `B`, whereas `A...B` (three dots) compares the **merge base** of `A` and `B` against `B` (very handy when inspecting what a feature branch changed since branching off `main`).

---

## G. Practical Exercise

Complete **Exercise 02.6: Compare Working Tree, Index, and Commits** in [Module 02 Exercises](./exercises/README.md#exercise-026-compare-working-tree-index-and-commits).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| Diff shows entire file deleted and re-added | Every line ending flipped (`LF` ↔ `CRLF`) | Inspect with `git diff -w` (ignore whitespace) and fix `.gitattributes` / `core.autocrlf` |
| Untracked new file doesn't show in `git diff` | `git diff` compares tracked entries in Index/HEAD | Stage the file (`git add`) and run `git diff --staged` |

---

## I. Knowledge Check

Verify your answers in [Module 02 Answer Key](./exercises/answers.md#git-diff).

1. **Conceptual:** Explain the difference between `git diff` and `git diff --staged`.
2. **Multiple Choice:** In a unified diff hunk header `@@ -10,4 +10,6 @@`, what does `+10,6` signify?
   - A) 10 files added and 6 deleted
   - B) The new file hunk starts at line 10 and spans 6 lines
   - C) Commit 10 compared with commit 6
   - D) 16 lines were deleted
3. **Practical Task:** Modify a file, stage half or all of it, and inspect both `git diff --staged` and `git diff --stat`.

---

## References

- [Git Documentation — `git-diff`](https://git-scm.com/docs/git-diff)

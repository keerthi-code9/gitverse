[← git diff](./git-diff.md) | [Module 02](./README.md) | [Next: git restore →](./git-restore.md)

# `git show`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Inspect any commit's metadata and patch diff using `git show`.
- View a file's exact contents as it existed at a past commit (`git show <commit>:<path>`).
- Inspect annotated tags, trees, and blobs with `git show`.

---

## B. Prerequisites

- [git log](./git-log.md)
- [git diff](./git-diff.md)

---

## C. Conceptual Explanation

Where `git log` lists history across many commits, `git show` zooms in on **one specific object**—most commonly a single commit—printing its author, date, full commit message, and the exact diff introduced relative to its parent.

You can also use `git show <commit>:<filepath>` to read what a file looked like three weeks ago *without* checking out the old commit or disturbing your current Working Directory!

---

## D. Internal Working

`git show <object>` resolves the revision name (e.g., `HEAD`, `HEAD~1`, `main`, a commit hash, or a tag), inspects its object type in `.git/objects/`:
- For a **commit**, it prints the commit header and computes a diff between `commit^` (parent) and `commit`.
- For an **annotated tag**, it prints the tagger metadata and then displays the tagged commit.
- For `<rev>:<path>`, it traverses the commit's root tree to the target blob and outputs the raw file content directly to stdout.

---

## E. Visual Explanation

```mermaid
flowchart LR
    HASH["Revision (e.g. HEAD~1 or a1b2c3d)"] -->|"git show HASH"| META["Commit Metadata + Diff vs Parent"]
    HASH -->|"git show HASH:path/file"| BLOB["Exact File Contents at That Commit"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git show [<object>]
git show <revision>:<path>
git show --stat <commit>
```

- `HEAD~1`: One commit before `HEAD` (its first parent).
- `<revision>:<path>`: Prints the exact contents of `<path>` at `<revision>`.

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'PORT=3000\n' > config.env
git add config.env && git commit -m "Set initial port 3000"
printf 'PORT=8080\n' > config.env
git add config.env && git commit -m "Switch port to 8080"

git show HEAD
git show HEAD~1:config.env
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
commit 7f9a2b1... (HEAD -> main)
Author: Your Name <you@example.com>
Date:   Sun Dec 13 10:15:00 2026 +0530

    Switch port to 8080

diff --git a/config.env b/config.env
index 12ab34c..98fe76a 100644
--- a/config.env
+++ b/config.env
@@ -1 +1 @@
-PORT=3000
+PORT=8080
PORT=3000
```

Notice `git show HEAD~1:config.env` printed `PORT=3000` without touching `config.env` in the Working Directory (`PORT=8080`).

### What Changed

Read-only inspection; nothing in the repository changed.

### Related Commands

- `git cat-file -p`: Low-level object inspection without diffs.
- `git diff`: Compare any two commits or trees.

### Common Mistakes

- **Omitting `--` or using OS path separators on Windows:** Always use forward slashes `/` in `<rev>:<path>` (e.g., `HEAD:src/app.py`), even on Windows!

---

## G. Practical Exercise

Complete **Exercise 02.7: Inspect Historical File Content Without Switching Branches** in [Module 02 Exercises](./exercises/README.md#exercise-027-inspect-historical-file-content-without-switching-branches).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `fatal: path 'src\app.py' does not exist in 'HEAD'` | Used Windows backslash `\` instead of `/` | Use forward slash: `git show HEAD:src/app.py` |
| `fatal: bad revision 'HEAD~5'` | Repository has fewer than 6 commits | Run `git log --oneline` to inspect available commits |

---

## I. Knowledge Check

Verify your answers in [Module 02 Answer Key](./exercises/answers.md#git-show).

1. **Conceptual:** Why is `git show <commit>:<path>` safer and faster than checking out an old commit just to read one file?
2. **Multiple Choice:** What does `git show HEAD~2:README.md` display?
   - A) Deletes `README.md` two commits ago
   - B) Prints `README.md` as it existed two commits before `HEAD`
   - C) Diffs the last two commits
   - D) Stages `README.md`
3. **Practical Task:** In a disposable repo with 2 commits, print the v1 content of a modified file using `git show HEAD~1:<filename>`.

---

## References

- [Git Documentation — `git-show`](https://git-scm.com/docs/git-show)
- [Git Documentation — Revisions (`gitrevisions`)](https://git-scm.com/docs/gitrevisions)

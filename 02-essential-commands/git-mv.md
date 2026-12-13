[← git rm](./git-rm.md) | [Module 02](./README.md) | [Next: Module 03 →](../03-branching-and-merging/README.md)

# `git mv`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Move or rename tracked files and directories cleanly using `git mv`.
- Explain why Git tracks renames by **content similarity** rather than storing special "rename objects."
- View a file's history seamlessly across renames using `git log --follow`.

---

## B. Prerequisites

- [git rm](./git-rm.md)
- [git log](./git-log.md)

---

## C. Conceptual Explanation

`git mv <source> <destination>` moves or renames a tracked file (or folder) in your Working Directory and stages the change in a single step.

It is functionally identical to running:
1. `mv <source> <destination>` (move the file on disk)
2. `git rm <source>` (stage removal of old path)
3. `git add <destination>` (stage addition of new path)

Because both the deletion and addition are staged together, `git status` immediately displays `renamed: old.txt -> new.txt`.

---

## D. Internal Working

Git does **not** store explicit "rename metadata" in tree or commit objects. Remember from Module 01:
- A **blob** stores raw file bytes (no filename).
- A **tree** maps filenames to blob hashes.

When you rename `old.py` to `new.py` without changing its contents, the new commit's tree simply points `"new.py"` to the **exact same blob hash** that `"old.py"` used to point to! When you run `git status`, `git diff`, or `git log --follow`, Git detects renames dynamically by spotting matching (or highly similar) blob hashes between deleted and added paths.

---

## E. Visual Explanation

```mermaid
flowchart LR
    T1["Tree T1 (Before Rename): old.py -> Blob B1"] -->|"git mv old.py new.py + commit"| T2["Tree T2 (After Rename): new.py -> Blob B1 (Same Blob!)"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git mv <source> <destination>
git log --follow -- <new-filename>
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'def greet(): return "hi"\n' > utils.py
git add utils.py && git commit -m "Add utils.py"

mkdir src
git mv utils.py src/helpers.py
git status -s
git commit -m "Move utils.py to src/helpers.py"
git log --follow --oneline -- src/helpers.py
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
R  utils.py -> src/helpers.py
[main 9c4e2d1] Move utils.py to src/helpers.py
 1 file changed, 0 insertions(+), 0 deletions(-)
 rename utils.py => src/helpers.py (100%)
9c4e2d1 Move utils.py to src/helpers.py
3b1a7f8 Add utils.py
```

Notice `0 insertions(+), 0 deletions(-)` and `100%` rename detection, and `git log --follow` traces history back to `Add utils.py`!

### What Changed

`utils.py` moved to `src/helpers.py` on disk and in `.git/index`, then committed cleanly in the new tree.

### Related Commands

- `git log --follow -- <file>`: Follows commit history across file renames.

### Common Mistakes

- **Simultaneously renaming AND heavily rewriting a file in one commit:** If >50% of the file changes in the same commit as a rename, Git's similarity detector may display it as delete + add rather than rename. Commit the `git mv` first, then commit big rewrites separately!

---

## G. Practical Exercise

Complete **Exercise 02.11: Rename and Trace History with `--follow`** in [Module 02 Exercises](./exercises/README.md#exercise-0211-rename-and-trace-history-with---follow).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `fatal: not under version control` | Tried `git mv` on an untracked file | Use normal OS `mv` / `Move-Item` for untracked files, or `git add` first |
| `git log <new-name>` stops at the rename commit | Default `git log <path>` tracks only that exact path string | Pass `--follow`: `git log --follow -- <new-name>` |

---

## I. Knowledge Check

Verify your answers in [Module 02 Answer Key](./exercises/answers.md#git-mv).

1. **Conceptual:** How does Git detect that a file was renamed if Git does not store a special "rename record" inside commit objects?
2. **Multiple Choice:** Which command traces a file's commit history *before* it was renamed?
   - A) `git log --rename`
   - B) `git log --follow -- <new-path>`
   - C) `git show --mv`
   - D) `git diff --follow`
3. **Practical Task:** Rename a committed file into a `src/` folder using `git mv`, commit, and verify `git log --follow` shows both commits.

---

## References

- [Git Documentation — `git-mv`](https://git-scm.com/docs/git-mv)

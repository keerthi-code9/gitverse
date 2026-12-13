[← git reset](./git-reset.md) | [Module 02](./README.md) | [Next: git mv →](./git-mv.md)

# `git rm`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Remove a file from both the Working Directory and Staging Area using `git rm`.
- Untrack a file from Git **without deleting it from your disk** using `git rm --cached`.
- Understand what happens to past commits when a file is removed via `git rm`.

---

## B. Prerequisites

- [git add](./git-add.md)
- [git status](./git-status.md)

---

## C. Conceptual Explanation

Sometimes you want to remove a tracked file from your project—or, very commonly, you realize you accidentally committed an environment/build file (like `.env` or `app.log`) and want Git to **stop tracking it** while keeping the local file on your hard drive.

- **`git rm <file>`**: Deletes `<file>` from your Working Directory **and** stages the deletion in `.git/index`.
- **`git rm --cached <file>`**: Removes `<file>` **only from `.git/index`** (Git stops tracking it in future commits), while leaving the file safely on your disk! (Usually paired with adding the filename to `.gitignore`.)

> **Important Note:** `git rm` affects future commits starting from your next commit—the file still remains inside earlier commits in Git history unless history itself is rewritten. (If `.env` contained real secrets, see [Module 07 — Accidentally Exposed Secrets](../07-disaster-recovery-lab/accidentally-exposed-secrets.md).)

---

## D. Internal Working

- `git rm <file>` unlinks `<file>` from the Working Directory and deletes its entry from `.git/index`.
- `git rm --cached <file>` removes the entry from `.git/index` only. On the next `git commit`, the new tree object simply omits `<file>`, while the Working Directory copy becomes **Untracked** (or **Ignored** if listed in `.gitignore`).

---

## E. Visual Explanation

```mermaid
flowchart LR
    T["Tracked File in HEAD + Index + Disk"] -->|"git rm file"| D1["Deleted from Index AND Disk"]
    T -->|"git rm --cached file"| D2["Removed from Index ONLY (stays on Disk as Untracked/Ignored)"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git rm [-r] <path>...           # Remove from Working Directory + Index (-r for directories)
git rm --cached [-r] <path>...  # Untrack from Index only, keep file on disk
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'keep\n' > app.py
printf 'debug=true\n' > local.cfg
git add app.py local.cfg
git commit -m "Accidentally tracked local.cfg"

# Untrack local.cfg without deleting it from disk
git rm --cached local.cfg
printf 'local.cfg\n' > .gitignore
git add .gitignore
git commit -m "Stop tracking local.cfg and ignore it"

ls -la            # local.cfg still exists on disk!
git status        # Working tree clean
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
rm 'local.cfg'
[main 4a9e1c2] Stop tracking local.cfg and ignore it
 2 files changed, 1 insertion(+), 1 deletion(-)
 create mode 100644 .gitignore
 delete mode 100644 local.cfg
... local.cfg ...
nothing to commit, working tree clean
```

### What Changed

`local.cfg` was removed from Git's index and ignored via `.gitignore`, yet the file stayed untouched on disk.

### Related Commands

- `git mv`: Rename or move a tracked file.

### Common Mistakes

- **Adding a file to `.gitignore` without running `git rm --cached`:** `.gitignore` only ignores *untracked* files! Already-tracked files remain tracked until removed from the index with `git rm --cached`.
- **Running `git rm` without `--cached` on a file you needed locally:** Deletes the file from your disk (though if previously committed, you can restore it from `HEAD`).

---

## G. Practical Exercise

Complete **Exercise 02.10: Untrack a Committed Config File Safely** in [Module 02 Exercises](./exercises/README.md#exercise-0210-untrack-a-committed-config-file-safely).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `error: the following file has changes staged in the index` (or local modifications) | Git refuses to delete modified files by default to protect your work | Review `git diff`; if you intentionally want to discard and remove, pass `-f`, or use `--cached` to keep the disk copy |
| `.gitignore` seems ignored by Git | File was already committed before `.gitignore` was added | Run `git rm --cached <file>` and commit the removal |

---

## I. Knowledge Check

Verify your answers in [Module 02 Answer Key](./exercises/answers.md#git-rm).

1. **Conceptual:** Why doesn't simply adding `settings.local.json` to `.gitignore` stop Git from tracking changes to it if it was already committed earlier?
2. **Multiple Choice:** Which command stops Git from tracking `debug.log` while **keeping** `debug.log` on your computer?
   - A) `git rm debug.log`
   - B) `git rm --cached debug.log`
   - C) `git reset --hard debug.log`
   - D) `git restore debug.log`
3. **Practical Task:** In a disposable repo, commit a dummy `temp.log`, then untrack it with `--cached` + `.gitignore` while confirming the file remains on disk.

---

## References

- [Git Documentation — `git-rm`](https://git-scm.com/docs/git-rm)

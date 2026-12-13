[← 02 — Repositories](./02-repositories.md) | [Module 01](./README.md) | [Next: 04 — Staging Area →](./04-staging-area.md)

# 03 — Working Directory

## A. Learning Objectives

After completing this lesson, you will be able to:

- Define the **Working Directory** (also called **Working Tree**) and how it differs from `.git/`.
- Distinguish the four file states in Git: **Untracked**, **Unmodified**, **Modified**, and **Staged**.
- Explain what "clean working tree" vs. "dirty working tree" means.
- Understand why Git never automatically records every editor save.

---

## B. Prerequisites

- [02 — Repositories](./02-repositories.md)

---

## C. Conceptual Explanation

### What Is the Working Directory?

The **Working Directory** (or **Working Tree**) is the normal folder of files and subdirectories on your computer where you open files in your code editor, compile code, run tests, and save edits.

Git keeps a strict separation between:
- **Your workspace** (the Working Directory you edit freely), and
- **Git's committed history** (the immutable snapshots inside `.git/`).

### The Four File States

Every file inside your project folder falls into one of these states relative to Git:

1. **Untracked:** A brand-new file in your Working Directory that was not in the last commit and has not been added to the Staging Area yet (unless ignored via `.gitignore`).
2. **Unmodified (Clean):** A tracked file whose Working Directory bytes match both the Staging Area and the last commit (`HEAD`).
3. **Modified:** A tracked file you edited and saved on disk, so its Working Directory copy now differs from the Staging Area.
4. **Staged:** A modified (or newly added) file whose current snapshot has been placed into the Staging Area for the next commit.

When there are no modified, staged, or untracked files, Git says: **`nothing to commit, working tree clean`**.

---

## D. Internal Working

When you check out a commit or branch, Git reads the target **tree** and **blob** objects from `.git/objects/` and writes regular files into your Working Directory.

When you run `git status` or `git diff`, Git compares:
- **File timestamps/sizes (`stat` cache)** recorded in `.git/index` against the actual files in your Working Directory (making `git status` fast even in huge repositories).
- When timestamps differ, Git hashes the working file bytes and compares against the hash stored in `.git/index` to determine whether the file is truly **Modified** or still **Unmodified**.

---

## E. Visual Explanation

### File Lifecycle in the Working Directory

```mermaid
stateDiagram-v2
    [*] --> Untracked: Create new file
    Untracked --> Staged: git add
    Unmodified --> Modified: Edit file in editor
    Modified --> Staged: git add
    Staged --> Unmodified: git commit
    Unmodified --> Untracked: git rm --cached
```

---

## F. Command Demonstrations

### Syntax

```bash
git status
git status -s   # Short two-column status view
```

### Reproducible Example (Disposable Directory)

In Bash:

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > app.txt
git add app.txt
git commit -m "Initial commit"
printf 'v2\n' > app.txt
printf 'temp\n' > scratch.txt
git status
git status -s
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
On branch main
Changes not staged for commit:
  (use "git add <meta>..." to update what will be committed)
  (use "git restore <meta>..." to discard changes)
	modified:   app.txt

Untracked files:
  (use "git add <file>..." to include what will be committed)
	scratch.txt

no changes added to commit (use "git add" and "git commit")
```

And from `git status -s`:

```text
 M app.txt
?? scratch.txt
```

Notice the two columns in `git status -s`:
- Column 1 = Staging Area vs. `HEAD` (blank here)
- Column 2 = Working Directory vs. Staging Area (`M` = modified)
- `??` = untracked file

### What Changed

Editing `app.txt` and creating `scratch.txt` changed **only the Working Directory**—nothing inside `.git/objects/` or `HEAD` changed yet.

### Related Commands

- `git diff`: Shows exact line changes between Working Directory and Staging Area.
- `git restore <file>`: Discards Working Directory changes (destructive to unsaved edits—covered in Module 02).

### Common Mistakes

- **Expecting Git to track a newly created file automatically:** New files start **Untracked** and will *not* be included in `git commit` until you explicitly stage them with `git add` (or ignore them with `.gitignore`).
- **Confusing "saved in editor" with "saved in Git":** Pressing `Ctrl+S` saves only to your Working Directory, not to Git history.

---

## G. Practical Exercise

Complete **Exercise 01.3: Observe All Four File States** in the [Module 01 Exercises](./exercises/README.md#exercise-013-observe-all-four-file-states).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| A file shows both staged and modified (`MM` in `git status -s`) | You staged `file` with `git add`, then edited `file` again afterward | Run `git add file` again if you want the newer edits included in the commit |
| `git status` shows hundreds of files as `modified` right after cloning | Line-ending mismatch (`core.autocrlf`) or file permission (`filemode`) | Check `.gitattributes` and `core.autocrlf` settings |

---

## I. Knowledge Check

Verify your answers in the [Module 01 Answer Key](./exercises/answers.md#lesson-03--working-directory).

1. **Conceptual:** What does Git mean when it reports `working tree clean`?
2. **Multiple Choice:** In `git status -s`, what does `?? notes.md` indicate?
   - A) `notes.md` is corrupted
   - B) `notes.md` is staged for deletion
   - C) `notes.md` is an untracked file in the Working Directory
   - D) `notes.md` has a merge conflict
3. **Multiple Choice:** If you edit a tracked file and press Save in your editor without running any Git commands, which area changes?
   - A) Only the Working Directory
   - B) Both the Working Directory and the last commit
   - C) Only `.git/HEAD`
   - D) The remote GitHub repository
4. **Practical Task:** In a disposable repo, create a state where one file is `modified` (` M`) and another file is `staged` (`A `), then inspect `git status -s`.

---

## References

- [Pro Git Book — Chapter 2.2: Recording Changes to the Repository](https://git-scm.com/book/en/v2/Git-Basics-Recording-Changes-to-the-Repository)
- [Git Documentation — `git-status`](https://git-scm.com/docs/git-status)

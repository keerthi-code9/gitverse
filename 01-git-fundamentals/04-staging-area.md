[← 03 — Working Directory](./03-working-directory.md) | [Module 01](./README.md) | [Next: 05 — Commits →](./05-commits.md)

# 04 — Staging Area

## A. Learning Objectives

After completing this lesson, you will be able to:

- Explain what the **Staging Area (Index)** is and why Git separates `git add` from `git commit`.
- Describe what `.git/index` actually stores internally.
- Stage specific files or even specific hunks of a file to craft clean, focused commits.
- Inspect the exact contents of the Staging Area vs. `HEAD` and vs. the Working Directory.

---

## B. Prerequisites

- [03 — Working Directory](./03-working-directory.md)

---

## C. Conceptual Explanation

### What Is the Staging Area?

The **Staging Area** (officially called the **Index** in Git documentation) is an intermediate preparation zone sitting between your Working Directory and your Repository history.

When you edit five files while fixing a bug and simultaneously refactoring a helper function, you shouldn't bundle two unrelated changes into one messy commit. The Staging Area lets you **curate the exact snapshot** for your next commit—file by file, or even line by line—without deleting or hiding your other edits in the Working Directory.

### Why It Matters in Real Development

- **Focused, atomic commits:** Stage only the bug-fix files, commit them with a clear message, then stage the refactor separately.
- **Safety checkpoint:** Review staged changes (`git diff --staged`) before permanently recording them in history.
- **Excluding debug code:** Keep temporary `console.log` / `print` statements in your Working Directory while staging only clean production code using `git add -p`.

---

## D. Internal Working

### How `.git/index` Actually Works

The Staging Area is not a folder full of copied files—it is a single binary file located at **`.git/index`**.

When you run `git add app.py`:

1. Git reads `app.py` from your Working Directory, compresses it, and writes a **blob object** immediately into `.git/objects/`!
2. Git updates (or inserts) the entry for `app.py` inside `.git/index` with:
   - The file path (`app.py`),
   - The file mode (e.g., `100644`),
   - File `stat` metadata (modification time, size) for fast `git status` checks, and
   - The **SHA-1/SHA-256 hash of that newly written blob object**.

Because `.git/index` already holds the complete list of tracked file paths and their blob hashes, running `git commit` is near-instantaneous: Git simply converts `.git/index` into **tree** objects and writes a **commit** object pointing to the root tree!

---

## E. Visual Explanation

### Three-Tree Architecture: Working Directory → Staging Area → Repository

```mermaid
flowchart LR
    WD["Working Directory (Files on Disk)"] -->|"git add (writes blob + updates index)"| SA["Staging Area / Index (.git/index)"]
    SA -->|"git commit (writes tree + commit)"| REPO["Local Repository (.git/objects + HEAD)"]
    REPO -->|"git diff --staged compares"| SA
    SA -->|"git diff compares"| WD
```

---

## F. Command Demonstrations

### Syntax

```bash
git add <path>           # Stage a file or directory
git diff --staged        # Compare Staging Area vs. HEAD (what will be committed)
git ls-files --stage     # Inspect raw entries currently in .git/index
```

### Reproducible Example (Disposable Directory)

In Bash:

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'alpha\n' > a.txt
printf 'beta\n' > b.txt
git add a.txt
git ls-files --stage
git status -s
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
100644 745c63a9... 0	a.txt
A  a.txt
?? b.txt
```

### What Changed

- `a.txt` was hashed into a blob inside `.git/objects/` and recorded in `.git/index` at stage slot `0` (normal non-conflicted entry).
- `b.txt` exists only in the Working Directory and has no entry in `.git/index`.

### Related Commands

- `git add -p`: Interactively stage individual hunks of a modified file.
- `git restore --staged <file>`: Unstage a file (reverts the index entry back to `HEAD` without touching the Working Directory).

### Common Mistakes

- **Blindly running `git add .` before checking `git status`:** Can accidentally stage build artifacts, `.env` secrets, or unrelated experiments.
- **Forgetting to re-stage after editing:** If you run `git add file.txt` and then edit `file.txt` again, `.git/index` still holds the *earlier* snapshot until you run `git add file.txt` again!

---

## G. Practical Exercise

Complete **Exercise 01.4: Inspect `.git/index` and Stage Selectively** in the [Module 01 Exercises](./exercises/README.md#exercise-014-inspect-gitindex-and-stage-selectively).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| Committed old edits instead of the latest saved edits | Forgot to run `git add` after editing the file a second time | Stage the updated file with `git add` and either make a follow-up commit or amend (if not pushed yet) |
| Accidentally staged a file you didn't want to commit | Ran `git add .` or staged the wrong path | Run `git restore --staged <file>` (does not delete your Working Directory edits) |

---

## I. Knowledge Check

Verify your answers in the [Module 01 Answer Key](./exercises/answers.md#lesson-04--staging-area).

1. **Conceptual:** What happens inside `.git/objects/` and `.git/index` the moment you run `git add file.txt`—even before you run `git commit`?
2. **Multiple Choice:** Which command shows the exact changes that will go into your **next** commit (comparing Staging Area vs. `HEAD`)?
   - A) `git diff`
   - B) `git diff --staged`
   - C) `git status --patch`
   - D) `git log --staged`
3. **Multiple Choice:** Why might a developer stage `auth.py` while leaving `debug_notes.py` unstaged?
   - A) Git only allows one file per commit
   - B) To create a clean commit containing only the authentication change without committing temporary work
   - C) Unstaged files are automatically uploaded to GitHub
   - D) Staging deletes `debug_notes.py`
4. **Practical Task:** Run `git ls-files --stage` in a disposable repository after staging one file and observe the mode, blob hash, stage number, and filename.

---

## References

- [Git Documentation — `git-add`](https://git-scm.com/docs/git-add)
- [Git Documentation — `git-ls-files`](https://git-scm.com/docs/git-ls-files)
- [Pro Git Book — Chapter 7.7: Git Tools - Reset Demystified](https://git-scm.com/book/en/v2/Git-Tools-Reset-Demystified)

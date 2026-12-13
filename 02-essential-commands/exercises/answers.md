[← Exercises](./README.md) | [Module 02](../README.md) | [Solutions](./solutions.md)

# Module 02 — Knowledge Check Answer Key

---

## `git init`

1. **Conceptual:** Before the first commit, `main` is an *unborn branch*—there is no commit hash for `.git/refs/heads/main` to point to yet.
2. **Multiple Choice:** **A** — `git init -b main` (or `--initial-branch=main`).
3. **Practical Task:** `git status` shows `On branch main` and `No commits yet`.

---

## `git status`

1. **Conceptual:** Column 1 compares Index vs. `HEAD` (staged changes); Column 2 compares Working Directory vs. Index (unstaged changes).
2. **Multiple Choice:** **C** — Modified and fully staged for commit.
3. **Practical Task:** Create a new file, `git add` it, then edit it again on disk before running `git status -s`.

---

## `git add`

1. **Conceptual:** `git add -p` writes a separate blob containing only the chosen hunks into `.git/objects/` and updates `.git/index` to that blob while leaving the Working Directory file untouched.
2. **Multiple Choice:** **C** — `git add -u`.
3. **Practical Task:** `git add -n .` previews paths without modifying `.git/index`.

---

## `git commit`

1. **Conceptual:** Commits are immutable because their hash depends on their contents; `git commit --amend` creates a **brand-new commit object** sharing the same parent as the replaced commit and moves the branch pointer to it.
2. **Multiple Choice:** **C** — New untracked files are skipped by `git commit -a`.
3. **Practical Task:** `git commit --amend --no-edit` updates the tip commit hash cleanly.

---

## `git log`

1. **Conceptual:** By default `git log` starts at `HEAD` and walks backward only along commits reachable from `HEAD`.
2. **Multiple Choice:** **B** — `git log --oneline --graph --all`.
3. **Practical Task:** `git log -S "<term>" --oneline` returns the commit(s) that added or removed `<term>`.

---

## `git diff`

1. **Conceptual:** `git diff` compares Working Directory vs. Index (unstaged edits); `git diff --staged` compares Index vs. `HEAD` (staged edits).
2. **Multiple Choice:** **B** — New version hunk starts at line 10 for 6 lines.
3. **Practical Task:** Verified when `git diff --staged` prints the staged lines and `--stat` summarizes +/- counts.

---

## `git show`

1. **Conceptual:** `git show <commit>:<path>` reads the historical blob directly from `.git/objects/` to stdout without touching `HEAD`, `.git/index`, or your Working Directory.
2. **Multiple Choice:** **B** — Prints `README.md` as of two commits before `HEAD`.
3. **Practical Task:** `git show HEAD~1:<filename>` prints the v1 contents.

---

## `git restore`

1. **Conceptual:** `git checkout` overloaded branch switching and file overwriting into one command, causing accidental data loss when users mistyped arguments; splitting into `git switch` (branches) and `git restore` (files) makes intent explicit.
2. **Multiple Choice:** **B** — `git restore --staged config.json`.
3. **Practical Task:** Unstaging preserves edits in the Working Directory; `git restore <file>` resets the file to `HEAD`.

---

## `git reset`

1. **Conceptual:** `--soft` moves `HEAD`/branch only; `--mixed` moves `HEAD`/branch + updates Index; `--hard` moves `HEAD`/branch + updates Index + overwrites Working Directory.
2. **Multiple Choice:** **B** — `git reset --soft HEAD~1`.
3. **Practical Task:** `git status -s` shows staged changes immediately after `--soft HEAD~1`.

---

## `git rm`

1. **Conceptual:** `.gitignore` applies only to **untracked** files. Once a file is in `.git/index`, Git continues tracking it until removed from the index via `git rm --cached`.
2. **Multiple Choice:** **B** — `git rm --cached debug.log`.
3. **Practical Task:** `temp.log` remains visible in `ls -la` while `git status` reports clean working tree.

---

## `git mv`

1. **Conceptual:** Git computes content similarity between deleted and added paths across tree snapshots (100% match when the same blob hash moves to a new path).
2. **Multiple Choice:** **B** — `git log --follow -- <new-path>`.
3. **Practical Task:** `git log --follow --oneline -- src/calculator.py` displays both the rename commit and the original creation commit.

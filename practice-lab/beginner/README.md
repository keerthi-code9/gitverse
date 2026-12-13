[← Practice Lab](../README.md) | **Beginner Challenges** | [Intermediate →](../intermediate/README.md)

# Practice Lab — Beginner

Perform every challenge inside an isolated temporary directory (`WORK_DIR=$(mktemp -d)`). Do **not** view [Beginner Solutions](../solutions/beginner-solutions.md) until you finish!

---

## B1 — Initialize a Clean Repository

- **Objective:** Initialize a repository on branch `main`, configure local identity, and verify initial unborn branch state.
- **Completion Criteria:**
  1. Repository created inside `$WORK_DIR/hello-git` with default branch `main`.
  2. `git status` reports `On branch main` and `No commits yet`.
  3. Local `user.name` and `user.email` configured via `--local`.

## B2 — Add Files and Track Selective Changes

- **Objective:** Create three files (`app.py`, `README.md`, `notes.tmp`) and stage **only** `app.py` and `README.md`.
- **Starting Conditions:** Repository from B1.
- **Completion Criteria:**
  1. `git status -s` shows `A  README.md`, `A  app.py`, and `?? notes.tmp`.
  2. Commit only the two staged files; `notes.tmp` remains untracked.

## B3 — Stage Selected Changes Inside One Modified File

- **Objective:** Modify `app.py` in two distinct spots (top header comment + bottom helper function), then stage **only** one of the two changes using `git add -p` (or separate edit + stage).
- **Completion Criteria:**
  1. `git status -s` shows `MM app.py` (staged change + unstaged change in the same file).
  2. `git diff --staged` shows only the staged hunk; `git diff` shows only the remaining unstaged hunk.

## B4 — Make Focused Atomic Commits

- **Objective:** Commit the two hunks from B3 as two separate, clean commits (`docs: add module header` and `feat: add helper function`).
- **Completion Criteria:**
  1. `git log --oneline` shows 3 total commits (including B2's initial commit).
  2. Each `git show --stat <hash>` touches only its intended lines.

## B5 — Inspect History with Filters

- **Objective:** Use `git log` flags to answer questions about your repository.
- **Completion Criteria:**
  1. Print compact graph history (`--oneline --graph --decorate`).
  2. Filter commits touching only `README.md` (`git log --oneline -- README.md`).
  3. Find the commit that introduced the helper function name using `git log -S "<name>"`.

## B6 — Compare Changes Across Three Trees

- **Objective:** Create a state where `README.md` differs across `HEAD`, Index, and Working Directory simultaneously, then inspect all three comparisons.
- **Completion Criteria:**
  1. `git diff` displays Index → Working Directory changes.
  2. `git diff --staged` displays `HEAD` → Index changes.
  3. `git diff HEAD` displays combined `HEAD` → Working Directory changes.

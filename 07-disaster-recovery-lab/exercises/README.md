[← Module 07](../README.md) | **Lab Exercises** | [Solutions →](./solutions.md) | [Answer Key](./answers.md)

# Module 07 — Disaster Recovery Exercises

For every challenge below, spin up an isolated sandbox using [setup-lab.sh](../scripts/setup-lab.sh) or [setup-lab.ps1](../scripts/setup-lab.ps1), diagnose the state, recover cleanly, verify, and delete the sandbox folder afterward.

---

## Lab 07.1: Fix a Premature Wrong Commit

- **Difficulty:** Beginner
- **Setup:** `setup-lab.sh wrong-commit` (or `setup-lab.ps1 -Scenario wrong-commit`)
- **Tasks:**
  1. Inspect `git log -n 2 --stat` to identify the typo, unwanted `debug.tmp`, and missing test.
  2. Undo the commit without losing `app.py` edits (`git reset --mixed HEAD~1`), delete `debug.tmp`, add `test_app.py`, and commit cleanly.
- **Expected Result:** 2 clean commits, `debug.tmp` gone, `test_app.py` included.
- **Hints:** Never use `--hard` when you want to keep your `app.py` edits!

---

## Lab 07.2: Recover Both Uncommitted and Committed Deleted Files

- **Difficulty:** Intermediate
- **Setup:** `setup-lab.sh deleted-files`
- **Tasks:**
  1. Restore `app.py` from `HEAD`.
  2. Locate which commit deleted `config.json` (`git log --oneline --full-history -- config.json`).
  3. Restore `config.json` from the parent of that commit (`--source=<del>~1`) and commit its restoration.
- **Expected Result:** Both `app.py` and `config.json` restored and working tree clean.
- **Hints:** `git restore --source=... -- config.json`.

---

## Lab 07.3: Rescue an Orphaned Branch via `git reflog`

- **Difficulty:** Intermediate
- **Setup:** `setup-lab.sh lost-commit`
- **Tasks:**
  1. Confirm `feat/critical` and `engine.py` appear missing from `git branch` and `git log`.
  2. Inspect `git reflog` to locate commit `F2: critical algorithm`.
  3. Recreate `feat/critical` pointing to that hash and verify `engine.py` contains both `step 1` and `step 2`.
- **Expected Result:** `feat/critical` restored with zero data loss.
- **Hints:** Use `git switch -c feat/critical <hash>`.

---

## Lab 07.4: Move Unpushed Commits off `main` onto a Feature Branch

- **Difficulty:** Intermediate
- **Setup:** `setup-lab.sh wrong-branch`
- **Tasks:**
  1. Pin `feat/payments` at current `HEAD` (`git branch feat/payments`).
  2. Reset `main` back to `C1` (`git reset --hard HEAD~2`).
  3. Switch to `feat/payments` and inspect `git log --oneline --graph --all`.
- **Expected Result:** `main` is clean at `C1`; `feat/payments` holds `C2` and `C3`.
- **Hints:** Create the new branch pointer *before* resetting `main`.

---

## Lab 07.5: Resolve Content + Modify/Delete Merge Conflicts

- **Difficulty:** Intermediate
- **Setup:** `setup-lab.sh merge-conflict`
- **Tasks:**
  1. Inspect `git status` and `git ls-files -u`.
  2. Inspect `:1:settings.py`, `:2:settings.py`, and `:3:settings.py`.
  3. Resolve `settings.py` (`MAX_RETRIES = 5`, `TIMEOUT = 15`), remove `legacy.py` (`git rm legacy.py`), and complete the merge commit.
- **Expected Result:** Clean 2-parent merge commit, no markers left.
- **Hints:** Stage both `settings.py` (`git add`) and `legacy.py` (`git rm`).

---

## Lab 07.6: Clean Up Unwanted Mixed Staged, Unstaged, and Untracked Changes

- **Difficulty:** Beginner
- **Setup:** `setup-lab.sh unwanted-changes`
- **Tasks:**
  1. Inspect `git status -s` (`M  app.conf`, ` M main.py`, `?? junk.tmp`).
  2. Unstage and restore `app.conf` and `main.py` back to `HEAD` (`git restore --staged --worktree app.conf main.py`).
  3. Preview and clean untracked `junk.tmp` safely (`git clean -nd` then `git clean -fd`).
- **Expected Result:** Repository matches `C1: clean baseline` with a completely clean working tree.
- **Hints:** Always run `git clean -n` (dry run) before `git clean -f`!

---

## Lab 07.7: Safely Undo a Pushed Buggy Commit on Shared `main`

- **Difficulty:** Intermediate
- **Setup:** `setup-lab.sh pushed-changes`
- **Tasks:**
  1. Inside `dev1`, identify which commit set `DIVISOR = 0`.
  2. Revert it with `git revert --no-edit HEAD~1` (leaving `C3` intact) and push to `origin`.
  3. Inside `dev2`, run `git pull --ff-only` and verify `math.py` is back to `DIVISOR = 2` with zero merge friction.
- **Expected Result:** `dev1`, `dev2`, and `origin.git` stay fast-forward synchronized.
- **Hints:** Never `reset` + `--force` pushed shared commits.

---

## Lab 07.8: Handle an Exposed Secret Incident Safely

- **Difficulty:** Advanced
- **Setup:** `setup-lab.sh exposed-secrets`
- **Tasks:**
  1. Confirm `.env` containing `EXAMPLE_DUMMY_TOKEN_DO_NOT_USE` exists in commit `C2`.
  2. Document Step 1 (mandatory revocation & rotation at the credential provider).
  3. Untrack `.env` (`git rm --cached .env`), ignore it in `.gitignore`, add `.env.example`, and commit.
  4. Verify `.env` stays on local disk while `git check-ignore -v .env` confirms it is ignored.
- **Expected Result:** Credential workflow understood, `.env` untracked and ignored, `.env.example` committed.
- **Hints:** `.env` remains on disk thanks to `--cached`.

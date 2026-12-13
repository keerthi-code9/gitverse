[← Module 02](../README.md) | **Exercises** | [Solutions →](./solutions.md) | [Answer Key](./answers.md)

# Module 02 — Exercises

Run every exercise inside an **isolated temporary directory** and remove it afterward.

---

## Exercise 02.1: Initialize and Inspect a New Repository

- **Difficulty:** Beginner
- **Scenario:** Start a brand-new project repository on branch `main`.
- **Starting Conditions:** Empty temporary directory.
- **Tasks:**
  1. Run `git init -b main my-app`.
  2. Enter `my-app` and run `git status`.
  3. Check `.git/HEAD` and list `.git/refs/heads/`.
- **Expected Result:** `git status` reports `On branch main` and `No commits yet`; `.git/refs/heads/` is empty until the first commit.
- **Hints:** Remember `-b main` overrides legacy `master` defaults.

---

## Exercise 02.2: Decode `git status -sb` Output

- **Difficulty:** Beginner
- **Scenario:** Produce `A `, ` M`, `MM`, and `??` states in one repo and read them.
- **Starting Conditions:** Disposable repo with one committed file `base.txt`.
- **Tasks:**
  1. Modify `base.txt` (`v2`), stage it, then modify `base.txt` *again* (`v3`).
  2. Create `staged_new.txt` and stage it.
  3. Create `notes.tmp` without staging it.
  4. Run `git status -sb`.
- **Expected Result:** `MM base.txt`, `A  staged_new.txt`, and `?? notes.tmp` appear.
- **Hints:** Column 1 = Index vs. `HEAD`; Column 2 = Working Tree vs. Index.

---

## Exercise 02.3: Selective Staging with `-u` and `-n`

- **Difficulty:** Beginner
- **Scenario:** You edited an existing source file while keeping an untracked scratchpad file in the folder.
- **Starting Conditions:** Disposable repo with committed `main.py`.
- **Tasks:**
  1. Modify `main.py` and create `scratchpad.txt`.
  2. Run `git add -n .` to preview what `git add .` *would* stage.
  3. Run `git add -u` instead so only `main.py` is staged.
  4. Confirm `scratchpad.txt` stays untracked.
- **Expected Result:** `M  main.py` and `?? scratchpad.txt`.
- **Hints:** `-n` is dry-run; `-u` updates tracked entries only.

---

## Exercise 02.4: Amend a Forgotten File into an Unpushed Commit

- **Difficulty:** Beginner
- **Scenario:** You committed `feat.py` locally but forgot to include `test_feat.py` in that commit.
- **Starting Conditions:** Disposable repo with commit 1 (`README.md`).
- **Tasks:**
  1. Create `feat.py`, stage it, and commit `"Add greeting feature"`.
  2. Create `test_feat.py`, stage it, and fold it into the latest commit with `git commit --amend --no-edit`.
  3. Verify `git log --oneline` still shows only 2 total commits and `git show --stat HEAD` lists both `feat.py` and `test_feat.py`.
- **Expected Result:** Clean 2-commit history with both feature and test in the second commit.
- **Hints:** Only amend unpushed commits!

---

## Exercise 02.5: Search History by Path and Content

- **Difficulty:** Beginner
- **Scenario:** Locate when a specific configuration value was introduced in a multi-commit history.
- **Starting Conditions:** Empty temporary directory.
- **Tasks:**
  1. Create 3 commits: commit 1 adds `a.txt` (`timeout=10`), commit 2 adds `b.txt` (`debug=false`), commit 3 updates `a.txt` (`timeout=30`).
  2. Run `git log --oneline -- a.txt`.
  3. Run `git log -S "timeout=30" --oneline`.
- **Expected Result:** `git log -- a.txt` lists 2 commits; `-S "timeout=30"` pinpoints commit 3.
- **Hints:** Put `--` before filenames.

---

## Exercise 02.6: Compare Working Tree, Index, and Commits

- **Difficulty:** Beginner
- **Scenario:** Inspect line differences across all three trees simultaneously.
- **Starting Conditions:** Disposable repo with committed `doc.txt` (`Line A`).
- **Tasks:**
  1. Change `doc.txt` to `Line B` and run `git add doc.txt`.
  2. Change `doc.txt` on disk to `Line C` (do not stage).
  3. Run `git diff` (sees `B -> C`), `git diff --staged` (sees `A -> B`), and `git diff HEAD` (sees `A -> C`).
- **Expected Result:** Three distinct diffs matching each pair of trees.
- **Hints:** `git diff` compares Working Tree vs. Index.

---

## Exercise 02.7: Inspect Historical File Content Without Switching Branches

- **Difficulty:** Beginner
- **Scenario:** Read version 1 of `settings.json` while staying on a newer commit.
- **Starting Conditions:** Disposable repo with 2 commits editing `settings.json` (`v1` then `v2`).
- **Tasks:**
  1. Run `git show HEAD~1:settings.json`.
  2. Verify `cat settings.json` on disk still shows `v2`.
- **Expected Result:** Terminal prints `v1` while Working Directory stays untouched at `v2`.
- **Hints:** Syntax is `<revision>:<path>`.

---

## Exercise 02.8: Unstage Safely vs. Discard Working Edits

- **Difficulty:** Beginner
- **Scenario:** Practice unstaging without data loss before intentionally discarding an edit.
- **Starting Conditions:** Disposable repo with committed `app.txt` (`clean`).
- **Tasks:**
  1. Edit `app.txt` to `draft`, run `git add app.txt`.
  2. Unstage with `git restore --staged app.txt` and verify `app.txt` still contains `draft`.
  3. Now discard `draft` back to `clean` using `git restore app.txt`.
- **Expected Result:** Step 2 keeps `draft`; step 3 restores `clean`.
- **Hints:** `--staged` affects Index only; omitting it overwrites the Working Directory.

---

## Exercise 02.9: Compare `--soft` and `--mixed` Safely

- **Difficulty:** Beginner
- **Scenario:** Undo a local commit twice using `--soft` and `--mixed` to observe Index differences.
- **Starting Conditions:** Disposable repo with 2 commits (`C1` and `C2` editing `app.txt`).
- **Tasks:**
  1. Run `git reset --soft HEAD~1` and check `git status -s`.
  2. Recommit (`git commit -m "C2 again"`).
  3. Run `git reset --mixed HEAD~1` and check `git status -s`.
- **Expected Result:** `--soft` leaves `M  app.txt` (staged); `--mixed` leaves ` M app.txt` (unstaged), keeping file content intact both times.
- **Hints:** `HEAD~1` means one commit before `HEAD`.

---

## Exercise 02.10: Untrack a Committed Config File Safely

- **Difficulty:** Beginner
- **Scenario:** Stop tracking `secrets.local` without deleting it from disk.
- **Starting Conditions:** Disposable repo with `secrets.local` accidentally committed.
- **Tasks:**
  1. Run `git rm --cached secrets.local`.
  2. Add `secrets.local` to `.gitignore`, stage `.gitignore`, and commit.
  3. Verify `secrets.local` still exists on disk and `git status` is clean.
- **Expected Result:** `secrets.local` preserved locally, ignored by Git going forward.
- **Hints:** Remember `.gitignore` alone does not untrack already-committed files.

---

## Exercise 02.11: Rename and Trace History with `--follow`

- **Difficulty:** Beginner
- **Scenario:** Move a module into `src/` and verify history continuity.
- **Starting Conditions:** Disposable repo with committed `calc.py`.
- **Tasks:**
  1. Create `src/` and run `git mv calc.py src/calculator.py`.
  2. Check `git status -s` and commit.
  3. Compare `git log --oneline -- src/calculator.py` vs. `git log --follow --oneline -- src/calculator.py`.
- **Expected Result:** `--follow` includes the earlier commit before the rename.
- **Hints:** `mkdir src` before `git mv`.

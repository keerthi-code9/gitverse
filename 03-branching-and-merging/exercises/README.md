[← Module 03](../README.md) | **Exercises** | [Solutions →](./solutions.md) | [Answer Key](./answers.md)

# Module 03 — Exercises

Run every exercise inside an **isolated temporary directory** and clean up afterward.

---

## Exercise 03.1: Inspect Branch Pointer Files Inside `.git/refs/heads/`

- **Difficulty:** Beginner
- **Scenario:** Observe directly how branches are tiny files pointing to commit hashes.
- **Starting Conditions:** Disposable repo on `main` with 1 commit.
- **Tasks:**
  1. Create a branch `experiment` without switching to it (`git branch experiment`).
  2. Read `.git/refs/heads/main`, `.git/refs/heads/experiment`, and `.git/HEAD`.
  3. Switch to `experiment`, add one new commit, and compare `.git/refs/heads/main` vs. `.git/refs/heads/experiment` again.
- **Expected Result:** Initially both branch files contain the same hash; after committing on `experiment`, only `.git/refs/heads/experiment` updates.
- **Hints:** Use `cat .git/refs/heads/<branch>`.

---

## Exercise 03.2: Create, Rename, and Safely Delete Branches

- **Difficulty:** Beginner
- **Scenario:** Practice managing branch lifecycles safely.
- **Starting Conditions:** Disposable repo with 1 commit on `main`.
- **Tasks:**
  1. Create and switch to `feat/typo-name` (`git switch -c feat/typo-name`).
  2. Add a file and commit it.
  3. Rename the branch to `feat/user-profile` (`git branch -m`).
  4. Switch back to `main` and test `git branch -d feat/user-profile` (observe safe refusal).
  5. Force delete with `-D` only after confirming it's a disposable test.
- **Expected Result:** Safe delete blocks unmerged loss; `-D` removes the pointer cleanly.
- **Hints:** You cannot delete the branch you currently have checked out.

---

## Exercise 03.3: Switch Branches, Trigger Dirty-Tree Protection, and Recover from Detached `HEAD`

- **Difficulty:** Intermediate
- **Scenario:** Experience Git's uncommitted-change protection and rescue an accidental detached-`HEAD` commit.
- **Starting Conditions:** Disposable repo with `main` (2 commits editing `app.py`) and `other` (branched from commit 1, editing `app.py` differently).
- **Tasks:**
  1. While on `main`, edit `app.py` without committing and try `git switch other`. Observe Git's protection error.
  2. Discard or commit the edit on `main`, then enter detached `HEAD` at `HEAD~1` (`git switch --detach HEAD~1`).
  3. Create a commit while detached (`note.txt`), then save it into a new branch `saved-note` using `git switch -c saved-note`.
- **Expected Result:** `saved-note` preserves the commit and attaches `HEAD` cleanly.
- **Hints:** Never switch away from detached `HEAD` commits without creating a branch first.

---

## Exercise 03.4: Fast-Forward vs. Three-Way Merge

- **Difficulty:** Intermediate
- **Scenario:** Compare both merge strategies side by side.
- **Starting Conditions:** Empty temporary directory.
- **Tasks:**
  1. Initialize a repo (`main`), make commit `C1`, create `feat/ff`, make commit `C2`, switch to `main`, and run `git merge feat/ff`. Observe fast-forward output.
  2. Now create `feat/threeway`, make commit `C3`, switch to `main`, make a separate commit `C4` on a different file, then run `git merge feat/threeway -m "Merge feat/threeway"`.
  3. Inspect `git log --oneline --graph --all`.
- **Expected Result:** Merge 1 slides `main` forward without a merge commit; Merge 2 creates a 2-parent merge commit.
- **Hints:** Keep edits in step 2 on separate files so no conflict occurs yet.

---

## Exercise 03.5: Create, Inspect, and Resolve a Merge Conflict

- **Difficulty:** Intermediate
- **Scenario:** Intentionally collide two edits on the same line of `settings.ini`, inspect the conflict internals, and resolve cleanly.
- **Starting Conditions:** Disposable repo with `settings.ini` (`mode=prod`) committed on `main`.
- **Tasks:**
  1. Create `feat/staging`, change `settings.ini` to `mode=staging`, commit.
  2. Switch to `main`, change `settings.ini` to `mode=dev`, commit.
  3. Run `git merge feat/staging` to trigger the conflict.
  4. Inspect `git status` and `git ls-files -u` (observe stages 1, 2, 3).
  5. Edit `settings.ini` to `mode=staging-dev` (removing all markers), `git add settings.ini`, and `git commit --no-edit`.
- **Expected Result:** Clean 2-parent merge commit with zero leftover conflict markers.
- **Hints:** Search `settings.ini` to verify `<<<<<<<`, `=======`, and `>>>>>>>` are completely gone.

---

## Exercise 03.6: Linearize Feature History with `git rebase`

- **Difficulty:** Intermediate
- **Scenario:** Replay a diverged local feature branch onto the latest `main` so `main` can fast-forward cleanly.
- **Starting Conditions:** Disposable repo where `main` has `C1` and `C2` (`docs.txt`), and `feat/api` (branched from `C1`) has `F1` (`api.py`).
- **Tasks:**
  1. Record `feat/api`'s commit hash before rebasing.
  2. Switch to `feat/api` and run `git rebase main`.
  3. Compare `feat/api`'s new commit hash against step 1.
  4. Switch to `main`, run `git merge feat/api`, and verify `git log --oneline --graph` shows a straight line with no merge commit.
- **Expected Result:** Commit hash changed on `feat/api` and final `main` history is purely linear.
- **Hints:** Run `git rebase main` while checked out on `feat/api`.

[← Module 06](../README.md) | **Exercises** | [Solutions →](./solutions.md) | [Answer Key](./answers.md)

# Module 06 — Exercises

Perform every exercise inside an **isolated temporary directory** and remove it afterward.

---

## Exercise 06.1: Shelve Tracked + Untracked Work Safely

- **Difficulty:** Intermediate
- **Scenario:** You are mid-edit on a tracked file and created a new helper script when asked to switch to `main` urgently.
- **Starting Conditions:** Disposable repo with `main.py` committed.
- **Tasks:**
  1. Modify `main.py` and create a new untracked file `helper.py`.
  2. Run `git stash push -u -m "wip: helper and main edits"`.
  3. Verify `git status` is clean, switch/create another branch if needed, inspect `git stash list` and `git stash show -p`.
  4. Restore your work with `git stash pop`.
- **Expected Result:** Both modified `main.py` and untracked `helper.py` are cleanly shelved and restored.
- **Hints:** Remember `-u` (`--include-untracked`).

---

## Exercise 06.2: Backport a Single Bug Fix with `git cherry-pick -x`

- **Difficulty:** Intermediate
- **Scenario:** A critical fix sits inside a larger unmerged feature branch. Copy only that fix onto `main`.
- **Starting Conditions:** Disposable repo where `feat/v2` has 3 commits (`F1` feature draft, `F2` critical fix, `F3` more UI draft).
- **Tasks:**
  1. Find `F2`'s commit hash on `feat/v2`.
  2. Switch to `main` and run `git cherry-pick -x <F2-hash>`.
  3. Verify `main` received `F2`'s change without `F1` or `F3`, and `git show HEAD` includes `(cherry picked from commit ...)`.
- **Expected Result:** Only `F2`'s changes appear on `main` with provenance recorded.
- **Hints:** Use `git log feat/v2 --oneline` to grab `F2`'s hash.

---

## Exercise 06.3: Rescue a Hard-Reset Commit via `git reflog`

- **Difficulty:** Intermediate
- **Scenario:** Recover a commit accidentally wiped from `main` by `git reset --hard HEAD~1`.
- **Starting Conditions:** Disposable repo with 3 commits (`C1`, `C2`, `C3` adding `important.txt`).
- **Tasks:**
  1. Run `git reset --hard HEAD~1` (now `important.txt` vanishes from Working Directory and `git log`).
  2. Run `git reflog -n 5` and identify `C3`'s hash.
  3. Create a recovery branch `git switch -c recovery <C3-hash>` and verify `important.txt` is back!
- **Expected Result:** `important.txt` and commit `C3` fully restored.
- **Hints:** Look for the entry right before `reset: moving to HEAD~1`.

---

## Exercise 06.4: Revert a Buggy Commit in the Middle of Shared History

- **Difficulty:** Intermediate
- **Scenario:** Commit `C2` added a broken setting (`DEBUG=True`), followed by valid commit `C3`. Undo `C2` safely without rewriting history.
- **Starting Conditions:** Disposable repo with `C1` (`app.py`), `C2` (`config.ini` with `DEBUG=True`), `C3` (`README.md`).
- **Tasks:**
  1. Run `git revert --no-edit HEAD~1`.
  2. Verify `README.md` (`C3`) stays intact while `C2` is reversed by a new `C4` commit.
- **Expected Result:** 4 commits total in `git log`, safe for pushing to shared `main`.
- **Hints:** `HEAD~1` targets `C2`.

---

## Exercise 06.5: Compare Annotated vs. Lightweight Tags and Push to a Bare Remote

- **Difficulty:** Intermediate
- **Scenario:** Tag a release properly and verify how tags behave on `git push`.
- **Starting Conditions:** Bare `origin.git` cloned into `app` with 1 commit.
- **Tasks:**
  1. Create a lightweight tag `v0.1-lw` and an annotated tag `v1.0.0` (`git tag -a v1.0.0 -m "Release 1.0.0"`).
  2. Compare `git cat-file -t v0.1-lw` vs. `git cat-file -t v1.0.0`.
  3. Run plain `git push` (note tags aren't pushed!), then push `v1.0.0` explicitly with `git push origin v1.0.0`.
- **Expected Result:** `v0.1-lw` is type `commit`, `v1.0.0` is type `tag`, and `v1.0.0` appears on `origin.git`.
- **Hints:** Inspect remote tags using `git ls-remote --tags origin`.

---

## Exercise 06.6: Squash, Reword, and Drop Messy Commits

- **Difficulty:** Advanced
- **Scenario:** Clean up 3 sloppy unpushed commits on `feat/polish` before opening a PR.
- **Starting Conditions:** Disposable repo where `main` has `C1`, and `feat/polish` has `F1` (`feat: add calc`), `F2` (`oops fix typo`), `F3` (`temp debug file`).
- **Tasks:**
  1. Use `git rebase -i main` (interactively or via `GIT_SEQUENCE_EDITOR`) to `pick` `F1`, `fixup` `F2`, and `drop` `F3`.
  2. Verify `git log --oneline` shows only 1 clean commit on top of `main`.
- **Expected Result:** Clean 1-commit feature branch without `F3`'s debug file.
- **Hints:** Remember `rebase -i` lists oldest commit at the top.

---

## Exercise 06.7: Write Negation Rules & Debug with `git check-ignore -v`

- **Difficulty:** Intermediate
- **Scenario:** Ignore everything inside `logs/` except `logs/audit.log`.
- **Starting Conditions:** Disposable repo.
- **Tasks:**
  1. Write `.gitignore` using `logs/*` and `!logs/audit.log`.
  2. Create `logs/app.log`, `logs/error.log`, and `logs/audit.log`.
  3. Run `git status -s` and `git check-ignore -v logs/app.log logs/audit.log`.
- **Expected Result:** Only `logs/audit.log` shows as untracked (`??`), while `logs/app.log` matches `.gitignore:1:logs/*`.
- **Hints:** Ignore `logs/*` (contents), NOT `logs/` (directory), so negation can work.

---

## Exercise 06.8: Automate Bug Hunting Across 16 Commits with `git bisect run`

- **Difficulty:** Advanced
- **Scenario:** Out of 16 sequential commits, one unknown commit changed `STATUS=PASS` to `STATUS=FAIL`. Locate it automatically.
- **Starting Conditions:** Empty temporary directory.
- **Tasks:**
  1. Generate 16 commits (`#1`..`#16`) where commits `1..10` write `STATUS=PASS` to `status.txt` and commits `11..16` write `STATUS=FAIL`.
  2. Start `git bisect start HEAD <commit-1-hash>`.
  3. Run `git bisect run sh -c 'grep -q "STATUS=PASS" status.txt'`.
  4. Verify Git identifies Commit `#11`, then run `git bisect reset`.
- **Expected Result:** Commit `#11` pinpointed in ~4 steps, returning cleanly to `main`.
- **Hints:** Always finish with `git bisect reset`.

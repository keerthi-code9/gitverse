[← Intermediate](../intermediate/README.md) | [Practice Lab](../README.md) | [Solutions →](../solutions/README.md)

# Practice Lab — Advanced

Perform every challenge inside an isolated temporary directory (`WORK_DIR=$(mktemp -d)`). Solutions live separately in [Advanced Solutions](../solutions/advanced-solutions.md).

---

## A1 — Polish Branch History with Interactive Rebase

- **Objective:** On a private branch `feat/cleanup` with 4 commits (`feat: core`, `wip typo`, `add debug file`, `add unit test`), use `git rebase -i main` to fold `wip typo` via `fixup`, `drop` the debug commit, and keep `feat: core` + `add unit test`.
- **Completion Criteria:**
  1. `feat/cleanup` has exactly 2 clean commits on top of `main`.
  2. The debug file is completely absent from `feat/cleanup`'s tip tree.

## A2 — Backport a Fix with `git cherry-pick -x`

- **Objective:** Extract only the middle bug-fix commit from an unmerged 3-commit branch `feat/v2` onto `release/1.0`.
- **Completion Criteria:**
  1. `release/1.0` gains only the bug-fix file/change.
  2. `git show HEAD` on `release/1.0` displays `(cherry picked from commit ...)`.

## A3 — Recover Dropped Commits via `git reflog`

- **Objective:** Create 3 commits on `feat/rescue`, run `git switch main && git branch -D feat/rescue`, then recover all 3 commits back onto `feat/rescue` using `git reflog`.
- **Completion Criteria:**
  1. `feat/rescue` restored to its exact tip commit before deletion.
  2. `git log feat/rescue --oneline` shows all 3 commits intact.

## A4 — Locate a Regression Automatically with `git bisect run`

- **Objective:** Generate 20 sequential commits where commit `#14` changes `check.txt` from `OK` to `BROKEN`, then pinpoint commit `#14` automatically using `git bisect run` and return cleanly to `main`.
- **Completion Criteria:**
  1. `git bisect` reports `Commit #14` as the first bad commit.
  2. `git bisect reset` restores `HEAD` to `main` (not detached).

## A5 — Undo an Incorrect Shared Change Safely

- **Objective:** Given `origin.git` with `dev1` and `dev2` synced at `C3` (where `C2` introduced `RATE_LIMIT=0`), safely reverse `C2` without rewriting shared history and sync `dev2` via `--ff-only`.
- **Completion Criteria:**
  1. `C3` stays intact; `C4` reverts `C2` (`RATE_LIMIT` restored).
  2. `dev2` updates with `git pull --ff-only` with zero conflicts.

## A6 — Manage Annotated Tags and Release Hotfix

- **Objective:** Tag `v1.0.0` (`-a`) on `main`, advance `main` with an unreleased `1.1` commit, branch `hotfix/1.0.1` from tag `v1.0.0`, fix a bug, tag `v1.0.1`, push tags to `origin.git`, and backport the hotfix commit to `main`.
- **Completion Criteria:**
  1. `v1.0.1` contains the hotfix **without** the unreleased `1.1` commit.
  2. `origin.git` holds both `v1.0.0` and `v1.0.1` annotated tags (`git ls-remote --tags origin`).
  3. `main` contains both the `1.1` commit and the backported hotfix.

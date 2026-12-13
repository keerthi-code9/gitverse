[← Beginner](../beginner/README.md) | [Practice Lab](../README.md) | [Advanced →](../advanced/README.md)

# Practice Lab — Intermediate

Perform every challenge inside an isolated temporary directory (`WORK_DIR=$(mktemp -d)`). Solutions live separately in [Intermediate Solutions](../solutions/intermediate-solutions.md).

---

## I1 — Create and Manage Parallel Branches

- **Objective:** Create two independent feature branches (`feat/search` and `feat/export`) from `main`, commit work on each, and inspect the diverged DAG.
- **Completion Criteria:**
  1. `main` stays at `C1`.
  2. `feat/search` adds `search.py`; `feat/export` adds `export.py`.
  3. `git log --oneline --graph --all` clearly displays two parallel branches sharing base `C1`.

## I2 — Fast-Forward vs. Three-Way Merge

- **Objective:** Merge `feat/search` into `main` (fast-forward), then merge `feat/export` into `main` (three-way merge), and clean up both branches.
- **Starting Conditions:** Repository from I1.
- **Completion Criteria:**
  1. `feat/search` advances `main` without a merge commit.
  2. `feat/export` creates a 2-parent merge commit on `main`.
  3. `git branch -d feat/search feat/export` succeeds cleanly.

## I3 — Resolve a Realistic Merge Conflict

- **Objective:** Trigger a same-line conflict in `config.json` (`"timeout": 10` → `30` on `main`, `60` on `feat/retry`), inspect `git ls-files -u`, and resolve cleanly to `45`.
- **Completion Criteria:**
  1. Conflict markers completely removed.
  2. `git log --oneline --graph -4` shows a resolved 2-parent merge commit.

## I4 — Synchronize Two Clones via Bare Remote

- **Objective:** Set up `origin.git` (`--bare`), clone into `dev1` and `dev2`, trigger a non-fast-forward rejection on `dev2`, and sync cleanly via `git pull --rebase`.
- **Completion Criteria:**
  1. `dev2` integrates `dev1`'s commit linearly without an extra merge commit.
  2. `dev1` fast-forwards via `git pull --ff-only` so both clones share identical `HEAD` hashes.

## I5 — Simulated Pull Request Lifecycle

- **Objective:** Simulate opening a PR branch `feat/validation`, responding to reviewer feedback with a follow-up commit on the same branch, inspecting `git diff main...origin/feat/validation`, and merging with `--no-ff`.
- **Completion Criteria:**
  1. PR branch contains 2 commits (`initial validation` + `review fix`).
  2. `main` integrates the PR cleanly and deletes `feat/validation` locally and remotely.

## I6 — Simulated Team Collaboration with Upstream Fork

- **Objective:** Simulate `upstream.git`, `fork.git`, and a local `contrib` clone with both `origin` and `upstream` configured; advance `upstream.git` and sync `contrib` and `fork.git` without merge noise.
- **Completion Criteria:**
  1. `git remote -v` lists both `origin` and `upstream`.
  2. Local `main` and `origin/main` fast-forward cleanly to `upstream/main`.

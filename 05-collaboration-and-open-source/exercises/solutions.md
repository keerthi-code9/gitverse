[← Exercises](./README.md) | [Module 05](../README.md) | [Answer Key](./answers.md)

# Module 05 — Exercise Solutions

---

## Solution 05.1

1. **Team A (Web Startup):** **GitHub Flow** — keeps `main` always deployable with short-lived PRs and zero overhead of maintaining `develop` / `release/*`. *Trade-off:* requires reliable automated tests before merging.
2. **Team B (Public OSS CLI):** **Forking + Pull Request Workflow** — untrusted external contributors work safely in personal forks and submit PRs for maintainer review. *Trade-off:* contributors must manage `origin` + `upstream` remotes.
3. **Team C (Scheduled Quarterly Releases):** **Git Flow** (or Release Branching) — isolates stabilization on `release/*` while `develop` continues accepting next-quarter features and `hotfix/*` patches older tags. *Trade-off:* higher branch management and back-merge overhead.

---

## Solution 05.2

**Issue Draft:**
- **Title:** `parser.py raises IndexError on empty input file`
- **Environment:** Python 3.12, OS: Ubuntu 24.04, commit `a1b2c3d`
- **Steps to Reproduce:** Run `python parser.py empty.csv` on a 0-byte file.
- **Expected Behavior:** Print `"Empty file: 0 records parsed"` and exit cleanly.
- **Actual Behavior:** Crashes with `IndexError: list index out of range` at line 14.

**Linked Commit:**
```text
fix(parser): return empty list on zero-byte input files

Prevents IndexError when reading header row from empty CSV input.

Fixes #15
```

---

## Solution 05.3

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main origin.git
git clone origin.git dev
cd dev
printf 'base\n' > app.py && git add app.py && git commit -m "C1"
git push -u origin main

git switch -c feat/greeting
printf 'def greet(): return "hi"\n' > greet.py && git add greet.py && git commit -m "WIP add greet"
printf 'def greet(): return "hello"\n' > greet.py && git add greet.py && git commit -m "fix typo"
git push -u origin feat/greeting

# Review fix pushed to same branch
printf 'def greet():\n    """Return greeting."""\n    return "hello"\n' > greet.py
git add greet.py && git commit -m "docs: add docstring"
git push

# Simulate Squash and Merge onto main
git switch main
git merge --squash feat/greeting
git commit -m "feat: add greeting (#1)"
git log --oneline
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 05.4

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'price = 100\n' > billing.py && git add billing.py && git commit -m "C1: base billing"

git switch -c feat/discount
printf 'def discount(p, pct):\n    return p - pct\n' >> billing.py
git add billing.py && git commit -m "feat: add discount helper"

git switch main
printf '# Billing\n' > README.md && git add README.md && git commit -m "C2: docs"

git diff main...feat/discount
cd ~ && rm -rf "$WORK_DIR"
```

**Sample Review Comments:**
1. **Blocking bug:** `"In discount(p, pct), p - pct subtracts a flat amount instead of a percentage. Should this be p * (1 - pct / 100) with validation for 0 <= pct <= 100? Also, please add unit tests covering 0%, 25%, and 100%."`
2. **Optional (`nit:`):** `"nit: consider renaming pct to percent_off for immediate clarity at call sites."`

---

## Solution 05.5

**Five Protection Rules on `main`:**
1. Require a Pull Request before merging.
2. Require at least 1–2 approving reviews (and dismiss stale approvals on new commits).
3. Require review from Code Owners.
4. Require CI status checks (`test`, `lint`) to pass and branch to be up to date.
5. Block force-pushes and block deletions of `main`.

**`.github/CODEOWNERS`:**
```text
* @org/core-maintainers
/web/ @org/frontend
/api/ @org/backend
SECURITY.md @org/security
```

---

## Solution 05.6

1. `fix(auth): prevent crash when login email is blank`
2. `feat(settings): add dark mode toggle`
3. `docs(readme): update installation instructions`
4. `feat(api)!: rename userId field to accountId` (with footer `BREAKING CHANGE: userId renamed to accountId in v2 response payload`)

---

## Solution 05.7

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main upstream.git
git clone upstream.git maintainer
printf 'Helo world\n' > maintainer/README.md
git -C maintainer add README.md && git -C maintainer commit -m "Initial README"
git -C maintainer push -u origin main

git clone --bare upstream.git fork.git
git clone fork.git contrib
git -C contrib remote add upstream "$WORK_DIR/upstream.git"

# Sync main, create feature branch, fix typo, push to fork
git -C contrib fetch upstream
git -C contrib switch main
git -C contrib merge --ff-only upstream/main
git -C contrib switch -c docs/fix-example
printf 'Hello world\n' > contrib/README.md
git -C contrib add README.md && git -C contrib commit -m "docs: fix typo in README"
git -C contrib push -u origin docs/fix-example

# Simulate maintainer pulling PR branch into upstream/main
git -C maintainer fetch "$WORK_DIR/fork.git" docs/fix-example
git -C maintainer merge --no-ff FETCH_HEAD -m "Merge PR #1: fix typo in README"
git -C maintainer push origin main

# Contributor syncs local main and cleans up branch
git -C contrib fetch upstream
git -C contrib switch main
git -C contrib merge --ff-only upstream/main
git -C contrib push origin main
git -C contrib branch -d docs/fix-example
git -C contrib push origin --delete docs/fix-example
cd ~ && rm -rf "$WORK_DIR"
```

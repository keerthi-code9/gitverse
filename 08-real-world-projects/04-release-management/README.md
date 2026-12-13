[← Project 03](../03-open-source-simulation/README.md) | [Module 08](../README.md) | [Visual Guides →](../../visual-guides/README.md)

# Project 04 — Release Management

## Objectives

Simulate a production release engineering workflow using **Semantic Versioning (`MAJOR.MINOR.PATCH`)**, release branches, release notes, bug fixes during release stabilization, and an urgent production **hotfix** backported cleanly:
- Tag `v1.0.0` on `main`.
- Create `release/1.1` for stabilizing `1.1.0` while `main` keeps accepting new `1.2.0` features.
- Fix a release blocker on `release/1.1`, tag `v1.1.0`, generate structured release notes, and merge stabilization fixes back to `main`.
- Ship an urgent production `hotfix/1.1.1` branched from `v1.1.0`, tag `v1.1.1`, and back-merge into `main`.

---

## Prerequisites

- [Module 05 — Conventional Commits](../../05-collaboration-and-open-source/conventional-commits.md)
- [Module 06 — `git tags`](../../06-advanced-git/git-tags.md) and [`git cherry-pick`](../../06-advanced-git/git-cherry-pick.md)

---

## Semantic Versioning Quick Refresher

- **`MAJOR` (`2.0.0`):** Breaking API or behavior changes.
- **`MINOR` (`1.1.0`):** Backward-compatible new features.
- **`PATCH` (`1.1.1`):** Backward-compatible bug fixes / security hotfixes.

---

## Implementation Steps (Isolated Sandbox)

### Step 1 — Bootstrap Repository and Ship `v1.0.0`

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main origin.git
git clone origin.git repo
cd repo
git config --local user.name "Release Eng"
git config --local user.email "release@example.dev"

printf 'VERSION = "1.0.0"\n' > version.py
printf 'def run(): return "v1.0"\n' > app.py
git add . && git commit -m "feat: initial v1.0.0 application"
git tag -a v1.0.0 -m "Release v1.0.0"
git push -u origin main
git push origin v1.0.0
```

### Step 2 — Add `1.1` Features and Cut `release/1.1` Stabilization Branch

```bash
git switch -c feat/export
printf 'def export_csv(): return "csv"\n' >> app.py
git add app.py && git commit -m "feat(export): add CSV exporter"
git switch main
git merge --no-ff feat/export -m "Merge feat/export into main"
git branch -d feat/export

# Freeze feature set for 1.1 on release/1.1
git switch -c release/1.1
printf 'VERSION = "1.1.0-rc1"\n' > version.py
git add version.py && git commit -m "chore(release): prepare 1.1.0 release branch"
```

### Step 3 — Meanwhile `main` Moves Toward `1.2`, While `release/1.1` Fixes a Blocker

```bash
# New 1.2 work lands on main without destabilizing 1.1!
git switch main
printf 'def import_json(): return "json"\n' >> app.py
git add app.py && git commit -m "feat(import): start JSON importer for 1.2"

# Fix a bug found during QA on release/1.1
git switch release/1.1
printf 'VERSION = "1.1.0"\n' > version.py
git add version.py && git commit -m "fix(release): finalize v1.1.0 version metadata"
git tag -a v1.1.0 -m "Release v1.1.0"
```

### Step 4 — Generate Release Notes & Merge `release/1.1` Fixes Back to `main`

```bash
# Generate changelog between v1.0.0 and v1.1.0
git log v1.0.0..v1.1.0 --oneline --no-merges

# Merge release/1.1 back to main (preserving main's 1.2 feature)
git switch main
git merge --no-ff release/1.1 -m "Merge release/1.1 back into main"
git push origin main
git push origin v1.1.0
```

### Step 5 — Urgent Production Hotfix (`v1.1.1`) From `v1.1.0` Tag

Suppose `v1.1.0` has an urgent production bug, and `main` already has unreleased `1.2` code that cannot ship yet! Branch `hotfix/1.1.1` directly from tag `v1.1.0`:

```bash
git switch -c hotfix/1.1.1 v1.1.0
printf 'VERSION = "1.1.1"\n' > version.py
git add version.py && git commit -m "fix(hotfix): patch urgent production bug in v1.1.1"
git tag -a v1.1.1 -m "Hotfix release v1.1.1"
git push origin v1.1.1

# Cherry-pick or merge the hotfix commit back into main so 1.2 doesn't regress!
HOTFIX_HASH=$(git rev-parse HEAD)
git switch main
git cherry-pick -x "$HOTFIX_HASH"
git push origin main
git branch -d hotfix/1.1.1 release/1.1
```

---

## Expected Final Result

```bash
git tag -n1
git log --oneline --graph --decorate -10
```

- Annotated tags `v1.0.0`, `v1.1.0`, and `v1.1.1` exist locally and on `origin.git`.
- `v1.1.1` includes the hotfix *without* leaking unreleased `1.2` `import_json` code into production `1.1.1`.
- `main` includes both the `1.2` feature and the backported hotfix.

Cleanup:

```bash
cd ~ && rm -rf "$WORK_DIR"
```

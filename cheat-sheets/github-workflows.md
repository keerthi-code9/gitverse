[← Git Commands](./git-commands.md) | [Cheat Sheets](./README.md) | [Troubleshooting →](./troubleshooting.md)

# GitHub Workflows Cheat Sheet

---

## 1. Daily Team Cycle (GitHub Flow)

```bash
git switch main
git pull --ff-only origin main
git switch -c feat/short-description
# ... edit, test, stage, commit ...
git push -u origin feat/short-description
# Open Pull Request on GitHub -> Pass CI + Code Review -> Merge
# After PR merges:
git switch main
git pull --ff-only origin main
git branch -d feat/short-description
```

---

## 2. Open-Source Fork + `upstream` Sync Cycle

```bash
# One-time setup after forking on GitHub:
git clone git@github.com:<you>/<repo>.git
cd <repo>
git remote add upstream git@github.com:<org>/<repo>.git

# Before every new contribution:
git fetch upstream --prune
git switch main
git merge --ff-only upstream/main
git push origin main

# Create branch for issue #N:
git switch -c fix/N-short-title main
# ... edit, run tests, commit ...
git push -u origin fix/N-short-title
```

---

## 3. Conventional Commits Quick Guide

| Prefix | Meaning | SemVer Bump |
| :--- | :--- | :--- |
| `feat:` / `feat(scope):` | New user-facing feature | `MINOR` |
| `fix:` / `fix(scope):` | Bug fix | `PATCH` |
| `docs:` | Documentation changes only | — |
| `test:` | Adding or updating tests | — |
| `refactor:` | Code cleanup without behavior change | — |
| `chore:` / `ci:` / `build:` | Maintenance, build, or CI config | — |
| `feat!:` / `BREAKING CHANGE:` | Incompatible API/behavior change | `MAJOR` |

---

## 4. Pull Request Linking Keywords

Include any of these in a PR description (targeting the default branch) to close Issue `#42` automatically upon merge:
- `Fixes #42`
- `Closes #42`
- `Resolves #42`

For partial progress without closing the issue yet: `Relates to #42` or `Part of #42`.

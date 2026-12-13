[← Project 01](../01-personal-project-workflow/README.md) | [Module 08](../README.md) | [Next: Project 03 →](../03-open-source-simulation/README.md)

# Project 02 — Team Collaboration

## Objectives

Simulate a three-developer engineering team (**Asha**, **Bram**, and **Chloe**) sharing a central repository (`team-repo.git`), demonstrating:
- Setting up a shared remote and three independent developer clones.
- Working concurrently on separate feature branches (`feat/auth`, `feat/ui`, `docs/setup`).
- Simulating Pull Request review feedback and branch-protection discipline (no direct commits to `main`).
- Encountering and resolving a real **merge conflict** when two teammates edit `routes.py` simultaneously.
- Syncing all clones after integration.

---

## Prerequisites

- [Module 04 — GitHub and Remote Repositories](../../04-github-and-remote-repositories/README.md)
- [Module 05 — Collaboration and Open Source](../../05-collaboration-and-open-source/README.md)

---

## Architecture Diagram

```mermaid
flowchart LR
    REM["Shared Bare Remote (team-repo.git)"]
    A["Asha (dev-asha) -> feat/auth"] <-->|"push / fetch"| REM
    B["Bram (dev-bram) -> feat/ui"] <-->|"push / fetch"| REM
    C["Chloe (dev-chloe) -> Maintainer / Reviewer"] <-->|"fetch / review / merge to main"| REM
```

---

## Implementation Steps (Isolated Sandbox)

### Step 1 — Bootstrap Shared Bare Remote + Three Developer Clones

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main team-repo.git

git clone team-repo.git dev-chloe
git -C dev-chloe config --local user.name "Chloe"
git -C dev-chloe config --local user.email "chloe@team.local"
printf '# Team App\n' > dev-chloe/README.md
printf 'ROUTES = ["/"]\n' > dev-chloe/routes.py
git -C dev-chloe add . && git -C dev-chloe commit -m "chore: initial project structure"
git -C dev-chloe push -u origin main

git clone team-repo.git dev-asha
git -C dev-asha config --local user.name "Asha"
git -C dev-asha config --local user.email "asha@team.local"

git clone team-repo.git dev-bram
git -C dev-bram config --local user.name "Bram"
git -C dev-bram config --local user.email "bram@team.local"
```

### Step 2 — Asha and Bram Create Parallel Feature Branches (Both Touch `routes.py`!)

```bash
# Asha works on feat/auth
git -C dev-asha switch -c feat/auth
printf 'ROUTES = ["/", "/login"]\n' > dev-asha/routes.py
git -C dev-asha add routes.py
git -C dev-asha commit -m "feat(auth): register /login route"
git -C dev-asha push -u origin feat/auth

# Bram works on feat/ui concurrently from the same base
git -C dev-bram switch -c feat/ui
printf 'ROUTES = ["/", "/dashboard"]\n' > dev-bram/routes.py
git -C dev-bram add routes.py
git -C dev-bram commit -m "feat(ui): register /dashboard route"
git -C dev-bram push -u origin feat/ui
```

### Step 3 — Chloe Reviews & Merges Asha's PR #1 to Protected `main`

```bash
cd "$WORK_DIR/dev-chloe"
git fetch origin
# Review diff before merging (simulated PR review)
git diff main...origin/feat/auth
git switch main
git merge --no-ff origin/feat/auth -m "Merge PR #1 (Asha): add /login route"
git push origin main
git push origin --delete feat/auth
```

### Step 4 — Bram Syncs `main`, Resolves Conflict, and Updates PR #2

Now `origin/main` has `"/login"`, conflicting with Bram's `"/dashboard"`! Bram resolves it locally on `feat/ui`:

```bash
cd "$WORK_DIR/dev-bram"
git fetch origin
git merge origin/main || true
# Conflict in routes.py! Resolve to include BOTH routes:
printf 'ROUTES = ["/", "/login", "/dashboard"]\n' > routes.py
git add routes.py
git commit -m "chore: merge main and preserve both /login and /dashboard routes"
git push origin feat/ui
```

### Step 5 — Chloe Approves & Merges PR #2, Everyone Syncs Cleanly

```bash
cd "$WORK_DIR/dev-chloe"
git fetch origin --prune
git diff main...origin/feat/ui
git merge --no-ff origin/feat/ui -m "Merge PR #2 (Bram): add /dashboard route"
git push origin main
git push origin --delete feat/ui

# Both Asha and Bram fast-forward main and clean up local feature branches:
git -C "$WORK_DIR/dev-asha" fetch origin --prune
git -C "$WORK_DIR/dev-asha" switch main
git -C "$WORK_DIR/dev-asha" merge --ff-only origin/main
git -C "$WORK_DIR/dev-asha" branch -d feat/auth

git -C "$WORK_DIR/dev-bram" fetch origin --prune
git -C "$WORK_DIR/dev-bram" switch main
git -C "$WORK_DIR/dev-bram" merge --ff-only origin/main
git -C "$WORK_DIR/dev-bram" branch -d feat/ui
```

---

## Expected Final Result

```bash
git -C "$WORK_DIR/dev-chloe" log --oneline --graph --decorate
cat "$WORK_DIR/dev-asha/routes.py"
```

- `routes.py` contains `ROUTES = ["/", "/login", "/dashboard"]` across all three developers' `main` branches.
- Both `feat/auth` and `feat/ui` are cleanly deleted locally and on `origin`.
- History shows clean PR merge commits with authorship preserved (`Asha`, `Bram`, `Chloe`).

Cleanup:

```bash
cd ~ && rm -rf "$WORK_DIR"
```

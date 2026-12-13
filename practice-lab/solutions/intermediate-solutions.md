[← Solutions Index](./README.md) | [Intermediate Lab](../intermediate/README.md)

# Practice Lab — Intermediate Solutions

---

## I1 — Create and Manage Parallel Branches

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main app && cd app
git config --local user.name "Learner" && git config --local user.email "learner@gitverse.local"
printf 'base\n' > app.py && git add app.py && git commit -m "C1: base"

git switch -c feat/search
printf 'search\n' > search.py && git add search.py && git commit -m "feat: add search"

git switch -c feat/export main
printf 'export\n' > export.py && git add export.py && git commit -m "feat: add export"

git log --oneline --graph --all --decorate
```

## I2 — Fast-Forward vs. Three-Way Merge

```bash
git switch main
git merge feat/search
git merge --no-ff feat/export -m "Merge feat/export into main"
git branch -d feat/search feat/export
git log --oneline --graph
cd ~ && rm -rf "$WORK_DIR"
```

## I3 — Resolve a Realistic Merge Conflict

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf '{"timeout": 10}\n' > config.json && git add config.json && git commit -m "C1"
git switch -c feat/retry
printf '{"timeout": 60}\n' > config.json && git add config.json && git commit -m "F1: 60"
git switch main
printf '{"timeout": 30}\n' > config.json && git add config.json && git commit -m "C2: 30"
git merge feat/retry || true
git ls-files -u
printf '{"timeout": 45}\n' > config.json
git add config.json
git commit --no-edit
git log --oneline --graph -4
cd ~ && rm -rf "$WORK_DIR"
```

## I4 — Synchronize Two Clones via Bare Remote

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main origin.git
git clone origin.git dev1
git -C dev1 config --local user.name "Dev1" && git -C dev1 config --local user.email "d1@local"
printf '1\n' > dev1/a.txt && git -C dev1 add a.txt && git -C dev1 commit -m "C1"
git -C dev1 push -u origin main

git clone origin.git dev2
git -C dev2 config --local user.name "Dev2" && git -C dev2 config --local user.email "d2@local"
printf '2\n' > dev1/b.txt && git -C dev1 add b.txt && git -C dev1 commit -m "C2"
git -C dev1 push origin main

printf '3\n' > dev2/c.txt && git -C dev2 add c.txt && git -C dev2 commit -m "C3"
git -C dev2 push origin main || true
git -C dev2 pull --rebase
git -C dev2 push origin main

git -C dev1 pull --ff-only
git -C dev1 rev-parse HEAD
git -C dev2 rev-parse HEAD
cd ~ && rm -rf "$WORK_DIR"
```

## I5 — Simulated Pull Request Lifecycle

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main origin.git
git clone origin.git dev && cd dev
git config --local user.name "Dev" && git config --local user.email "dev@local"
printf 'v1\n' > app.py && git add app.py && git commit -m "C1" && git push -u origin main

git switch -c feat/validation
printf 'def ok(x): return bool(x)\n' > val.py && git add val.py && git commit -m "feat: initial validation"
git push -u origin feat/validation

printf 'def ok(x): return isinstance(x, str) and len(x) > 0\n' > val.py
git add val.py && git commit -m "fix: address review feedback"
git push

git switch main
git diff main...origin/feat/validation
git merge --no-ff origin/feat/validation -m "Merge PR #1: validation"
git push origin main
git branch -d feat/validation
git push origin --delete feat/validation
cd ~ && rm -rf "$WORK_DIR"
```

## I6 — Simulated Team Collaboration with Upstream Fork

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main upstream.git
git clone upstream.git maint
git -C maint config --local user.name "Maint" && git -C maint config --local user.email "m@local"
git -C maint commit --allow-empty -m "U1" && git -C maint push -u origin main

git clone --bare upstream.git fork.git
git clone fork.git contrib
git -C contrib remote add upstream "$WORK_DIR/upstream.git"
git -C contrib remote -v

git -C maint commit --allow-empty -m "U2" && git -C maint push origin main
git -C contrib fetch upstream
git -C contrib switch main
git -C contrib merge --ff-only upstream/main
git -C contrib push origin main
cd ~ && rm -rf "$WORK_DIR"
```

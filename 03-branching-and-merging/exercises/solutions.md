[← Exercises](./README.md) | [Module 03](../README.md) | [Answer Key](./answers.md)

# Module 03 — Exercise Solutions

---

## Solution 03.1

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf '1\n' > a.txt && git add a.txt && git commit -m "C1"
git branch experiment
cat .git/refs/heads/main
cat .git/refs/heads/experiment
cat .git/HEAD

git switch experiment
printf '2\n' > b.txt && git add b.txt && git commit -m "C2 on experiment"
cat .git/refs/heads/main
cat .git/refs/heads/experiment
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 03.2

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'base\n' > a.txt && git add a.txt && git commit -m "Init"
git switch -c feat/typo-name
printf 'profile\n' > profile.txt && git add profile.txt && git commit -m "Add profile"
git branch -m feat/user-profile
git switch main
git branch -d feat/user-profile || true
git branch -D feat/user-profile
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 03.3

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > app.py && git add app.py && git commit -m "C1"
git switch -c other
printf 'other-v2\n' > app.py && git add app.py && git commit -m "Other v2"
git switch main
printf 'main-v2\n' > app.py && git add app.py && git commit -m "Main v2"

# Trigger dirty-tree block
printf 'dirty\n' > app.py
git switch other || true
git restore app.py

# Detached HEAD rescue
git switch --detach HEAD~1
printf 'rescued\n' > note.txt && git add note.txt && git commit -m "Detached work"
git switch -c saved-note
git log --oneline -2
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 03.4

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf '1\n' > base.txt && git add base.txt && git commit -m "C1"

# Part 1: Fast-forward
git switch -c feat/ff
printf '2\n' > ff.txt && git add ff.txt && git commit -m "C2"
git switch main
git merge feat/ff

# Part 2: Three-way
git switch -c feat/threeway
printf '3\n' > three.txt && git add three.txt && git commit -m "C3"
git switch main
printf '4\n' > main_only.txt && git add main_only.txt && git commit -m "C4"
git merge feat/threeway -m "Merge feat/threeway"
git log --oneline --graph --all
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 03.5

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'mode=prod\n' > settings.ini && git add settings.ini && git commit -m "C1"

git switch -c feat/staging
printf 'mode=staging\n' > settings.ini && git add settings.ini && git commit -m "Use staging"

git switch main
printf 'mode=dev\n' > settings.ini && git add settings.ini && git commit -m "Use dev"

git merge feat/staging || true
git status
git ls-files -u

printf 'mode=staging-dev\n' > settings.ini
git add settings.ini
git commit --no-edit
git log --oneline --graph
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 03.6

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'base\n' > base.txt && git add base.txt && git commit -m "C1"

git switch -c feat/api
printf 'api\n' > api.py && git add api.py && git commit -m "F1: add api"
git rev-parse HEAD

git switch main
printf 'docs\n' > docs.txt && git add docs.txt && git commit -m "C2: add docs"

git switch feat/api
git rebase main
git rev-parse HEAD

git switch main
git merge feat/api
git log --oneline --graph
cd ~ && rm -rf "$WORK_DIR"
```

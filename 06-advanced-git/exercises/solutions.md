[← Exercises](./README.md) | [Module 06](../README.md) | [Answer Key](./answers.md)

# Module 06 — Exercise Solutions

---

## Solution 06.1

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > main.py && git add main.py && git commit -m "Base"
printf 'v2\n' > main.py
printf 'def h(): pass\n' > helper.py
git stash push -u -m "wip: helper and main edits"
git status
git stash list
git stash show -p
git stash pop
git status -s
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 06.2

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'base\n' > app.py && git add app.py && git commit -m "Base"

git switch -c feat/v2
printf 'draft1\n' > draft1.py && git add draft1.py && git commit -m "F1: draft UI"
printf 'fixed=True\n' > fix.py && git add fix.py && git commit -m "F2: critical fix"
F2=$(git rev-parse HEAD)
printf 'draft2\n' > draft2.py && git add draft2.py && git commit -m "F3: draft settings"

git switch main
git cherry-pick -x "$F2"
git show HEAD
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 06.3

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf '1\n' > a.txt && git add a.txt && git commit -m "C1"
printf '2\n' > b.txt && git add b.txt && git commit -m "C2"
printf 'critical\n' > important.txt && git add important.txt && git commit -m "C3: critical"

git reset --hard HEAD~1
git reflog -n 5
LOST_HASH=$(git reflog -n 2 --format="%H" | tail -n 1)
git switch -c recovery "$LOST_HASH"
cat important.txt
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 06.4

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'ok\n' > app.py && git add app.py && git commit -m "C1"
printf 'DEBUG=True\n' > config.ini && git add config.ini && git commit -m "C2: buggy debug"
printf '# Docs\n' > README.md && git add README.md && git commit -m "C3: docs"

git revert --no-edit HEAD~1
git log --oneline
ls -la
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 06.5

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main origin.git
git clone origin.git app
cd app
printf 'v1\n' > app.py && git add app.py && git commit -m "Initial"
git push -u origin main

git tag v0.1-lw
git tag -a v1.0.0 -m "Release 1.0.0"
git cat-file -t v0.1-lw
git cat-file -t v1.0.0
git push
git ls-remote --tags origin
git push origin v1.0.0
git ls-remote --tags origin
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 06.6

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'base\n' > app.py && git add app.py && git commit -m "C1"

git switch -c feat/polish
printf 'def add(a,b): return a+b\n' > calc.py && git add calc.py && git commit -m "feat: add calc"
printf 'def add(a, b): return a + b\n' > calc.py && git add calc.py && git commit -m "oops fix typo"
printf 'debug\n' > temp.dbg && git add temp.dbg && git commit -m "temp debug file"

GIT_SEQUENCE_EDITOR="sed -i '2s/^pick/fixup/; 3s/^pick/drop/'" git rebase -i main
git log --oneline
ls -la
cd ~ && rm -rf "$WORK_DIR"
```

*(Note: On macOS BSD `sed`, use `sed -i '' '...'` or run `git rebase -i main` interactively in your editor.)*

---

## Solution 06.7

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
cat <<'EOF' > .gitignore
logs/*
!logs/audit.log
EOF

mkdir logs
printf 'a\n' > logs/app.log
printf 'e\n' > logs/error.log
printf 'ok\n' > logs/audit.log

git status -s
git check-ignore -v logs/app.log logs/audit.log || true
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 06.8

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main

for i in $(seq 1 16); do
  if [ "$i" -ge 11 ]; then
    printf 'STATUS=FAIL\n' > status.txt
  else
    printf 'STATUS=PASS\n' > status.txt
  fi
  git add status.txt
  git commit -m "Commit #$i"
done

FIRST=$(git rev-list --max-parents=0 HEAD)
git bisect start HEAD "$FIRST"
git bisect run sh -c 'grep -q "STATUS=PASS" status.txt'
git bisect reset
cd ~ && rm -rf "$WORK_DIR"
```

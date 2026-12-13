[← Exercises](./README.md) | [Module 02](../README.md) | [Answer Key](./answers.md)

# Module 02 — Exercise Solutions

---

## Solution 02.1

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main my-app
cd my-app
git status
cat .git/HEAD
ls -la .git/refs/heads/
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 02.2

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > base.txt
git add base.txt && git commit -m "Base"
printf 'v2\n' > base.txt
git add base.txt
printf 'v3\n' > base.txt
printf 'new\n' > staged_new.txt
git add staged_new.txt
printf 'tmp\n' > notes.tmp
git status -sb
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 02.3

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'print(1)\n' > main.py
git add main.py && git commit -m "Init"
printf 'print(2)\n' > main.py
printf 'todo\n' > scratchpad.txt
git add -n .
git add -u
git status -s
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 02.4

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf '# Demo\n' > README.md
git add README.md && git commit -m "Init README"
printf 'def hi(): return "hi"\n' > feat.py
git add feat.py && git commit -m "Add greeting feature"
printf 'assert True\n' > test_feat.py
git add test_feat.py
git commit --amend --no-edit
git log --oneline
git show --stat HEAD
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 02.5

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'timeout=10\n' > a.txt && git add a.txt && git commit -m "Add a.txt"
printf 'debug=false\n' > b.txt && git add b.txt && git commit -m "Add b.txt"
printf 'timeout=30\n' > a.txt && git add a.txt && git commit -m "Increase timeout"
git log --oneline -- a.txt
git log -S "timeout=30" --oneline
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 02.6

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'Line A\n' > doc.txt && git add doc.txt && git commit -m "Line A"
printf 'Line B\n' > doc.txt && git add doc.txt
printf 'Line C\n' > doc.txt
git diff
git diff --staged
git diff HEAD
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 02.7

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf '{"v": 1}\n' > settings.json && git add settings.json && git commit -m "v1"
printf '{"v": 2}\n' > settings.json && git add settings.json && git commit -m "v2"
git show HEAD~1:settings.json
cat settings.json
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 02.8

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'clean\n' > app.txt && git add app.txt && git commit -m "Clean"
printf 'draft\n' > app.txt && git add app.txt
git restore --staged app.txt
cat app.txt
git restore app.txt
cat app.txt
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 02.9

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf '1\n' > app.txt && git add app.txt && git commit -m "C1"
printf '2\n' > app.txt && git add app.txt && git commit -m "C2"
git reset --soft HEAD~1
git status -s
git commit -m "C2 again"
git reset --mixed HEAD~1
git status -s
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 02.10

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'TOKEN=dummy_local\n' > secrets.local
git add secrets.local && git commit -m "Oops committed local file"
git rm --cached secrets.local
printf 'secrets.local\n' > .gitignore
git add .gitignore
git commit -m "Untrack and ignore secrets.local"
ls -la
git status
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 02.11

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'x = 1\n' > calc.py && git add calc.py && git commit -m "Add calc.py"
mkdir src
git mv calc.py src/calculator.py
git status -s
git commit -m "Move calc.py to src/calculator.py"
git log --oneline -- src/calculator.py
git log --follow --oneline -- src/calculator.py
cd ~ && rm -rf "$WORK_DIR"
```

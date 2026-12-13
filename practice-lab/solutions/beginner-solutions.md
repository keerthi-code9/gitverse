[← Solutions Index](./README.md) | [Beginner Lab](../beginner/README.md)

# Practice Lab — Beginner Solutions

---

## B1 — Initialize a Clean Repository

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main hello-git
cd hello-git
git config --local user.name "Learner"
git config --local user.email "learner@gitverse.local"
git status
```

## B2 — Add Files and Track Selective Changes

```bash
printf 'print("hello")\n' > app.py
printf '# Hello\n' > README.md
printf 'scratch\n' > notes.tmp
git add app.py README.md
git status -s
git commit -m "chore: initial app and README"
git status -s
```

## B3 — Stage Selected Changes Inside One Modified File

```bash
# Edit top and bottom of app.py
cat <<'EOF' > app.py
# Module header
print("hello")

def helper():
    return 42
EOF

# Stage interactively with `git add -p app.py` (answer `s` if needed, `y` on hunk 1, `n` on hunk 2)
git add -p app.py
git status -s
git diff --staged
git diff
```

## B4 — Make Focused Atomic Commits

```bash
git commit -m "docs: add module header"
git add app.py
git commit -m "feat: add helper function"
git log --oneline
```

## B5 — Inspect History with Filters

```bash
git log --oneline --graph --decorate
git log --oneline -- README.md
git log -S "def helper" --oneline
```

## B6 — Compare Changes Across Three Trees

```bash
printf '# Hello v2\n' > README.md
git add README.md
printf '# Hello v3\n' > README.md
git diff
git diff --staged
git diff HEAD
cd ~ && rm -rf "$WORK_DIR"
```

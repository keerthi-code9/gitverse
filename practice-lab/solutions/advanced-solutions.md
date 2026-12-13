[← Solutions Index](./README.md) | [Advanced Lab](../advanced/README.md)

# Practice Lab — Advanced Solutions

---

## A1 — Polish Branch History with Interactive Rebase

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'base\n' > app.py && git add app.py && git commit -m "C1"

git switch -c feat/cleanup
printf 'core=1\n' > core.py && git add core.py && git commit -m "feat: core"
printf 'core=2\n' > core.py && git add core.py && git commit -m "wip typo"
printf 'dbg=1\n' > debug.tmp && git add debug.tmp && git commit -m "add debug file"
printf 'assert True\n' > test_core.py && git add test_core.py && git commit -m "add unit test"

GIT_SEQUENCE_EDITOR="sed -i '2s/^pick/fixup/; 3s/^pick/drop/'" git rebase -i main
git log --oneline
ls -la
cd ~ && rm -rf "$WORK_DIR"
```

## A2 — Backport a Fix with `git cherry-pick -x`

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > app.py && git add app.py && git commit -m "C1"
git branch release/1.0

git switch -c feat/v2
printf 'draft1\n' > d1.txt && git add d1.txt && git commit -m "F1"
printf 'fix=true\n' > fix.txt && git add fix.txt && git commit -m "F2: bug fix"
FIX=$(git rev-parse HEAD)
printf 'draft2\n' > d2.txt && git add d2.txt && git commit -m "F3"

git switch release/1.0
git cherry-pick -x "$FIX"
git show HEAD
cd ~ && rm -rf "$WORK_DIR"
```

## A3 — Recover Dropped Commits via `git reflog`

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf '0\n' > base.txt && git add base.txt && git commit -m "C0"

git switch -c feat/rescue
for i in 1 2 3; do
  printf "$i\n" > "f$i.txt" && git add "f$i.txt" && git commit -m "R$i"
done
git switch main
git branch -D feat/rescue

git reflog -n 6
TIP=$(git reflog -n 5 --grep-reflog="commit: R3" --format="%H" | head -n 1)
git switch -c feat/rescue "$TIP"
git log --oneline
cd ~ && rm -rf "$WORK_DIR"
```

## A4 — Locate a Regression Automatically with `git bisect run`

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
for i in $(seq 1 20); do
  if [ "$i" -ge 14 ]; then printf 'BROKEN\n' > check.txt; else printf 'OK\n' > check.txt; fi
  git add check.txt && git commit -m "Commit #$i"
done

FIRST=$(git rev-list --max-parents=0 HEAD)
git bisect start HEAD "$FIRST"
git bisect run sh -c 'grep -q "^OK$" check.txt'
git bisect reset
cd ~ && rm -rf "$WORK_DIR"
```

## A5 — Undo an Incorrect Shared Change Safely

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main origin.git
git clone origin.git dev1
git -C dev1 config --local user.name "Dev1" && git -C dev1 config --local user.email "d1@local"
printf 'RATE_LIMIT=100\n' > dev1/cfg.py && git -C dev1 add cfg.py && git -C dev1 commit -m "C1: rate limit 100"
printf 'RATE_LIMIT=0\n' > dev1/cfg.py && git -C dev1 add cfg.py && git -C dev1 commit -m "C2: broken limit 0"
printf '# Docs\n' > dev1/README.md && git -C dev1 add README.md && git -C dev1 commit -m "C3: docs"
git -C dev1 push -u origin main

git clone origin.git dev2
git -C dev2 config --local user.name "Dev2" && git -C dev2 config --local user.email "d2@local"

git -C dev1 revert --no-edit HEAD~1
git -C dev1 push origin main
git -C dev2 pull --ff-only
cat "$WORK_DIR/dev2/cfg.py"
cd ~ && rm -rf "$WORK_DIR"
```

## A6 — Manage Annotated Tags and Release Hotfix

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main origin.git
git clone origin.git app && cd app
git config --local user.name "Rel" && git config --local user.email "rel@local"
printf 'v1.0.0\n' > ver.txt && git add ver.txt && git commit -m "feat: v1.0.0"
git tag -a v1.0.0 -m "Release v1.0.0"
printf 'v1.1-dev\n' > feat11.txt && git add feat11.txt && git commit -m "feat: start 1.1"
git push -u origin main
git push origin v1.0.0

git switch -c hotfix/1.0.1 v1.0.0
printf 'v1.0.1\n' > ver.txt && git add ver.txt && git commit -m "fix: urgent 1.0.1 patch"
git tag -a v1.0.1 -m "Hotfix v1.0.1"
HOTFIX=$(git rev-parse HEAD)
git push origin v1.0.1

git switch main
git cherry-pick -x "$HOTFIX"
git push origin main
git ls-remote --tags origin
cd ~ && rm -rf "$WORK_DIR"
```

[← Lab Exercises](./README.md) | [Module 07](../README.md) | [Answer Key](./answers.md)

# Module 07 — Exercise Solutions

---

## Solution 07.1 (Wrong Commit)

```bash
cd "$SANDBOX/repo"
git reset --mixed HEAD~1
rm debug.tmp
printf 'assert True\n' > test_app.py
git add app.py test_app.py
git commit -m "feat(calc): add subtraction and unit test"
git show --stat HEAD
```

---

## Solution 07.2 (Deleted Files)

```bash
cd "$SANDBOX/repo"
git restore app.py
DEL_COMMIT=$(git log -n 1 --format="%H" -- config.json)
git restore --source="${DEL_COMMIT}~1" -- config.json
git commit -m "Restore accidentally deleted config.json"
git status
```

---

## Solution 07.3 (Lost Commit)

```bash
cd "$SANDBOX/repo"
git reflog -n 10
LOST_HASH=$(git reflog -n 5 --grep-reflog="commit: F2" --format="%H" | head -n 1)
git switch -c feat/critical "$LOST_HASH"
cat engine.py
```

---

## Solution 07.4 (Wrong Branch)

```bash
cd "$SANDBOX/repo"
git branch feat/payments
git reset --hard HEAD~2
git switch feat/payments
git log --oneline --graph --all --decorate
```

---

## Solution 07.5 (Merge Conflict)

```bash
cd "$SANDBOX/repo"
git status
git ls-files -u
printf 'MAX_RETRIES = 5\nTIMEOUT = 15\n' > settings.py
git add settings.py
git rm legacy.py
git commit -m "Merge feat/cleanup: combine settings and remove legacy.py"
git status
```

---

## Solution 07.6 (Unwanted Changes)

```bash
cd "$SANDBOX/repo"
git status -s
git restore --staged --worktree app.conf main.py
git clean -nd    # Preview untracked removal first!
git clean -fd
git status
```

---

## Solution 07.7 (Undo Pushed Changes)

```bash
cd "$SANDBOX/dev1"
git log --oneline -4
git revert --no-edit HEAD~1
git push origin main

cd "$SANDBOX/dev2"
git pull --ff-only
cat math.py
```

---

## Solution 07.8 (Exposed Secrets)

1. **Mandatory Step 1:** Immediately revoke and rotate the leaked token in the provider's console.
2. **Step 2:**
```bash
cd "$SANDBOX/app"
git rm --cached .env
printf '.env\n' >> .gitignore
printf 'API_KEY=replace_with_local_key\n' > .env.example
git add .gitignore .env.example
git commit -m "chore: untrack .env and add .gitignore + .env.example"
git check-ignore -v .env
ls -la
```

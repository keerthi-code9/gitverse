[← Undo Pushed Changes](./undo-pushed-changes.md) | [Module 07](./README.md) | [Scripts →](./scripts/README.md)

# Scenario 07 — Accidentally Exposed Secrets

## Critical Security Principle (Read First!)

> **Deleting a file (`git rm`) or even rewriting Git history (`git filter-repo`, BFG, `rebase`) is NEVER sufficient if a secret was pushed to a remote repository!**
>
> Bots, mirrors, forks, CI logs, and GitHub caches can copy a pushed secret within **seconds**. Once a real API key, password, private SSH key, or cloud token is committed and pushed:
> 1. **IMMEDIATELY REVOKE AND ROTATE THE CREDENTIAL** at the provider (GitHub, AWS, OpenAI, Stripe, database, etc.). Treat it as permanently compromised.
> 2. Only *after* rotating the credential should you clean up `.gitignore`, untrack the config file, and optionally purge the blob from repository history.

---

## Scenario Overview

A developer accidentally committed a `.env` file containing a synthetic dummy key (`EXAMPLE_DUMMY_TOKEN_DO_NOT_USE`) and pushed it to a simulated remote `origin.git`.

*(All tokens in GitVerse are purely synthetic placeholders.)*

---

## Initial Repository State

`origin.git` and local clone `app` where commit `C2` added `.env` with `API_KEY=EXAMPLE_DUMMY_TOKEN_DO_NOT_USE`.

## Commands to Reproduce the Problem (Isolated Temp Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main origin.git
git clone origin.git app
cd app
printf '# App\n' > README.md && git add README.md && git commit -m "C1: init"
printf 'API_KEY=EXAMPLE_DUMMY_TOKEN_DO_NOT_USE\n' > .env
git add .env && git commit -m "C2: oops committed .env"
printf 'print("running")\n' > main.py && git add main.py && git commit -m "C3: add main"
git push -u origin main
```

## What You Should Observe

Even if you run `git rm .env` in `C4`, running `git log -p -- .env` still prints `API_KEY=EXAMPLE_DUMMY_TOKEN_DO_NOT_USE` from `C2`!

## Diagnostic Steps

```bash
# Confirm the secret exists in historical commits:
git log --all --full-history --stat -- .env
git grep "EXAMPLE_DUMMY_TOKEN_DO_NOT_USE" $(git rev-list --all)
```

## Recovery Procedure

### Step 1 — Mandatory First Step: Revoke & Rotate!
In real life, go straight to your cloud/API dashboard, **revoke** the leaked key, and **generate a new credential** stored outside Git (`.env` ignored, GitHub Actions Secrets, or a secret manager).

### Step 2 — Prevent Future Exposure (`.gitignore` + `.env.example`)
```bash
git rm --cached .env
printf '.env\n' >> .gitignore
printf 'API_KEY=replace_with_your_local_key\n' > .env.example
git add .gitignore .env.example
git commit -m "chore: untrack .env, add .gitignore and .env.example"
```

### Step 3 — Optional History Purge (for Sensitive Repos After Rotation)
If you must scrub the historical blob from `.git/objects/` and every commit:
- **Recommended official tool:** `git filter-repo --path .env --invert-paths` (install `git-filter-repo`; official replacement for legacy `git filter-branch`).
- Notice that purging history rewrites **every commit hash** from `C2` onward—requiring coordinated force-push (`--force-with-lease`), re-cloning by all teammates, and contacting GitHub Support to clear cached PR views/refs if needed. *(Even then, rotation in Step 1 remains mandatory!)*

### Demonstrating Safe Removal via `git filter-branch` (Only When `git-filter-repo` Isn't Installed, Inside Disposable Sandbox)

> **Warning:** `git filter-repo` is strongly preferred over `git filter-branch` in real projects. Always test history rewrites on a fresh backup/disposable clone.

In our disposable lab, after Step 2, you can verify whether `git filter-repo` is available (`git filter-repo --version`) or simply inspect how `git rm --cached` keeps `.env` locally while removing it from future commits.

## Verification Procedure

```bash
git status
ls -la           # Local .env still exists for local dev!
cat .gitignore
cat .env.example
git check-ignore -v .env
```

**Representative Output:**

```text
On branch main
nothing to commit, working tree clean
.env
.env.example
.gitignore:1:.env	.env
```

Clean up afterward: `cd ~ && rm -rf "$WORK_DIR"`.

## Why This Solution Works

1. **Rotation neutralizes the leaked key** immediately—even against forks, bots, and caches you cannot delete.
2. **`git rm --cached .env` + `.gitignore`** keeps your local `.env` working on your laptop while ensuring Git never stages `.env` again.
3. **`.env.example`** documents required environment variables for teammates without real secrets.

## Prevention Checklist

- Add `.env`, `*.pem`, `*.key`, and secret patterns to `.gitignore` **on commit #1**.
- Enable **GitHub Secret Scanning** and **Push Protection** on repositories (blocks pushes containing recognized token formats automatically!).
- Run `git diff --staged` before every `git commit`.

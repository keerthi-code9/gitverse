[← Project 02](../02-team-collaboration/README.md) | [Module 08](../README.md) | [Next: Project 04 →](../04-release-management/README.md)

# Project 03 — Open-Source Simulation

## Objectives

Simulate contributing to an unfamiliar public open-source project (`awesome-validator`) from initial discovery through review feedback and upstream acceptance:
- Inspect `README.md`, `CONTRIBUTING.md`, and simulated open issues before writing code.
- Fork the upstream repository and configure `origin` (fork) + `upstream` (canonical project).
- Sync `main`, create a scoped issue branch, implement a fix + test, and push to `origin`.
- Respond to maintainer code review feedback by pushing a follow-up commit to the **same** PR branch.
- Sync post-merge and delete temporary branches cleanly.

---

## Prerequisites

- [Module 04 — Forks and Clones](../../04-github-and-remote-repositories/forks-and-clones.md)
- [Module 05 — Contributing to Open Source](../../05-collaboration-and-open-source/contributing-to-open-source.md)

---

## Implementation Steps (Isolated Sandbox)

### Step 1 — Create Simulated Unfamiliar Public Project (`upstream.git`)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main upstream.git
git clone upstream.git maintainer
git -C maintainer config --local user.name "OSS Maintainer"
git -C maintainer config --local user.email "maintainer@oss.local"

cat <<'EOF' > maintainer/README.md
# awesome-validator
Email validator library.
EOF

cat <<'EOF' > maintainer/CONTRIBUTING.md
# Contributing
1. Branch off main (`fix/<issue>-<desc>`).
2. Add a unit test for bug fixes.
3. Use Conventional Commits (`fix:`, `docs:`, `feat:`).
EOF

cat <<'EOF' > maintainer/validator.py
def is_valid_email(s: str) -> bool:
    return "@" in s
EOF

cat <<'EOF' > maintainer/ISSUE_42.txt
Issue #42 [good first issue]: is_valid_email("") or "@test" returns True incorrectly when domain lacks a dot.
EOF

git -C maintainer add .
git -C maintainer commit -m "chore: initial awesome-validator repo"
git -C maintainer push -u origin main
```

### Step 2 — Fork Upstream, Clone Locally, and Add `upstream` Remote

```bash
# Fork on GitHub (simulated bare fork)
git clone --bare upstream.git contributor-fork.git

# Clone your fork locally + add upstream
git clone contributor-fork.git my-contrib
cd my-contrib
git config --local user.name "OSS Contributor"
git config --local user.email "contrib@example.org"
git remote add upstream "$WORK_DIR/upstream.git"
git remote -v
```

### Step 3 — Read Guidelines, Sync `main`, and Branch for Issue `#42`

```bash
cat CONTRIBUTING.md
cat ISSUE_42.txt

git fetch upstream
git switch main
git merge --ff-only upstream/main
git switch -c fix/42-require-domain-dot
```

### Step 4 — Implement Fix + Unit Test and Push PR Branch to `origin`

```bash
cat <<'EOF' > validator.py
def is_valid_email(s: str) -> bool:
    if "@" not in s:
        return False
    local, domain = s.split("@", 1)
    return bool(local) and "." in domain
EOF

cat <<'EOF' > test_validator.py
from validator import is_valid_email
assert is_valid_email("ada@example.com") is True
assert is_valid_email("@example.com") is False
assert is_valid_email("ada@localhost") is False
print("Validator tests passed!")
EOF

python test_validator.py || python3 test_validator.py
git add validator.py test_validator.py
git commit -m "fix(email): require non-empty local part and domain dot

Fixes #42"
git push -u origin fix/42-require-domain-dot
```

### Step 5 — Respond to Maintainer Review Feedback

Maintainer reviews the PR and asks: *"Please also reject addresses with spaces like `'a b@example.com'` and add a test case!"*
Push a follow-up commit to the **same** PR branch:

```bash
cat <<'EOF' > validator.py
def is_valid_email(s: str) -> bool:
    if "@" not in s or " " in s:
        return False
    local, domain = s.split("@", 1)
    return bool(local) and "." in domain
EOF

cat <<'EOF' >> test_validator.py
assert is_valid_email("a b@example.com") is False
EOF

python test_validator.py || python3 test_validator.py
git add validator.py test_validator.py
git commit -m "test(email): reject whitespace per review feedback"
git push
```

### Step 6 — Maintainer Merges PR & Contributor Syncs Fork

```bash
git -C "$WORK_DIR/maintainer" fetch "$WORK_DIR/contributor-fork.git" fix/42-require-domain-dot
git -C "$WORK_DIR/maintainer" merge --no-ff FETCH_HEAD -m "Merge PR #43: fix email validation (#42)"
git -C "$WORK_DIR/maintainer" push origin main

# Contributor syncs local main + fork main and cleans up branch
git fetch upstream
git switch main
git merge --ff-only upstream/main
git push origin main
git branch -d fix/42-require-domain-dot
git push origin --delete fix/42-require-domain-dot
```

---

## Expected Final Result

- `git log --oneline --graph` in `my-contrib` matches `upstream.git` cleanly.
- `validator.py` and `test_validator.py` pass all assertions.
- `fix/42-require-domain-dot` is deleted from both local and `origin`.

Cleanup:

```bash
cd ~ && rm -rf "$WORK_DIR"
```

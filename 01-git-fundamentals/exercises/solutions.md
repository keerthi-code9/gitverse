[← Exercises](./README.md) | [Module 01](../README.md) | [Answer Key](./answers.md)

# Module 01 — Exercise Solutions

---

## Solution 01.1

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'Same content\n' > a.txt
printf 'Same content\n' > b.txt
git add a.txt b.txt
git commit -m "Add two identical files"
git cat-file -p HEAD^{tree}
git cat-file -p HEAD
cd ~ && rm -rf "$WORK_DIR"
```

Both `a.txt` and `b.txt` reference the **exact same** blob hash in the tree object because blobs store pure byte content, deduplicated automatically.

---

## Solution 01.2

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main work-repo
git init --bare -b main server-repo.git
ls -la work-repo/.git
ls -la server-repo.git
git -C server-repo.git status || true
cd ~ && rm -rf "$WORK_DIR"
```

`git status` inside `server-repo.git` exits with `fatal: this operation must be run in a work tree`.

---

## Solution 01.3

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'one\n' > tracked.txt
printf 'clean\n' > clean.txt
git add tracked.txt clean.txt
git commit -m "Initial commit"

printf 'two\n' > tracked.txt
printf 'staged\n' > new_staged.txt
git add new_staged.txt
printf 'untracked\n' > untracked.txt

git status -s
cd ~ && rm -rf "$WORK_DIR"
```

`git status -s` shows:
- `A  new_staged.txt` (added to index)
- ` M tracked.txt` (modified in working tree, unstaged)
- `?? untracked.txt` (untracked)
- `clean.txt` is omitted because it is unmodified.

---

## Solution 01.4

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf '# Demo\n' > README.md
git add README.md
git commit -m "Initial commit"

printf 'staged text\n' > stage_me.txt
printf 'local draft\n' > keep_local.txt
git add stage_me.txt
git ls-files --stage
BLOB_HASH=$(git ls-files --stage stage_me.txt | awk '{print $2}')
git cat-file -p "$BLOB_HASH"
cd ~ && rm -rf "$WORK_DIR"
```

`git cat-file -p` prints `staged text`, proving the blob was written to `.git/objects/` during `git add`.

---

## Solution 01.5

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
ls -la .git/refs/heads/

printf '1\n' > first.txt
git add first.txt
git commit -m "First commit"
cat .git/HEAD
C1=$(cat .git/refs/heads/main)
echo "Commit 1: $C1"

printf '2\n' > second.txt
git add second.txt
git commit -m "Second commit"
cat .git/HEAD
C2=$(cat .git/refs/heads/main)
echo "Commit 2: $C2"
git cat-file -p HEAD

cd ~ && rm -rf "$WORK_DIR"
```

Notice `.git/HEAD` remains `ref: refs/heads/main`, while `.git/refs/heads/main` advances from `$C1` to `$C2`, and `git cat-file -p HEAD` lists `parent $C1`.

---

## Solution 01.6

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf '{"port": 3000}\n' > config.json
printf '# Notes\n' > notes.md
git add config.json notes.md
git commit -m "Initial setup"

printf '{"port": 8080}\n' > config.json
printf 'Meeting at 3pm\n' >> notes.md
git status -s
git diff

git add config.json
git commit -m "Update server port to 8080"

git status -s
git add notes.md
git commit -m "Add team meeting reminder"

git status
git log --oneline
cd ~ && rm -rf "$WORK_DIR"
```

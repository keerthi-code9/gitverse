[← git commit](./git-commit.md) | [Module 02](./README.md) | [Next: git diff →](./git-diff.md)

# `git log`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Inspect repository commit history using `git log` and compact formats (`--oneline`, `--graph`, `--decorate`).
- Filter commits by count (`-n`), author, date, message (`--grep`), file path, or code content (`-S`).
- Understand why `git log` walks backward through parent pointers from `HEAD` (or a specified branch).

---

## B. Prerequisites

- [git commit](./git-commit.md)

---

## C. Conceptual Explanation

`git log` lets you read the recorded history of your repository. Whether you are onboarding to an unfamiliar codebase, tracking down when a feature was added, or checking which commits sit on a branch before merging, `git log` is your primary investigative lens.

Because plain `git log` prints multi-line headers for every commit, developers regularly combine flags like `--oneline --graph --all --decorate` to see a crisp visual map of branches and commits.

---

## D. Internal Working

`git log` starts at the commit referenced by `HEAD` (unless you pass another branch, tag, or `--all`), reads that commit object from `.git/objects/`, prints its metadata, follows its `parent` pointer(s) backward through the DAG, and repeats until reaching the root commit (or a `-n` limit).

Notice that commits unreachable from any branch or tag (such as amended or reset commits) do **not** appear in `git log`—to find those locally, Git provides [`git reflog`](../06-advanced-git/git-reflog.md).

---

## E. Visual Explanation

```mermaid
flowchart RL
    C3["C3 (HEAD -> main)"] -->|"parent"| C2["C2"]
    C2 -->|"parent"| C1["C1 (root)"]
```

`git log` walks right-to-left (newest commit first, following parent links backward to root).

---

## F. Command Demonstrations

### Syntax

```bash
git log [<options>] [<revision-range>] [-- <path>...]
```

- `--oneline`: Condenses each commit to short hash + subject line.
- `--graph`: Draws ASCII branch/merge lines alongside commits.
- `--all`: Shows commits reachable from all branches and tags, not only `HEAD`.
- `-n <count>` (e.g., `-5`): Limits output to the most recent `<count>` commits.
- `-p`: Includes the line-by-line diff patch for each commit.
- `--stat`: Summarizes modified files and insertion/deletion counts per commit.
- `--grep="<text>"`: Filters commits whose message matches `<text>`.
- `-S "<string>"`: Pickaxe search—finds commits that added or removed occurrences of `<string>` in file contents!

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > app.py && git add app.py && git commit -m "Initialize app"
printf 'v2\n' > app.py && git add app.py && git commit -m "Add helper function"
printf 'docs\n' > README.md && git add README.md && git commit -m "Add README"

git log --oneline --graph --decorate
git log -n 2 --stat
git log -- app.py
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
* 8c2e1a4 (HEAD -> main) Add README
* 4f7b9d2 Add helper function
* 1a3d5e0 Initialize app
```

Notice `git log -- app.py` filters history to show only the 2 commits that modified `app.py`, skipping `Add README`.

### What Changed

Read-only inspection; nothing changed in the repository.

### Related Commands

- `git show <hash>`: Displays one commit's metadata and full patch.
- `git shortlog -sn`: Summarizes commit counts per author.

### Common Mistakes

- **Expecting `git log` to show commits on *other* branches:** Plain `git log` only walks from `HEAD`. Pass `--all` (e.g., `git log --oneline --graph --all`) to view all branches.
- **Ambiguity between branch names and filenames:** Always put `--` before file paths (`git log -- main.py`) if a filename might match a branch name.

---

## G. Practical Exercise

Complete **Exercise 02.5: Search History by Path and Content** in [Module 02 Exercises](./exercises/README.md#exercise-025-search-history-by-path-and-content).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| Terminal shows `:` at bottom and won't accept new commands | Output is inside pager (`less`) | Press `Space`/`j`/`k` to scroll, `q` to quit |
| `fatal: your current branch 'main' does not have any commits yet` | Repo initialized, zero commits made | Create an initial commit first |

---

## I. Knowledge Check

Verify your answers in [Module 02 Answer Key](./exercises/answers.md#git-log).

1. **Conceptual:** Why does plain `git log` omit commits on a separate branch `feature/ui` while you are checked out on `main`?
2. **Multiple Choice:** Which flag combination gives a compact one-line-per-commit graph across **all** branches?
   - A) `git log --compact --tree`
   - B) `git log --oneline --graph --all`
   - C) `git status --log`
   - D) `git log --bare`
3. **Practical Task:** Use `git log -S "<term>" --oneline` in a disposable repo to locate the exact commit that introduced a specific line of text.

---

## References

- [Git Documentation — `git-log`](https://git-scm.com/docs/git-log)

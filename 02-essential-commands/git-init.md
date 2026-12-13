[Module 02](./README.md) | [Next: git status →](./git-status.md)

# `git init`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Create a new Git repository in an existing or brand-new directory.
- Explicitly set the initial branch name (`-b main`) rather than relying on legacy defaults.
- Explain what `git init` creates—and what it does *not* create until the first commit.

---

## B. Prerequisites

- [Module 01 — Repositories](../01-git-fundamentals/02-repositories.md)

---

## C. Conceptual Explanation

`git init` transforms an ordinary folder into a Git repository (or creates a new folder and initializes it). You use it whenever starting a new local project from scratch before connecting to GitHub. *(If a repository already exists on GitHub, you typically use [`git clone`](../04-github-and-remote-repositories/git-clone.md) instead.)*

---

## D. Internal Working

Running `git init -b main`:

1. Creates `.git/` at the target root (`.git/objects/`, `.git/refs/heads/`, `.git/refs/tags/`, `.git/hooks/`, `.git/info/`, `.git/config`, `.git/HEAD`).
2. Writes `ref: refs/heads/main` into `.git/HEAD`.
3. Leaves `.git/refs/heads/main` absent until you make your first commit (this initial state is called an **unborn branch**).
4. Leaves existing project files in the directory untouched and **untracked**.

---

## E. Visual Explanation

```mermaid
flowchart LR
    DIR["Plain Folder (my-app/)"] -->|"git init -b main"| REPO["Git Repository (my-app/ + .git/)"]
    REPO --> HEAD[".git/HEAD -> ref: refs/heads/main"]
    REPO --> OBJ[".git/objects/ (empty object store)"]
    REPO --> CFG[".git/config (local settings)"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git init [-b <initial-branch>] [--bare] [--object-format=sha1|sha256] [<directory>]
```

- `-b <initial-branch>`: Sets the initial branch name (recommended: `main`).
- `<directory>`: Optional path; if omitted, initializes the current working directory.
- `--bare`: Creates a bare repository without a working tree (for servers/remotes).
- `--object-format=sha256`: Uses SHA-256 object hashes instead of SHA-1.

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main my-new-project
cd my-new-project
git status
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
Initialized empty Git repository in /tmp/tmp.A1b2C3/my-new-project/.git/
On branch main

No commits yet

nothing to commit (create/copy files and use "git add" to track them)
```

### What Changed

A `my-new-project/.git/` directory was created; no commits exist yet.

### Related Commands

- `git clone`: Clones an existing remote repository instead of creating an empty one.

### Common Mistakes

- **Running `git init` inside `~` (Home) or `Desktop`:** Tracks your entire personal folder! Always `cd` into a dedicated project folder first (or pass `<directory>` to `git init`).

---

## G. Practical Exercise

Complete **Exercise 02.1: Initialize and Inspect a New Repository** in [Module 02 Exercises](./exercises/README.md#exercise-021-initialize-and-inspect-a-new-repository).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| Initial branch named `master` instead of `main` | Older Git default and `init.defaultBranch` unset | Run `git branch -M main` (before or after first commit) and set `git config --global init.defaultBranch main` |
| Accidentally ran `git init` in Home directory | Forgot to `cd` into project folder | Verify with `pwd` and `ls -la`, then remove only the unwanted `~/.git` folder after confirming no project history lives there |

---

## I. Knowledge Check

Verify your answers in [Module 02 Answer Key](./exercises/answers.md#git-init).

1. **Conceptual:** Why does `.git/refs/heads/main` not exist right after running `git init -b main`?
2. **Multiple Choice:** Which flag explicitly names the initial branch `main` regardless of global config?
   - A) `git init --branch=main` / `-b main`
   - B) `git init --name main`
   - C) `git init --head main`
   - D) `git init --origin main`
3. **Practical Task:** Initialize a disposable repo in a subfolder named `sandbox-app` with branch `main` and check `git status`.

---

## References

- [Git Documentation — `git-init`](https://git-scm.com/docs/git-init)

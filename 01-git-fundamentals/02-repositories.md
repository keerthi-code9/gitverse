[← 01 — How Git Works](./01-how-git-works.md) | [Module 01](./README.md) | [Next: 03 — Working Directory →](./03-working-directory.md)

# 02 — Repositories

## A. Learning Objectives

After completing this lesson, you will be able to:

- Define what makes a normal folder a Git **repository**.
- Explain the purpose of every major file and directory inside `.git/`.
- Distinguish between a **standard (working) repository** and a **bare repository**.
- Initialize a repository with an explicit branch name (`main`) and optionally SHA-256 object format.

---

## B. Prerequisites

- [01 — How Git Works](./01-how-git-works.md)

---

## C. Conceptual Explanation

### What Is a Repository?

A **Git repository** is a project directory whose history, configuration, and snapshots are managed by Git inside a hidden `.git/` folder at the repository root.

Without `.git/`, a folder is just ordinary files on your disk. With `.git/`, that folder becomes a full distributed version-control database capable of storing every past version, branch, tag, and remote configuration.

### Standard vs. Bare Repositories

- **Standard (non-bare) repository:** Has both a **Working Directory** (the project files you edit) and the `.git/` database inside it. This is what you use every day on your computer.
- **Bare repository (`git init --bare`):** Contains **only** the Git database contents (no working tree of checked-out source files). Servers like GitHub store repositories in bare form because no human sits on the GitHub server editing files in a working tree—they only push and fetch objects.

---

## D. Internal Working

### Anatomy of the `.git/` Directory

When you run `git init`, Git creates the `.git/` directory containing these core entries:

| Path inside `.git/` | Role |
| :--- | :--- |
| `HEAD` | A small text file pointing to the currently active branch (e.g., `ref: refs/heads/main`) or a raw commit hash (detached `HEAD`) |
| `config` | Repository-local configuration (`--local`), including remotes and object format |
| `objects/` | Content-addressable database storing compressed blobs, trees, commits, and tag objects (plus `pack/` packfiles) |
| `refs/` | Branch pointers (`refs/heads/`), tag pointers (`refs/tags/`), and remote-tracking branch pointers (`refs/remotes/`) |
| `index` | Binary staging area file created once you stage files (`git add`), recording what goes into the next commit |
| `logs/` | Reflog history tracking where `HEAD` and branch refs have moved locally |
| `hooks/` | Optional client-side or server-side automation scripts (e.g., `pre-commit.sample`) |
| `info/exclude` | Local-only ignore patterns that are not committed to `.gitignore` |

---

## E. Visual Explanation

### Standard Repository vs. Bare Repository Layout

```mermaid
flowchart TB
    subgraph Std["Standard Repository (Developer Laptop)"]
        R1["my-project/ (Working Tree)"]
        R1 --> F1["README.md, src/"]
        R1 --> G1[".git/ (Database)"]
        G1 --> H1["HEAD, index, config, objects/, refs/"]
    end

    subgraph Bare["Bare Repository (Server / Shared Remote)"]
        R2["my-project.git/ (No Working Tree)"]
        R2 --> H2["HEAD, config, objects/, refs/"]
    end
```

---

## F. Command Demonstrations

### Syntax

```bash
git init [-b <branch-name>] [--object-format=sha1|sha256] [<directory>]
git init --bare [<directory>.git]
```

- `-b main`: Names the initial branch `main` regardless of system defaults.
- `--object-format=sha256`: Optional flag to use SHA-256 hashes instead of SHA-1.
- `--bare`: Creates a bare repository with no working directory (useful on servers or local team simulations).

### Reproducible Example (Disposable Directory)

In Bash:

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main demo-repo
ls -la demo-repo/.git
cat demo-repo/.git/HEAD
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
Initialized empty Git repository in /tmp/tmp.Xy90Za/demo-repo/.git/
HEAD
config
description
hooks
info
objects
refs
ref: refs/heads/main
```

### What Changed

Git created `demo-repo/` and initialized `demo-repo/.git/` with `HEAD` pointing to `refs/heads/main` (note: `refs/heads/main` does not exist as a file yet until the very first commit!).

### Related Commands

- `git clone <url>`: Creates a repository populated from an existing remote repository.
- `git rev-parse --show-toplevel`: Prints the root directory of the current repository.

### Common Mistakes

- **Running `git init` inside an existing Git repository (nested repos):** Creates a second `.git/` inside a subfolder, causing confusing tracking behavior. Always check `git status` first to ensure you are not already inside a repo.
- **Deleting `.git/` accidentally:** Deleting `.git/` removes the entire local commit history and branches—leaving only the current working files!

---

## G. Practical Exercise

Complete **Exercise 01.2: Explore `.git/` and Compare Standard vs. Bare Repos** in the [Module 01 Exercises](./exercises/README.md#exercise-012-explore-git-and-compare-standard-vs-bare-repos).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `Reinitialized existing Git repository` | `git init` was run inside a folder that already had `.git/` | Usually harmless, or check `git rev-parse --show-toplevel` to verify you are in the intended folder |
| `fatal: this operation must be run in a work tree` | Ran working-tree commands like `git status` inside a `--bare` repo | Only run bare/plumbing/remote commands inside a bare repo, or clone it into a standard working repo |

---

## I. Knowledge Check

Verify your answers in the [Module 01 Answer Key](./exercises/answers.md#lesson-02--repositories).

1. **Conceptual:** Why does a remote server like GitHub store repositories in **bare** format instead of a standard working directory?
2. **Multiple Choice:** Which file inside `.git/` tells Git which branch is currently checked out?
   - A) `.git/index`
   - B) `.git/HEAD`
   - C) `.git/objects`
   - D) `.git/description`
3. **Multiple Choice:** What happens to your commit history if you delete the `.git/` directory inside a project (assuming you haven't pushed anywhere)?
   - A) Nothing, Git keeps a secret copy in `~/.gitconfig`
   - B) Your current working files remain, but all local commits, branches, and tags are permanently lost
   - C) Only staged files are deleted
   - D) Git automatically re-downloads the history
4. **Practical Task:** Create a disposable repository, inspect `.git/HEAD`, and verify its contents before cleaning up.

---

## References

- [Git Documentation — `git-init`](https://git-scm.com/docs/git-init)
- [Pro Git Book — Chapter 10.1: Git Internals - Plumbing and Porcelain](https://git-scm.com/book/en/v2/Git-Internals-Plumbing-and-Porcelain)

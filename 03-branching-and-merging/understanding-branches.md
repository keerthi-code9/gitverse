[Module 03](./README.md) | [Next: Creating Branches →](./creating-branches.md)

# Understanding Branches

## A. Learning Objectives

After completing this lesson, you will be able to:

- Define a Git branch accurately as a **movable pointer to a commit**.
- Explain why creating a branch in Git is nearly instantaneous and takes ~41 bytes on disk.
- Trace how `HEAD` tracks *which* branch is active as multiple branches diverge in the DAG.

---

## B. Prerequisites

- [Module 01 — Commits](../01-git-fundamentals/05-commits.md)

---

## C. Conceptual Explanation

### What Is a Branch?

In everyday software development, you rarely want half-finished experiments or multi-day features breaking the stable `main` codebase while teammates are working or production deployments are running.

A **branch** lets you create an isolated line of development starting from a known commit. You can commit work freely on `feature/login` while `main` stays clean and deployable—or while a teammate fixes an urgent bug on `hotfix/crash`.

### Why Git Branches Are Cheap

Older version control systems (like Subversion) created branches by copying the entire directory tree on the server. In Git, a branch does **not** copy your files—it is literally just a **sticky note (pointer)** pointing to a specific commit in the DAG. Because commits already point backward to their ancestors, pointing to commit `C4` automatically defines the entire history leading up to `C4`.

---

## D. Internal Working

Inside `.git/refs/heads/`, every local branch is a tiny plain-text file containing a 40-character SHA-1 (or 64-character SHA-256) commit hash followed by a newline:

- `.git/refs/heads/main` → `a1b2c3d4...`
- `.git/refs/heads/feature-auth` → `e5f6a7b8...`

*(Note: After running `git gc` or `git pack-refs`, inactive refs may be packed into `.git/packed-refs` for efficiency, but conceptually they work identically.)*

Meanwhile, `.git/HEAD` holds a symbolic reference telling Git which branch you currently have checked out:

```text
ref: refs/heads/feature-auth
```

When you run `git commit` while on `feature-auth`, Git writes the new commit with `parent = e5f6a7b8...` and updates **only** `.git/refs/heads/feature-auth` to the new hash—leaving `main` untouched!

---

## E. Visual Explanation

### Branch Creation and Divergence in the DAG

```mermaid
flowchart RL
    C2["C2"] -->|"parent"| C1["C1"]
    C3["C3 (on main)"] -->|"parent"| C2
    C4["C4 (on feature-auth)"] -->|"parent"| C2
    MAIN["main"] --> C3
    FEAT["feature-auth"] --> C4
    HEAD["HEAD"] --> FEAT
```

Both `main` and `feature-auth` share the common history `C1 ← C2`, then diverge cleanly at `C2`. `HEAD` points to `feature-auth`.

---

## F. Command Demonstrations

### Syntax

```bash
git branch                 # List local branches (* marks current)
git branch -v              # Show tip commit hash and subject per branch
git log --oneline --graph --all --decorate
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > app.py && git add app.py && git commit -m "C1: initial"
cat .git/refs/heads/main
git branch feature-auth
cat .git/refs/heads/feature-auth
cat .git/HEAD
git branch -v
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
7c1b2d3... (commit hash of C1)
7c1b2d3... (identical commit hash!)
ref: refs/heads/main
  feature-auth 7c1b2d3 C1: initial
* main         7c1b2d3 C1: initial
```

### What Changed

Creating `feature-auth` wrote a 41-byte file `.git/refs/heads/feature-auth` pointing to the same commit as `main`. `HEAD` stayed on `main` because `git branch <name>` creates a branch without switching to it.

### Related Commands

- `git switch -c <name>`: Creates and immediately switches to the new branch.

### Common Mistakes

- **Assuming `git branch <name>` switches to the new branch:** It only creates the pointer; you stay on your current branch until you run `git switch <name>`.

---

## G. Practical Exercise

Complete **Exercise 03.1: Inspect Branch Pointer Files Inside `.git/refs/heads/`** in [Module 03 Exercises](./exercises/README.md#exercise-031-inspect-branch-pointer-files-inside-gitrefsheads).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| Committed on `main` right after running `git branch feat` | Forgot to switch to `feat` after creating it | Move the pointer safely (see [Module 07 — Wrong Branch](../07-disaster-recovery-lab/wrong-branch.md)) |
| `.git/refs/heads/` doesn't show a file for a brand-new `git init` repo | Unborn branch has no commits yet | Make the first commit |

---

## I. Knowledge Check

Verify your answers in [Module 03 Answer Key](./exercises/answers.md#understanding-branches).

1. **Conceptual:** Why can Git create a branch in milliseconds even in a repository with 100,000 files?
2. **Multiple Choice:** What is actually stored inside `.git/refs/heads/feature-x`?
   - A) A full copy of every file on `feature-x`
   - B) The commit hash at the tip of `feature-x`
   - C) A diff patch from `main`
   - D) A list of GitHub users allowed to push
3. **Practical Task:** Create a branch in a disposable repo and verify that its file in `.git/refs/heads/` holds the exact same hash as `git rev-parse <branch>`.

---

## References

- [Pro Git Book — Chapter 3.1: Git Branching - Branches in a Nutshell](https://git-scm.com/book/en/v2/Git-Branching-Branches-in-a-Nutshell)
- [Git Documentation — `git-branch`](https://git-scm.com/docs/git-branch)

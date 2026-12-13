[← SSH Authentication](./ssh-authentication.md) | [Module 04](./README.md) | [Next: Module 05 →](../05-collaboration-and-open-source/README.md)

# Forks and Clones

## A. Learning Objectives

After completing this lesson, you will be able to:

- Clearly contrast **`git clone`** vs. a **GitHub Fork**.
- Configure the two-remote **`origin`** (your fork) + **`upstream`** (original repository) pattern.
- Keep your fork synchronized with upstream changes without polluting `main`.

---

## B. Prerequisites

- [git clone](./git-clone.md)
- [git remote](./git-remote.md)
- [git fetch](./git-fetch.md)

---

## C. Conceptual Explanation

### `git clone` vs. GitHub Fork

Beginners often confuse **forking** and **cloning**. They happen in different places and serve different purposes:

| Aspect | **Fork** | **Clone** (`git clone`) |
| :--- | :--- | :--- |
| **Where does it happen?** | **On GitHub's servers** (between two GitHub accounts) | **From GitHub to your local computer** |
| **Part of Git itself?** | No—platform feature on GitHub/GitLab/Codeberg | Yes—core Git command |
| **Permissions** | You own the fork and have full push access to it | Cloning someone else's repo directly gives read-only access unless you are a collaborator |
| **Use case** | Contributing to an open-source project you don't own | Working on a repository locally on your machine |

In open-source contributions, you do **both**:
1. **Fork** `org/project` → `you/project` on GitHub.
2. **Clone** `you/project` (`origin`) onto your laptop.
3. **Add** `org/project` as `upstream` so you can fetch maintainers' updates.

---

## D. Internal Working

A GitHub fork creates a server-side copy of the repository linked to the parent repo in GitHub's database (which enables cross-repository Pull Requests). Locally, Git has no special "fork" object—it simply stores **two remotes** in `.git/config`:
- `[remote "origin"]` → your fork
- `[remote "upstream"]` → the original project

By keeping your local `main` cleanly tracking `upstream/main` (via fast-forward merges) and doing all new work on feature branches pushed to `origin`, your fork never diverges awkwardly from the parent project!

---

## E. Visual Explanation

### Fork and Pull Request Workflow

```mermaid
flowchart LR
    UP["Upstream Repo (org/project)"] -->|"1. Fork on GitHub"| FORK["Your Fork (you/project)"]
    FORK -->|"2. git clone (sets origin)"| LOC["Local Machine (Working Repo)"]
    UP -.->|"3. git remote add upstream + fetch"| LOC
    LOC -->|"4. git push origin feat/fix"| FORK
    FORK -->|"5. Open Pull Request"| UP
```

---

## F. Command Demonstrations

### Syntax

```bash
git clone <your-fork-url>
git remote add upstream <original-repo-url>
git fetch upstream
git switch main
git merge --ff-only upstream/main
git push origin main
```

### Reproducible Example (Disposable Two-Remote Simulation)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"

# 1. Create simulated Upstream repo with initial commit
git init --bare -b main upstream.git
git clone upstream.git maintainer
cd maintainer
printf 'v1\n' > README.md && git add README.md && git commit -m "Upstream C1"
git push -u origin main

# 2. Simulate Forking upstream.git -> your-fork.git
cd "$WORK_DIR"
git clone --bare upstream.git your-fork.git

# 3. Contributor clones their fork (origin) and registers upstream
git clone your-fork.git contributor
cd contributor
git remote add upstream "$WORK_DIR/upstream.git"
git remote -v

# 4. Maintainer pushes a new commit C2 to upstream
cd "$WORK_DIR/maintainer"
printf 'v2\n' >> README.md && git add README.md && git commit -m "Upstream C2"
git push origin main

# 5. Contributor syncs local main with upstream/main and pushes to origin
cd "$WORK_DIR/contributor"
git fetch upstream
git switch main
git merge --ff-only upstream/main
git push origin main
git log --oneline -2

cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
origin	/tmp/tmp.A1b2C3/your-fork.git (fetch)
origin	/tmp/tmp.A1b2C3/your-fork.git (push)
upstream	/tmp/tmp.A1b2C3/upstream.git (fetch)
upstream	/tmp/tmp.A1b2C3/upstream.git (push)
Updating 1a2b3c4..8d9e0f1
Fast-forward
8d9e0f1 (HEAD -> main, upstream/main, origin/main) Upstream C2
1a2b3c4 Upstream C1
```

### What Changed

The contributor's local repo and fork (`your-fork.git`) smoothly fast-forwarded to include `Upstream C2` without creating any merge noise.

### Common Mistakes

- **Committing directly onto `main` in your fork:** When `upstream/main` moves forward, your `main` diverges and creates messy merge commits in future PRs. Always create a dedicated branch (`git switch -c fix/typo`) for every PR!

---

## G. Practical Exercise

Complete **Exercise 04.8: Full Fork + `upstream` Sync Simulation** in [Module 04 Exercises](./exercises/README.md#exercise-048-full-fork--upstream-sync-simulation).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `Permission to org/project.git denied` when pushing | Cloned original repo directly instead of your fork | Fork on GitHub, then update `origin`: `git remote set-url origin <fork-url>` and add `<original-url>` as `upstream` |
| `fatal: Not possible to fast-forward` when syncing `main` with `upstream/main` | Accidentally committed directly onto fork's `main` | Move your accidental commits onto a new branch, reset `main` to `upstream/main` |

---

## I. Knowledge Check

Verify your answers in [Module 04 Answer Key](./exercises/answers.md#forks-and-clones).

1. **Conceptual:** Explain why open-source contributors fork on GitHub *and* clone locally, rather than only cloning the upstream repository.
2. **Multiple Choice:** In the standard two-remote open-source setup, what do `origin` and `upstream` point to?
   - A) `origin` = original project, `upstream` = your fork
   - B) `origin` = your fork, `upstream` = original project
   - C) Both point to your local `.git/` directory
   - D) `upstream` is only used for SSH keys
3. **Practical Task:** Simulate `upstream.git`, `fork.git`, and a local clone, then sync an upstream commit through to `origin`.

---

## References

- [GitHub Docs — Fork a repository](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/fork-a-repo)
- [Git Documentation — `git-remote`](https://git-scm.com/docs/git-remote)

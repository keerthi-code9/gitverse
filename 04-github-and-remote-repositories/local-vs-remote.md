[Module 04](./README.md) | [Next: git clone →](./git-clone.md)

# Local vs. Remote Repositories

## A. Learning Objectives

After completing this lesson, you will be able to:

- Distinguish your **local repository**, a **remote repository** (e.g., on GitHub), and **remote-tracking branches** (`origin/main`).
- Explain why `origin/main` is a *read-only local bookmark* reflecting the last time your Git synced with the server.
- Trace how local commits and remote commits move independently until you run `push` or `fetch`.

---

## B. Prerequisites

- [Module 03 — Understanding Branches](../03-branching-and-merging/understanding-branches.md)

---

## C. Conceptual Explanation

Beginners often assume `origin/main` asks GitHub over the internet every time you run `git status` or `git branch -a`. It does not!

Instead, Git maintains three distinct categories of pointers on your computer:
1. **Your local branch** (`main` → `.git/refs/heads/main`): Moves when **you** commit, merge, or reset locally.
2. **Remote-tracking branch** (`origin/main` → `.git/refs/remotes/origin/main`): A local, cached bookmark storing **where `main` was on `origin` the last time your machine communicated with `origin`**. You cannot check out `origin/main` to commit directly onto it.
3. **Actual remote branch** (`main` on GitHub's server): Moves when **you or a teammate** push to GitHub.

Because `origin/main` is cached locally, `git status` might say `"Your branch is up to date with 'origin/main'"` even if a teammate pushed five new commits to GitHub 10 minutes ago—until you run `git fetch` to refresh `origin/main`!

---

## D. Internal Working

Inside `.git/refs/`:
- `.git/refs/heads/main` — your local `main` commit hash.
- `.git/refs/remotes/origin/main` — cached snapshot of `origin`'s `main` commit hash.
- `.git/config` records the **upstream tracking relationship**:

```ini
[branch "main"]
    remote = origin
    merge = refs/heads/main
```

That config block is what allows `git status` to compute *"ahead by 2 commits, behind by 1 commit"* and lets `git push` / `git pull` work with zero extra arguments.

---

## E. Visual Explanation

### Local and Remote Repository Synchronization

```mermaid
flowchart LR
    subgraph Local["Your Computer"]
        WD["Working Directory"]
        LMAIN["Local branch: main (refs/heads/main)"]
        RTRACK["Remote-tracking bookmark: origin/main (refs/remotes/origin/main)"]
        WD --- LMAIN
    end

    subgraph Remote["Remote Server (GitHub / Bare Repo)"]
        RMAIN["Remote branch: main (refs/heads/main)"]
    end

    LMAIN -->|"git push (updates Remote + origin/main)"| RMAIN
    RMAIN -->|"git fetch (updates origin/main ONLY)"| RTRACK
    RTRACK -->|"git merge origin/main (or git pull = fetch + merge)"| LMAIN
```

---

## F. Command Demonstrations

### Syntax

```bash
git branch -a              # List local AND remote-tracking branches
git branch -vv             # Show tracking upstream + ahead/behind counts
```

### Reproducible Example (Disposable Bare Remote + Local Clone)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main server.git
git clone server.git dev-a
cd dev-a
printf 'hello\n' > README.md
git add README.md && git commit -m "Initial commit"
git push -u origin main

git branch -a
git branch -vv
cat .git/refs/heads/main
cat .git/refs/remotes/origin/main
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
* main
  remotes/origin/main
* main 4c8a2d1 [origin/main] Initial commit
4c8a2d1...
4c8a2d1...
```

### What Changed

We simulated a GitHub server locally with `server.git`, cloned it into `dev-a`, pushed `main`, and verified that `.git/refs/heads/main` and `.git/refs/remotes/origin/main` now hold the same hash.

### Common Mistakes

- **Thinking `git status` checks GitHub live over the internet:** `git status` only compares local `main` against your cached local `origin/main`. Run `git fetch` first to see remote updates!

---

## G. Practical Exercise

Complete **Exercise 04.1: Observe Ahead/Behind Tracking with a Local Bare Remote** in [Module 04 Exercises](./exercises/README.md#exercise-041-observe-aheadbehind-tracking-with-a-local-bare-remote).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `git status` says "up to date" when teammate says they pushed | Local `origin/main` hasn't been refreshed | Run `git fetch origin` first |
| `There is no tracking information for the current branch` | Local branch not linked to a remote branch yet | Run `git push -u origin <branch>` or `git branch --set-upstream-to=origin/<branch>` |

---

## I. Knowledge Check

Verify your answers in [Module 04 Answer Key](./exercises/answers.md#local-vs-remote).

1. **Conceptual:** Explain why `origin/main` is stored inside `.git/refs/remotes/origin/main` on *your* computer rather than queried on every command.
2. **Multiple Choice:** If you run `git branch -a` and see `remotes/origin/main`, can you edit files directly onto `origin/main`?
   - A) Yes, with `git switch origin/main`
   - B) No—remote-tracking branches are read-only bookmarks updated by `fetch`/`push`; attempting to check one out directly puts you in detached `HEAD`
   - C) Only if you have admin permissions on GitHub
   - D) Yes, if you use `git add --remote`
3. **Practical Task:** Run `git branch -vv` inside a disposable cloned repo to verify upstream tracking status.

---

## References

- [Pro Git Book — Chapter 3.5: Git Branching - Remote Branches](https://git-scm.com/book/en/v2/Git-Branching-Remote-Branches)

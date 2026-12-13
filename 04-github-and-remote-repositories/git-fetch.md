[← git push](./git-push.md) | [Module 04](./README.md) | [Next: git pull →](./git-pull.md)

# `git fetch`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Download new commits, branches, and tags from a remote safely using `git fetch`.
- Explain why `git fetch` **never alters your Working Directory or local branches**.
- Inspect fetched commits (`git log ..origin/main`) before deciding how to integrate them.
- Clean up stale remote-tracking branches using `git fetch --prune`.

---

## B. Prerequisites

- [git push](./git-push.md)
- [Local vs. Remote](./local-vs-remote.md)

---

## C. Conceptual Explanation

`git fetch` asks the remote repository: *"What new commits, branches, and tags exist on the server that I don't have yet?"* and downloads them to your local `.git/` database.

Crucially, **`git fetch` is 100% non-destructive and safe**:
- It updates your remote-tracking bookmarks (`origin/main`, `origin/feat/...`).
- It does **not** touch your Working Directory files, your Staging Area, or your local branch pointers (`main`).

That lets you inspect incoming changes calmly (`git diff main origin/main` or `git log main..origin/main --oneline`) before merging or rebasing them!

---

## D. Internal Working

When you run `git fetch origin`:
1. Git reads `[remote "origin"]`'s fetch refspec (`+refs/heads/*:refs/remotes/origin/*`) in `.git/config`.
2. Git negotiates with `origin` to download only missing commits/trees/blobs as a packfile into `.git/objects/`.
3. Git updates `.git/refs/remotes/origin/*` (and writes `FETCH_HEAD` temporarily).
4. If `--prune` (`-p`) is passed, Git deletes local `refs/remotes/origin/*` bookmarks for branches already deleted on GitHub.

---

## E. Visual Explanation

```mermaid
flowchart LR
    R["Remote main at C3"] -->|"git fetch origin"| RT["Local origin/main updates to C3"]
    L["Local main stays untouched at C2"] --- WD["Working Directory untouched"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git fetch [<remote>]
git fetch --all --prune    # Fetch from all remotes and remove stale remote-tracking refs
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main server.git
git clone server.git dev1
cd dev1
printf 'v1\n' > app.py && git add app.py && git commit -m "C1: initial"
git push -u origin main

# dev2 clones, commits, and pushes C2
cd "$WORK_DIR"
git clone server.git dev2
cd dev2
printf 'v2\n' > app.py && git add app.py && git commit -m "C2: teammate update"
git push origin main

# dev1 runs git fetch -> safe inspection without touching working files!
cd "$WORK_DIR/dev1"
git fetch origin
git log --oneline main..origin/main
cat app.py    # Still v1!
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
From /tmp/tmp.A1b2C3/server
   4c8a2d1..9e3f1b0  main       -> origin/main
9e3f1b0 C2: teammate update
v1
```

### What Changed

`dev1` downloaded `9e3f1b0` into `.git/objects/` and moved `origin/main` to `9e3f1b0`, while local `main` and `app.py` stayed untouched at `v1`.

### Related Commands

- `git pull`: Runs `git fetch` followed automatically by `git merge` (or `git rebase`).

### Common Mistakes

- **Expecting `git fetch` to update the files in your editor:** `git fetch` intentionally leaves your files untouched. To bring fetched commits into your local branch, follow up with `git merge origin/main` or `git rebase origin/main` (or use `git pull`).

---

## G. Practical Exercise

Complete **Exercise 04.5: Fetch, Inspect, and Prune Stale Branches** in [Module 04 Exercises](./exercises/README.md#exercise-045-fetch-inspect-and-prune-stale-branches).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| Deleted branches on GitHub still appear in `git branch -r` | Plain `git fetch` keeps old `origin/*` refs by default | Run `git fetch --prune` (or `git config --global fetch.prune true`) |

---

## I. Knowledge Check

Verify your answers in [Module 04 Answer Key](./exercises/answers.md#git-fetch).

1. **Conceptual:** Why is it always safe to run `git fetch` even while you have half-finished uncommitted edits in your Working Directory?
2. **Multiple Choice:** After running `git fetch origin`, which command lists commits on `origin/main` that are not yet in your local `main`?
   - A) `git status --remote`
   - B) `git log main..origin/main --oneline`
   - C) `git push --dry-run`
   - D) `git init --log`
3. **Practical Task:** Configure `fetch` + inspect `main..origin/main` in a two-clone disposable simulation.

---

## References

- [Git Documentation — `git-fetch`](https://git-scm.com/docs/git-fetch)

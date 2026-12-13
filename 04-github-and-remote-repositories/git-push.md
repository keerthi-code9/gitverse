[← git remote](./git-remote.md) | [Module 04](./README.md) | [Next: git fetch →](./git-fetch.md)

# `git push`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Upload local branch commits to a remote repository using `git push`.
- Set upstream branch tracking on the first push using `git push -u origin <branch>`.
- Understand why Git rejects non-fast-forward pushes (`[rejected]`) and how to sync safely.
- Clearly contrast `--force` vs. **`--force-with-lease`**—and know why force-pushing shared branches is dangerous.

---

## B. Prerequisites

- [git remote](./git-remote.md)
- [Local vs. Remote](./local-vs-remote.md)

---

## C. Conceptual Explanation

`git push` publishes commits from your local branch to a remote repository (such as GitHub) and updates your local `origin/<branch>` bookmark to match.

### `git push` vs. `git fetch`

- **`git push`**: **Outbound** — sends *your* new local commits up to the remote repository (requires write permission on that remote).
- **`git fetch`**: **Inbound** — downloads *others'* new commits from the remote into your local `origin/*` tracking refs (safe, read-only toward your local branches).

### Why Git Rejects Non-Fast-Forward Pushes

If a teammate pushed commit `C3` to `main` on GitHub while you committed `C4` locally from `C2`, your local `main` does **not** contain `C3`. When you run `git push`, Git rejects it (`! [rejected] ... non-fast-forward`) to stop you from accidentally erasing `C3` on the server! You must `fetch` + integrate (`merge` or `rebase`) `C3` first, then push.

### `--force` vs. `--force-with-lease`

Sometimes after rebasing or amending **your own private feature branch** (before anyone else bases work on it), you intentionally rewrote history and want to update your PR branch on GitHub.

| Flag | Behavior | Safety |
| :--- | :--- | :--- |
| `--force` (`-f`) | Blindly overwrites the remote branch with your local branch, even if someone else pushed new commits since your last `fetch` | **Dangerous!** Can silently wipe teammates' commits |
| `--force-with-lease` | Overwrites the remote branch **ONLY IF** the remote tip still matches your local `origin/<branch>` expectation (meaning nobody else pushed unexpected commits) | **Much safer**—aborts if the remote changed behind your back |

> **Safety Rule:**
> - **What force-push changes:** Moves the **remote** branch pointer backward or to rewritten commits, abandoning previous remote commits.
> - **Reversible?** Remote commits aren't in *your* reflog if pushed by someone else; recovering them on GitHub can be difficult or impossible once garbage-collected.
> - **When NOT to use it:** **NEVER** force-push (`--force` or `--force-with-lease`) to shared branches like `main` or `develop`. Only use `--force-with-lease` on personal feature/PR branches you exclusively control.

---

## D. Internal Working

When you run `git push -u origin feat/login`:
1. Git compares your local `refs/heads/feat/login` against the remote's `refs/heads/feat/login`.
2. Git computes which commit/tree/blob objects the remote is missing, packs them into a compressed packfile, and transfers them.
3. The remote checks that the update is a **fast-forward** (unless `--force` / `--force-with-lease` is given) and updates its `refs/heads/feat/login`.
4. Your local Git updates `.git/refs/remotes/origin/feat/login` and (because of `-u` / `--set-upstream`) writes the tracking config into `.git/config`.

---

## E. Visual Explanation

```mermaid
flowchart TD
    PUSH["git push origin main"] --> CHECK{"Is remote main an ancestor of local main?"}
    CHECK -->|"Yes (fast-forward)"| OK["Remote main advances cleanly + origin/main updated"]
    CHECK -->|"No (diverged)"| REJ["REJECTED: fetch first to integrate remote commits"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git push -u origin <branch>             # First push: sets upstream tracking
git push                                # Subsequent pushes on tracked branch
git push --force-with-lease             # Safe force-push for private rebased branch ONLY
git push origin --delete <branch>       # Delete a remote branch (e.g., after PR merge)
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main server.git
git clone server.git dev1
cd dev1
printf 'v1\n' > app.py && git add app.py && git commit -m "Initial commit"
git push -u origin main

# Create and push a feature branch
git switch -c feat/login
printf 'login\n' > auth.py && git add auth.py && git commit -m "Add login"
git push -u origin feat/login

# Simulate non-fast-forward rejection via a second clone
cd "$WORK_DIR"
git clone server.git dev2
cd dev2
printf 'from dev2\n' > dev2.txt && git add dev2.txt && git commit -m "Dev2 update"
git push origin main

# dev1 commits locally without pulling dev2's commit -> push rejected!
cd "$WORK_DIR/dev1"
git switch main
printf 'from dev1\n' > dev1.txt && git add dev1.txt && git commit -m "Dev1 update"
git push origin main || true
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output (Rejection on `dev1`):**

```text
To /tmp/tmp.A1b2C3/server.git
 ! [rejected]        main -> main (fetch first)
error: failed to push some refs to '/tmp/tmp.A1b2C3/server.git'
hint: Updates were rejected because the remote contains work that you do not
hint: have locally. This is usually caused by another repository pushing to
hint: the same ref. If you want to integrate the remote changes, use
hint: 'git pull' before pushing again.
```

### What Changed

`server.git` accepted `dev1`'s initial push and `feat/login`, accepted `dev2`'s push to `main`, and safely blocked `dev1`'s stale push so `dev2`'s work was preserved.

### Related Commands

- `git fetch` / `git pull`: Retrieve missing remote commits before pushing.

### Common Mistakes

- **Forgetting `-u` on a brand-new branch:** Git warns `The current branch ... has no upstream branch`. Simply run the suggested `git push --set-upstream origin <branch>`.
- **Using `--force` to bypass a `[rejected]` push on `main`:** Destroys teammates' pushed commits! Always `git fetch` + `merge` or `rebase` instead.

---

## G. Practical Exercise

Complete **Exercise 04.4: Simulate a Non-Fast-Forward Push Rejection** in [Module 04 Exercises](./exercises/README.md#exercise-044-simulate-a-non-fast-forward-push-rejection).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `! [rejected] main -> main (fetch first)` | Remote has commits you haven't pulled yet | Run `git pull --rebase` (or `git pull`), resolve any conflicts, then `git push` |
| `fatal: The current branch feat/x has no upstream branch` | Local branch was never pushed with `-u` | Run `git push -u origin feat/x` |

---

## I. Knowledge Check

Verify your answers in [Module 04 Answer Key](./exercises/answers.md#git-push).

1. **Conceptual:** Why is `git push --force-with-lease` strictly safer than `git push --force` after rebasing a private PR branch?
2. **Multiple Choice:** What does the `-u` flag in `git push -u origin feat/ui` do?
   - A) Uploads uncommitted working files
   - B) Records `origin/feat/ui` as the upstream tracking branch for `feat/ui`
   - C) Deletes `feat/ui` on GitHub after pushing
   - D) Forces overwrite on the server
3. **Practical Task:** Simulate two clones (`dev1` and `dev2`) pushing to the same bare repo and observe Git's `[rejected]` safeguard firsthand.

---

## References

- [Git Documentation — `git-push`](https://git-scm.com/docs/git-push)

[← git fetch](./git-fetch.md) | [Module 04](./README.md) | [Next: SSH Authentication →](./ssh-authentication.md)

# `git pull`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Explain `git pull` accurately as a two-step compound command (`git fetch` + `git merge` or `git rebase`).
- Contrast **`git fetch`** vs. **`git pull`** and know when to prefer each.
- Use `--ff-only` and `--rebase` flags cleanly to avoid unwanted accidental merge commits on `main`.

---

## B. Prerequisites

- [git fetch](./git-fetch.md)
- [Module 03 — Rebasing](../03-branching-and-merging/rebasing.md)

---

## C. Conceptual Explanation

`git pull` is a convenience shortcut that executes two steps in sequence:
1. **`git fetch`** (downloads new commits from the remote into `origin/<branch>`).
2. **Integrate** `origin/<branch>` into your current local branch (either via **`git merge`** by default or **`git rebase`** if `--rebase` / `pull.rebase` is configured).

### `git fetch` vs. `git pull`

| Aspect | `git fetch` | `git pull` |
| :--- | :--- | :--- |
| **Updates `origin/*` refs?** | Yes | Yes |
| **Modifies your current branch & Working Directory?** | **No** | **Yes** |
| **Can trigger merge/rebase conflicts immediately?** | **Never** | **Yes** |
| **Best used when** | You want to inspect remote updates safely first | You are ready to integrate remote commits into your current branch right now |

### Avoiding Accidental Divergent Pull Errors

Modern Git (2.27+) warns if your local branch and remote branch have diverged and `pull.rebase` / `pull.ff` isn't configured (`Need to specify how to reconcile divergent branches`). Passing:
- `git pull --ff-only`: Only updates if your local branch can fast-forward cleanly (safest default when tracking `main`!).
- `git pull --rebase`: Replays your unpushed local commits cleanly on top of the fetched remote commits.

---

## D. Internal Working

Running `git pull origin main` is equivalent to:
```bash
git fetch origin main
git merge FETCH_HEAD      # Or: git rebase FETCH_HEAD (with --rebase)
```

If you have uncommitted edits touching files that changed remotely, Git aborts the merge/rebase step cleanly—just like `git merge` or `git rebase` locally—leaving `origin/main` updated from step 1 so you can stash/commit and finish step 2!

---

## E. Visual Explanation

```mermaid
flowchart TD
    PULL["git pull"] --> FETCH["Step 1: git fetch (updates origin/main)"]
    FETCH --> MODE{"Integration Mode"}
    MODE -->|"--ff-only (clean local main)"| FF["Fast-forward main to origin/main"]
    MODE -->|"default / --no-rebase"| MRG["git merge origin/main"]
    MODE -->|"--rebase"| REB["git rebase origin/main"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git pull                        # Fetch + integrate configured upstream
git pull --ff-only              # Safe: fast-forward only (fails cleanly if diverged)
git pull --rebase               # Fetch + rebase local commits onto upstream
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main server.git
git clone server.git dev1
cd dev1
printf 'v1\n' > app.py && git add app.py && git commit -m "C1"
git push -u origin main

# dev2 clones and pushes C2
cd "$WORK_DIR"
git clone server.git dev2
cd dev2
printf 'v2\n' > docs.md && git add docs.md && git commit -m "C2: docs"
git push origin main

# dev1 commits C3 locally, then runs git pull --rebase for clean linear history!
cd "$WORK_DIR/dev1"
printf 'v3\n' > feature.py && git add feature.py && git commit -m "C3: feature"
git pull --rebase
git log --oneline --graph
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
Successfully rebased and updated refs/heads/main.
* 8a4f2c1 (HEAD -> main) C3: feature
* 3e7b9d0 (origin/main, origin/HEAD) C2: docs
* 1c2d3e4 C1
```

### What Changed

`dev1` fetched `C2` and replayed its unpushed `C3` cleanly on top of `origin/main` without creating an unnecessary `"Merge branch 'main' of ..."` commit.

### Related Commands

- `git fetch`: Safer first half of `git pull`.

### Common Mistakes

- **Running `git pull` blindly with dirty uncommitted files:** Can block mid-pull. Run `git status` first (and `git stash` or commit before pulling).
- **Creating messy `"Merge branch 'main' of github.com/..."` commits every day:** Use `git pull --rebase` (or `git config --global pull.rebase true`) when syncing unpushed local commits on your branch.

---

## G. Practical Exercise

Complete **Exercise 04.6: Compare `git pull` Merge vs. `git pull --rebase`** in [Module 04 Exercises](./exercises/README.md#exercise-046-compare-git-pull-merge-vs-git-pull---rebase).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `hint: You have divergent branches and need to specify how to reconcile them.` | Local branch has unpushed commits AND remote has new commits | Pass `git pull --rebase` (for local unpushed work) or `git pull --no-rebase`, or configure `git config --global pull.ff only` |
| `error: Your local changes to the following files would be overwritten by merge` | Uncommitted edits clash with incoming remote changes | Commit or `git stash`, run `git pull`, then `git stash pop` |

---

## I. Knowledge Check

Verify your answers in [Module 04 Answer Key](./exercises/answers.md#git-pull).

1. **Conceptual:** What two Git commands does `git pull` execute under the hood?
2. **Multiple Choice:** Why do many teams prefer `git pull --ff-only` when pulling updates into a local `main` branch?
   - A) It automatically deletes remote branches
   - B) It ensures `main` only updates cleanly via fast-forward and warns you if you accidentally made divergent local commits on `main`
   - C) It skips fetching objects
   - D) It disables merge conflict checks
3. **Practical Task:** Test `git pull --rebase` in a two-clone disposable setup and verify linear history.

---

## References

- [Git Documentation — `git-pull`](https://git-scm.com/docs/git-pull)

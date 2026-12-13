[← git add](./git-add.md) | [Module 02](./README.md) | [Next: git log →](./git-log.md)

# `git commit`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Record staged changes cleanly using `git commit -m` and editor-based commit messages.
- Understand when `git commit -a` is convenient—and what it skips (untracked files!).
- Safely revise the most recent **unpushed** commit using `git commit --amend`.
- Explain why amending already-pushed commits rewrites history and causes trouble on shared branches.

---

## B. Prerequisites

- [git add](./git-add.md)
- [Module 01 — Commits](../01-git-fundamentals/05-commits.md)

---

## C. Conceptual Explanation

`git commit` takes everything currently in the Staging Area (`.git/index`) and permanently seals it into a **commit object** in your local repository history.

Think of `git commit` as taking a labeled photograph of the stage (`git add` arranges who is on stage; `git commit` clicks the shutter).

### Amending an Unpushed Mistake (`--amend`)

Forgot to include one file or made a typo in your last commit message? If you have **not** pushed that commit to a shared remote branch yet, `git commit --amend` creates a replacement commit that keeps the same parent as the previous commit—effectively replacing the tip commit cleanly.

> **Safety Rule:** Never amend commits that teammates have already pulled onto a shared branch, because `--amend` generates a **brand-new commit hash** (rewriting history).

---

## D. Internal Working

When `git commit --amend` runs on commit `C2` (whose parent is `C1`):
1. Git reads the current Staging Area (`.git/index`), which starts from `C2` plus anything new you ran `git add` on.
2. Git writes a **new** commit object `C2'` whose parent is **`C1`** (not `C2`!).
3. Git moves the current branch ref (e.g., `refs/heads/main`) to `C2'`.
4. `C2` becomes unreachable from the branch (though still recoverable via `git reflog` for ~30–90 days locally).

---

## E. Visual Explanation

### Normal Commit vs. `git commit --amend`

```mermaid
flowchart LR
    C1["C1"] <--"parent"-- C2["C2 (old tip, now unreferenced)"]
    C1 <--"parent"-- C2P["C2' (amended commit, new hash)"]
    MAIN["main"] --> C2P
```

---

## F. Command Demonstrations

### Syntax

```bash
git commit -m "<message>"
git commit -a -m "<message>"       # Auto-stage modified/deleted tracked files, then commit
git commit --amend -m "<new-msg>" # Replace tip commit (unpushed only!)
git commit --amend --no-edit      # Fold newly staged files into tip commit keeping same message
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > app.py
git add app.py
git commit -m "Add app skeleton"

# Forgot README.md! Stage it and amend the unpushed commit:
printf '# App\n' > README.md
git add README.md
git commit --amend --no-edit

git log --oneline
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
[main (root-commit) 8d1c2e4] Add app skeleton
 1 file changed, 1 insertion(+)
 create mode 100644 app.py
[main (root-commit) 9f4a7b1] Add app skeleton
 2 files changed, 2 insertions(+)
 create mode 100644 README.md
 create mode 100644 app.py
9f4a7b1 Add app skeleton
```

Notice the commit hash changed (`8d1c2e4` → `9f4a7b1`) and `git log` shows **one** clean commit containing both files.

### What Changed

A new root commit `9f4a7b1` replaced `8d1c2e4` on `main`.

### Related Commands

- `git commit --allow-empty -m "Trigger CI"`: Creates an empty commit (useful occasionally to re-run CI pipelines).

### Common Mistakes

- **Thinking `git commit -a` includes new files:** `-a` only auto-stages **already-tracked** files; brand-new untracked files are still ignored unless you run `git add`.
- **Amending a commit already pushed to `main`:** Causes diverged history with collaborators and forces a dangerous force-push.

---

## G. Practical Exercise

Complete **Exercise 02.4: Amend a Forgotten File into an Unpushed Commit** in [Module 02 Exercises](./exercises/README.md#exercise-024-amend-a-forgotten-file-into-an-unpushed-commit).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `Aborting commit due to empty commit message` | Closed editor without saving a non-empty message | Re-run `git commit` and enter a message |
| `Please tell me who you are` (`Author identity unknown`) | `user.name` or `user.email` not configured | Set them with `git config --global` (see [Module 00 Lesson 05](../00-getting-started/05-setting-up-git.md)) |

---

## I. Knowledge Check

Verify your answers in [Module 02 Answer Key](./exercises/answers.md#git-commit).

1. **Conceptual:** Does `git commit --amend` edit the existing commit object in place, or create a new commit object? Why?
2. **Multiple Choice:** Which files does `git commit -am "Update"` skip?
   - A) Modified tracked files
   - B) Deleted tracked files
   - C) New untracked files
   - D) Files in subdirectories
3. **Practical Task:** In a disposable repo, create a commit, realize you forgot a file, stage it, and fold it in using `git commit --amend --no-edit`.

---

## References

- [Git Documentation — `git-commit`](https://git-scm.com/docs/git-commit)

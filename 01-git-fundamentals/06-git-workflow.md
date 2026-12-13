[← 05 — Commits](./05-commits.md) | [Module 01](./README.md) | [Next: Module 02 →](../02-essential-commands/README.md)

# 06 — Git Workflow

## A. Learning Objectives

After completing this lesson, you will be able to:

- Connect the **Working Directory**, **Staging Area**, and **Repository** into a smooth, repeatable daily loop.
- Predict the output of `git status`, `git diff`, and `git diff --staged` at every step of the edit-stage-commit cycle.
- Catch unwanted changes *before* they enter commit history.

---

## B. Prerequisites

- [03 — Working Directory](./03-working-directory.md)
- [04 — Staging Area](./04-staging-area.md)
- [05 — Commits](./05-commits.md)

---

## C. Conceptual Explanation

Now that you understand each piece of Git's local architecture, let's put them together into the core **local Git workflow**:

1. **Modify** files in your Working Directory.
2. **Inspect** changes (`git status`, `git diff`) to verify you edited only what you intended.
3. **Stage** the exact snapshot (`git add`) into `.git/index`.
4. **Review staged changes** (`git diff --staged`).
5. **Commit** (`git commit`) to record the immutable snapshot in `.git/objects/` and advance your branch pointer.
6. **Verify** (`git status`, `git log`) that the working tree is clean and history looks right.

This loop (`Edit → Inspect → Stage → Verify → Commit`) is the heartbeat of every Git user's day, whether you are a solo student or a staff engineer.

---

## D. Internal Working

Across one full workflow cycle, Git compares three trees:

| Comparison | Command | What It Answers |
| :--- | :--- | :--- |
| Working Directory vs. Staging Area | `git diff` | *"What edits have I made on disk that are NOT staged yet?"* |
| Staging Area vs. `HEAD` | `git diff --staged` | *"What exact changes will go into my next commit?"* |
| Working Directory vs. `HEAD` | `git diff HEAD` | *"What are all my uncommitted changes (both staged and unstaged)?"* |

Once `git commit` completes, `HEAD`, `.git/index`, and the committed files in the Working Directory all match the exact same tree snapshot—so `git status` reports a clean working tree and both `git diff` and `git diff --staged` return empty output.

---

## E. Visual Explanation

### Basic Local Git Workflow

```mermaid
flowchart LR
    EDIT["1. Edit Files (Working Directory)"] --> STATUS["2. Inspect (git status / git diff)"]
    STATUS --> ADD["3. Stage Snapshot (git add)"]
    ADD --> REVIEW["4. Review Staged (git diff --staged)"]
    REVIEW -->|"Needs adjustment"| EDIT
    REVIEW -->|"Looks clean"| COMMIT["5. Record Snapshot (git commit)"]
    COMMIT --> CLEAN["6. Clean Working Tree (git log)"]
    CLEAN -->|"Next task"| EDIT
```

---

## F. Command Demonstrations

### Reproducible End-to-End Cycle (Disposable Directory)

In Bash:

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main

# Step 1 & 2: Create initial file and commit
printf '# Calculator\n' > README.md
git add README.md
git commit -m "Initialize project README"

# Step 3: Edit Working Directory
printf 'def add(a, b): return a + b\n' > calc.py
printf 'Supports addition.\n' >> README.md
git status -s

# Step 4: Stage only calc.py first
git add calc.py
git diff --staged
git diff

# Step 5: Commit calc.py, then stage and commit README update separately
git commit -m "Add add() helper function"
git add README.md
git commit -m "Document addition feature in README"

# Step 6: Verify clean state and history
git status
git log --oneline

cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
 M README.md
?? calc.py
diff --git a/calc.py b/calc.py
new file mode 100644
index 0000000..9e2a4b1
--- /dev/null
+++ b/calc.py
@@ -0,0 +1 @@
+def add(a, b): return a + b
diff --git a/README.md b/README.md
index 8a1d3c2..4f9b7e0 100644
--- a/README.md
+++ b/README.md
@@ -1 +1,2 @@
 # Calculator
+Supports addition.
On branch main
nothing to commit, working tree clean
3c9e1a0 Document addition feature in README
7b4d2f8 Add add() helper function
1a2b3c4 Initialize project README
```

### What Changed

Two logically distinct changes (`calc.py` implementation and `README.md` documentation) became two clean, separate commits instead of one mixed commit.

### Common Mistakes

- **Skipping `git status` and `git diff --staged`:** Leads to committing temporary debug files, broken half-edits, or sensitive config files.
- **Panicking when `git diff` prints nothing after `git add`:** Remember that `git diff` compares Working Directory vs. Staging Area! Once you stage all edits, they match the Staging Area, so use `git diff --staged` to view them.

---

## G. Practical Exercise

Complete **Exercise 01.6: Two-Commit Separation Challenge** in the [Module 01 Exercises](./exercises/README.md#exercise-016-two-commit-separation-challenge).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `git diff` returns empty output even though you edited a file | You already ran `git add` on that file | Run `git diff --staged` (or `git diff HEAD`) to inspect staged changes |
| Accidentally committed too early before adding a file | Forgot `git add` on the second file | Either make a clean second commit or, if unpushed, stage the file and run `git commit --amend` |

---

## I. Knowledge Check

Verify your answers in the [Module 01 Answer Key](./exercises/answers.md#lesson-06--git-workflow).

1. **Conceptual:** Why does `git diff` output nothing immediately after you run `git add` on all modified files?
2. **Multiple Choice:** Which command shows all uncommitted changes—combining both staged edits and unstaged edits—compared to `HEAD`?
   - A) `git diff`
   - B) `git diff --staged`
   - C) `git diff HEAD`
   - D) `git log -p`
3. **Multiple Choice:** What is the recommended sequence before running `git commit`?
   - A) `git commit` → `git add` → `git status`
   - B) `git status` → `git add` → `git diff --staged` → `git commit`
   - C) `git init` → `git push` → `git commit`
   - D) `git rm` → `git commit`
4. **Practical Task:** In a disposable repo, create two separate commits from two files edited at the same time, ending with a clean working tree.

---

## References

- [Pro Git Book — Chapter 2.2: Recording Changes to the Repository](https://git-scm.com/book/en/v2/Git-Basics-Recording-Changes-to-the-Repository)
- [Git Documentation — `git-diff`](https://git-scm.com/docs/git-diff)

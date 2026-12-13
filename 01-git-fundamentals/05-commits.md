[← 04 — Staging Area](./04-staging-area.md) | [Module 01](./README.md) | [Next: 06 — Git Workflow →](./06-git-workflow.md)

# 05 — Commits

## A. Learning Objectives

After completing this lesson, you will be able to:

- Describe what a Git **commit** contains (tree snapshot, parent pointer(s), author/committer, message).
- Explain how `HEAD` and the current branch pointer move when a new commit is recorded.
- Write clear, atomic commit messages that explain *what* changed and *why*.
- Explain what **detached HEAD** means at a basic level.

---

## B. Prerequisites

- [04 — Staging Area](./04-staging-area.md)

---

## C. Conceptual Explanation

### What Is a Commit?

A **commit** is an immutable milestone in your project's history. It records the exact snapshot currently staged in `.git/index`, links back to the commit(s) that came immediately before it, and attaches human-readable metadata explaining the change.

### Why Commits Matter

Without commits, version control would just be an auto-save log. Meaningful commits give your team:

- **Logical checkpoints:** Roll back a specific change without losing unrelated work.
- **Documentation in context:** Reading `git log` or `git blame` months later tells you *why* a workaround exists.
- **Safe collaboration:** Pull Requests and code reviews operate on clean sequences of commits.

### Writing Good Commit Messages

A widely adopted standard is:
- **Subject line (50 chars or fewer):** Imperative mood, capitalized, no trailing period (e.g., `Add password length validation` rather than `Added stuff` or `WIP`).
- **Blank line**
- **Optional body (wrapped at ~72 chars):** Explain *why* the change was needed, edge cases, or trade-offs.

---

## D. Internal Working

### Step-by-Step: What `git commit` Does Internally

When you run `git commit -m "Add login validator"`:

1. Git reads `.git/index` and creates **tree** object(s) representing the staged directory hierarchy inside `.git/objects/`.
2. Git looks up the commit hash currently pointed to by `HEAD` (via `.git/HEAD` → `.git/refs/heads/main`) and sets that hash as `parent` (unless this is the very first *root* commit, which has no parent).
3. Git creates a **commit** object containing: `tree <hash>`, `parent <hash>`, `author <name> <email> <timestamp>`, `committer <name> <email> <timestamp>`, and your commit message.
4. Git hashes that commit object and writes it to `.git/objects/`.
5. Git updates the branch pointer file (`.git/refs/heads/main`) to store the **new commit's hash**. `HEAD` still points to `refs/heads/main`, so `HEAD` now resolves to the new commit!

### Attached vs. Detached `HEAD`

- **Normal (attached) `HEAD`:** `.git/HEAD` contains `ref: refs/heads/main`. Committing moves `main` forward automatically.
- **Detached `HEAD`:** `.git/HEAD` contains a raw commit hash (e.g., `a1b2c3d...`) instead of a branch name. You can inspect old commits safely, but if you make new commits while detached without creating a branch, those commits won't belong to any branch.

---

## E. Visual Explanation

### Git Commit History and `HEAD` Movement

```mermaid
flowchart LR
    C1["Commit C1 (root)"] <--"parent"-- C2["Commit C2"]
    C2 <--"parent"-- C3["Commit C3 (latest)"]
    MAIN["branch: main"] --> C3
    HEAD["HEAD"] --> MAIN
```

When you create `C4` on `main`, `C4` sets `parent = C3`, and `main` advances from `C3` to `C4` while `HEAD` continues pointing to `main`.

---

## F. Command Demonstrations

### Syntax

```bash
git commit -m "<subject>"
git commit -m "<subject>" -m "<body>"
git log --oneline
```

### Reproducible Example (Disposable Directory)

In Bash:

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'def validate(pw): return len(pw) >= 8\n' > auth.py
git add auth.py
git commit -m "Add minimum password length check"
cat .git/HEAD
cat .git/refs/heads/main
git log --oneline
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
[main (root-commit) 5d8a1f2] Add minimum password length check
 1 file changed, 1 insertion(+)
 create mode 100644 auth.py
ref: refs/heads/main
5d8a1f29e04b7c1a... (full 40-char commit hash)
5d8a1f2 Add minimum password length check
```

### What Changed

- `.git/objects/` gained a blob (`auth.py`), a root tree, and the root commit `5d8a1f2...`.
- `.git/refs/heads/main` was created containing `5d8a1f2...`.
- `.git/HEAD` continues pointing to `ref: refs/heads/main`.

### Related Commands

- `git commit --amend`: Replaces the most recent unpushed commit with a new commit (covered in Module 02).
- `git show HEAD`: Inspects the latest commit's metadata and diff.

### Common Mistakes

- **Running `git commit` with nothing staged:** Git prints `nothing to commit` or `Changes not staged for commit` and aborts safely.
- **Vague commit messages (`fix`, `update`, `asdf`):** Makes history useless when debugging regressions weeks later.
- **Bundling unrelated tasks in one huge commit:** Makes code review and selective rollback hard.

---

## G. Practical Exercise

Complete **Exercise 01.5: Trace `HEAD` and `.git/refs/heads/main` Across Commits** in the [Module 01 Exercises](./exercises/README.md#exercise-015-trace-head-and-gitrefsheadsmain-across-commits).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `nothing added to commit but untracked files present` | You created/edited files without staging them first | Run `git add <file>` before `git commit` |
| Editor opens unexpectedly and waits | Omitted `-m "..."` flag | Type your message, save, and close the editor (or exit with empty message to abort safely) |

---

## I. Knowledge Check

Verify your answers in the [Module 01 Answer Key](./exercises/answers.md#lesson-05--commits).

1. **Conceptual:** Explain what changes inside `.git/refs/heads/main` and `.git/HEAD` when you make a second commit on `main`.
2. **Multiple Choice:** What distinguishes a **root commit** from all subsequent commits in a linear branch?
   - A) It has no tree object
   - B) It has no parent commit pointer
   - C) It cannot contain files
   - D) It is stored outside `.git/objects/`
3. **Multiple Choice:** Which commit message follows best practice?
   - A) `fixed bug`
   - B) `changes`
   - C) `Fix null pointer when parsing empty CSV header`
   - D) `asdfghjkl`
4. **Practical Task:** In a disposable repo, create two commits and inspect `.git/refs/heads/main` after each commit to verify the hash updated.

---

## References

- [Git Documentation — `git-commit`](https://git-scm.com/docs/git-commit)
- [Pro Git Book — Chapter 2.2: Recording Changes to the Repository](https://git-scm.com/book/en/v2/Git-Basics-Recording-Changes-to-the-Repository)

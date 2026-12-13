[← Merging Branches](./merging-branches.md) | [Module 03](./README.md) | [Next: Rebasing →](./rebasing.md)

# Merge Conflicts

## A. Learning Objectives

After completing this lesson, you will be able to:

- Explain **why** merge conflicts happen and why they are a normal safety mechanism, not an error.
- Read Git's conflict markers (`<<<<<<<`, `=======`, `>>>>>>>`) and optional `diff3` common-ancestor blocks (`|||||||`).
- Inspect conflicting stages (`1`, `2`, `3`) inside `.git/index`.
- Resolve conflicts cleanly, verify tests/code, complete the merge, or safely abort (`git merge --abort`).

---

## B. Prerequisites

- [Merging Branches](./merging-branches.md)

---

## C. Conceptual Explanation

### Why Merge Conflicts Exist

Suppose two branches modify the **exact same lines** (or delete vs. edit the same file) independently since their common ancestor. Git cannot guess which developer's business logic is correct—choosing arbitrarily could silently introduce a bug.

Instead, Git **pauses the merge** in your Working Directory and asks a human to decide the final code.

### Reading Conflict Markers

```text
<<<<<<< HEAD
timeout = 30
=======
timeout = 60
>>>>>>> feat/retry-logic
```

- Between `<<<<<<< HEAD` and `=======`: What your **current branch** (`HEAD`) has ("ours").
- Between `=======` and `>>>>>>> feat/retry-logic`: What the **incoming branch** has ("theirs").
- *(Tip: Enabling `git config --global merge.conflictstyle zdiff3` adds a `||||||| merged common ancestors` section showing what the original line looked like before either branch touched it!)*

---

## D. Internal Working

When a conflict occurs during `git merge`:

1. Git sets `.git/MERGE_HEAD` to the incoming branch's commit hash and `.git/MERGE_MSG` with a prefilled merge message.
2. For each conflicted file, `.git/index` temporarily stores up to **three stage entries** instead of the usual stage `0`:
   - Stage `1`: Common ancestor (base) blob hash
   - Stage `2`: Current branch (`HEAD` / "ours") blob hash
   - Stage `3`: Incoming branch ("theirs") blob hash
3. Git writes the conflict markers directly into the Working Directory file so you can edit it.
4. Running `git add <file>` collapses stages `1/2/3` back into a single resolved stage `0` entry, clearing the conflict state for that file!
5. Running `git commit` (or `git merge --continue`) completes the merge commit using `.git/MERGE_HEAD` as its second parent.

---

## E. Visual Explanation

### Merge Conflict Resolution Workflow

```mermaid
flowchart TD
    START["git merge feat/branch"] --> CHECK{"Overlapping edits on same lines?"}
    CHECK -->|"No"| AUTO["Git auto-merges cleanly"]
    CHECK -->|"Yes"| PAUSE["Merge pauses (CONFLICT reported, MERGE_HEAD set)"]
    PAUSE --> DECIDE{"Resolve or Abort?"}
    DECIDE -->|"Want to cancel"| ABORT["git merge --abort (restores pre-merge state)"]
    DECIDE -->|"Resolve"| EDIT["Edit file, remove <<<<<<< ======= >>>>>>> markers"]
    EDIT --> STAGE["git add resolved-file (clears stage 1/2/3 entries)"]
    STAGE --> TEST["Run tests / verify syntax"]
    TEST --> COMMIT["git commit (creates 2-parent merge commit)"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git status                     # Lists unmerged paths ("both modified:")
git ls-files -u                # Shows stage 1 (base), 2 (ours), 3 (theirs) blob hashes
git add <resolved-file>        # Marks conflict as resolved
git merge --continue           # Completes merge after all conflicts resolved
git merge --abort              # Cancels merge and restores pre-merge state
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'timeout = 10\n' > config.py
git add config.py && git commit -m "C1: initial timeout 10"

git switch -c feat/longer-timeout
printf 'timeout = 60\n' > config.py
git add config.py && git commit -m "C2: set timeout to 60"

git switch main
printf 'timeout = 30\n' > config.py
git add config.py && git commit -m "C3: set timeout to 30"

# Trigger conflict intentionally
git merge feat/longer-timeout || true
cat config.py
git ls-files -u

# Resolve cleanly to 45, stage, and commit
printf 'timeout = 45\n' > config.py
git add config.py
git commit --no-edit
git log --oneline --graph
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
Auto-merging config.py
CONFLICT (content): Merge conflict in config.py
Automatic merge failed; fix conflicts and then commit the result.
<<<<<<< HEAD
timeout = 30
=======
timeout = 60
>>>>>>> feat/longer-timeout
100644 ... 1	config.py
100644 ... 2	config.py
100644 ... 3	config.py
[main 8e3f1b2] Merge branch 'feat/longer-timeout'
*   8e3f1b2 (HEAD -> main) Merge branch 'feat/longer-timeout'
|\
| * 4d2a1c9 (feat/longer-timeout) C2: set timeout to 60
* | 7b5c9e0 C3: set timeout to 30
|/
* 1a2b3c4 C1: initial timeout 10
```

### What Changed

Git paused at `CONFLICT`, recorded stages `1`, `2`, and `3` in `.git/index`, accepted our resolved file (`timeout = 45`) via `git add config.py`, and recorded a two-parent merge commit.

### Related Commands

- `git checkout --ours <file>` / `git checkout --theirs <file>`: Quickly pick one side entirely (use carefully—verify before staging!).
- `git mergetool`: Launches a configured visual 3-way merge GUI.

### Common Mistakes

- **Leaving `<<<<<<<` or `>>>>>>>` markers inside the file and committing:** Breaks Python/JS/JSON syntax immediately! Always search for `<<<<<<<` or run tests before `git commit`.
- **Running `git merge` on a dirty working tree:** Always start merges with a clean Working Directory so `--abort` can cleanly roll back if needed.

---

## G. Practical Exercise

Complete **Exercise 03.5: Create, Inspect, and Resolve a Merge Conflict** in [Module 03 Exercises](./exercises/README.md#exercise-035-create-inspect-and-resolve-a-merge-conflict).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `error: Merging is not possible because you have unmerged files` | Previous merge paused with unresolved conflicts | Resolve and `git add` remaining files, or run `git merge --abort` to start clean |
| Accidentally picked wrong code during conflict resolution before committing | Haven't committed yet, or just realized before pushing | Before committing: `git merge --abort`. Or re-check `git show :1:<file>`, `:2:<file>`, `:3:<file>` |

---

## I. Knowledge Check

Verify your answers in [Module 03 Answer Key](./exercises/answers.md#merge-conflicts).

1. **Conceptual:** What do stages `1`, `2`, and `3` in `git ls-files -u` represent during a merge conflict?
2. **Multiple Choice:** You are mid-conflict and realize you merged the wrong branch. Which command safely restores your repository to how it looked right before `git merge`?
   - A) `git restore .`
   - B) `git merge --abort`
   - C) `git rm --cached`
   - D) `git branch -D`
3. **Practical Task:** Trigger a content conflict in a disposable repo, inspect `git ls-files -u`, resolve by combining both changes, and commit.

---

## References

- [Git Documentation — `git-merge`](https://git-scm.com/docs/git-merge)
- [Pro Git Book — Chapter 3.2: Basic Merge Conflicts](https://git-scm.com/book/en/v2/Git-Branching-Basic-Branching-and-Merging#_basic_merge_conflicts)

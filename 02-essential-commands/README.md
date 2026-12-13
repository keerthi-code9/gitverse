[← Module 01](../01-git-fundamentals/README.md) | **Module 02: Essential Commands** | [Next: Module 03 →](../03-branching-and-merging/README.md)

# Module 02 — Essential Commands

In Module 01 you learned Git's internal three-tree architecture (Working Directory, Staging Area, Repository). Now you will master the everyday local commands that initialize repositories, inspect changes, stage snapshots, record commits, browse history, safely undo mistakes, and remove or rename tracked files.

---

## Module Learning Objectives

By the end of this module, you will be able to:

- Initialize a new repository cleanly with `git init`.
- Diagnose working tree and index states using `git status`, `git diff`, `git log`, and `git show`.
- Stage whole files, patterns, and partial hunks with `git add` and craft clean commits with `git commit`.
- Distinguish `git restore` from `git checkout` for undoing uncommitted changes safely.
- Explain `--soft`, `--mixed`, and `--hard` modes of `git reset` and their exact impact on `HEAD`, Index, and Working Directory.
- Remove, untrack, and rename files properly using `git rm` and `git mv`.

---

## Lessons

| Lesson | Command | Primary Purpose |
| :--- | :--- | :--- |
| [git init](./git-init.md) | `git init` | Create or reinitialize a Git repository |
| [git status](./git-status.md) | `git status` | Inspect Working Directory and Staging Area states |
| [git add](./git-add.md) | `git add` | Stage file contents and hunks into `.git/index` |
| [git commit](./git-commit.md) | `git commit` | Record snapshots, amend unpushed commits |
| [git log](./git-log.md) | `git log` | Browse, filter, and format commit history |
| [git diff](./git-diff.md) | `git diff` | Compare Working Tree, Index, and commits line by line |
| [git show](./git-show.md) | `git show` | Inspect a specific commit, tag, or Git object |
| [git restore](./git-restore.md) | `git restore` | Safely unstage or discard working changes (vs. `checkout`) |
| [git reset](./git-reset.md) | `git reset` | Move `HEAD`/branch pointer (`--soft`, `--mixed`, `--hard`) |
| [git rm](./git-rm.md) | `git rm` | Remove files from Working Tree/Index or untrack only |
| [git mv](./git-mv.md) | `git mv` | Move or rename tracked files and stage the change |

---

## Exercises & Knowledge Checks

- **[Exercises Index](./exercises/README.md)** — Hands-on drills for every Module 02 command
- **[Exercise Solutions](./exercises/solutions.md)** — Verified solutions (open after attempting)
- **[Knowledge Check Answer Key](./exercises/answers.md)** — Answers and explanations for Module 02 quizzes

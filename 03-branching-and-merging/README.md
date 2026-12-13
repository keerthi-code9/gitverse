[← Module 02](../02-essential-commands/README.md) | **Module 03: Branching and Merging** | [Next: Module 04 →](../04-github-and-remote-repositories/README.md)

# Module 03 — Branching and Merging

Branching is one of Git's superpower features. Unlike older systems that duplicated entire directories of source code to create a branch, a Git branch is simply a **41-byte file containing a commit hash**. That design makes creating, switching, and merging parallel lines of work fast, lightweight, and central to modern software engineering.

---

## Module Learning Objectives

By the end of this module, you will be able to:

- Explain how Git branches work internally (`.git/refs/heads/` and `HEAD`).
- Create, list, rename, switch, and safely delete branches using `git branch` and `git switch`.
- Distinguish `git switch` from `git checkout` and handle detached `HEAD` safely.
- Contrast **fast-forward merges** and **three-way merges** (and explain `--no-ff`).
- Diagnose and resolve **merge conflicts** confidently using conflict markers and 3-way stage inspection.
- Explain how **rebasing** replays commits onto a new base, compare `git merge` vs. `git rebase`, and apply the **Golden Rule of Rebasing**.

---

## Lessons

| Lesson | Topic | Core Concepts |
| :--- | :--- | :--- |
| [Understanding Branches](./understanding-branches.md) | Branch Architecture | Branch pointers in `.git/refs/heads/`, `HEAD`, DAG divergence |
| [Creating Branches](./creating-branches.md) | Creating & Cleaning Up | `git branch`, `git switch -c`, naming conventions, `-d` vs. `-D` |
| [Switching Branches](./switching-branches.md) | Context Switching | `git switch` vs. `git checkout`, detached `HEAD`, dirty-tree rules |
| [Merging Branches](./merging-branches.md) | Integrating Work | Fast-forward merge, three-way merge, `--no-ff` merge commits |
| [Merge Conflicts](./merge-conflicts.md) | Resolving Collisions | Conflict markers, index stages 1/2/3, resolving and aborting |
| [Rebasing](./rebasing.md) | Linear History & Trade-Offs | `git rebase`, `merge` vs. `rebase`, history rewriting safety |

---

## Exercises & Knowledge Checks

- **[Exercises Index](./exercises/README.md)** — Hands-on branching, fast-forward, three-way merge, conflict, and rebase drills
- **[Exercise Solutions](./exercises/solutions.md)** — Verified solutions (open after attempting)
- **[Knowledge Check Answer Key](./exercises/answers.md)** — Answers and explanations for Module 03 quizzes

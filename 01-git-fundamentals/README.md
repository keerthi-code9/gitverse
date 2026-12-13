[← Module 00](../00-getting-started/README.md) | **Module 01: Git Fundamentals** | [Next: Module 02 →](../02-essential-commands/README.md)

# Module 01 — Git Fundamentals

This module builds the core mental model that makes every Git command predictable. Instead of memorizing recipes blindly, you will learn **Git's three-tree architecture**, **what lives inside `.git/`**, how **blobs, trees, and commits** form a **Directed Acyclic Graph (DAG)**, and how `HEAD` and branch pointers move as you work.

---

## Module Learning Objectives

By the end of this module, you will be able to:

- Explain Git's content-addressable object database (blobs, trees, commits, tags) and SHA-1 / SHA-256 object formats.
- Inspect the `.git/` directory and describe the purpose of `HEAD`, `objects/`, `refs/`, `index`, and `config`.
- Distinguish the **Working Directory**, **Staging Area (Index)**, and **Repository (HEAD)** clearly.
- Trace how a commit connects to its tree snapshot and parent commit(s) inside Git's DAG.
- Walk through the complete local Git workflow from editing a file to recording a commit.

---

## Lessons

| Lesson | Topic | Core Concepts |
| :--- | :--- | :--- |
| [01 — How Git Works](./01-how-git-works.md) | Object Model & DAG | Blobs, trees, commits, content-addressable storage, SHA-1 vs. SHA-256, DAG |
| [02 — Repositories](./02-repositories.md) | The `.git` Database | Local vs. bare repos, `.git/` directory anatomy, initializing with SHA-256 |
| [03 — Working Directory](./03-working-directory.md) | Working Tree States | Tracked vs. untracked, clean vs. modified, ignored files |
| [04 — Staging Area](./04-staging-area.md) | The Index | `.git/index`, partial staging, why an intermediate staging area exists |
| [05 — Commits](./05-commits.md) | Immutable Snapshots | Commit headers, parent pointers, `HEAD`, atomic commits |
| [06 — Git Workflow](./06-git-workflow.md) | Putting It Together | Working Directory → Staging Area → Repository lifecycle |

---

## Exercises & Knowledge Checks

- **[Exercises Index](./exercises/README.md)** — Hands-on object inspection and three-tree exercises
- **[Exercise Solutions](./exercises/solutions.md)** — Verified solutions (check after attempting)
- **[Knowledge Check Answer Key](./exercises/answers.md)** — Answers and explanations for Module 01 quizzes

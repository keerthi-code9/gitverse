# GitVerse

**Understand. Practise. Collaborate.**

GitVerse is a comprehensive, hands-on educational repository designed to take learners from zero version-control experience to confidently managing real-world software repositories, team workflows, open-source contributions, releases, and disaster recovery.

> **Learning Philosophy:** `LEARN → VISUALIZE → EXECUTE → EXPERIMENT → REFLECT`

Rather than presenting Git as a list of commands to memorize, GitVerse teaches **how Git actually thinks**—its content-addressable object model, Directed Acyclic Graph (DAG) of commits, three-tree architecture (working directory, staging area, repository), and how remote collaboration builds on top of local mechanics.

---

## Who GitVerse Is For

- **Complete beginners** who have never used Git or the command line.
- **Engineering and computer science students** preparing for coursework, hackathons, internships, and technical interviews.
- **Developers** who know basic programming and want a solid mental model of Git and GitHub.
- **Aspiring open-source contributors** learning forks, pull requests, code reviews, and issue etiquette.
- **Intermediate developers** looking to master interactive rebase, `git bisect`, `git reflog`, release management, and safe recovery workflows.

---

## Curriculum Map

| Module | Topic | Level | Key Skills |
| :--- | :--- | :--- | :--- |
| [00 — Getting Started](./00-getting-started/README.md) | Foundations & Setup | Beginner | Version control concepts, Git vs. GitHub, installation, config, terminal basics |
| [01 — Git Fundamentals](./01-git-fundamentals/README.md) | Architecture & Mental Model | Beginner | `.git` directory, working tree, index/staging area, commits, blobs, trees, DAG |
| [02 — Essential Commands](./02-essential-commands/README.md) | Daily Local Workflow | Beginner | `init`, `status`, `add`, `commit`, `log`, `diff`, `show`, `restore`, `reset`, `rm`, `mv` |
| [03 — Branching & Merging](./03-branching-and-merging/README.md) | Non-Linear Development | Intermediate | Branch pointers, `switch`, fast-forward & three-way merges, conflicts, `rebase` |
| [04 — GitHub & Remotes](./04-github-and-remote-repositories/README.md) | Distributed Sync | Intermediate | Remotes, `clone`, `push`, `fetch` vs. `pull`, SSH keys, forks |
| [05 — Collaboration & Open Source](./05-collaboration-and-open-source/README.md) | Team & OSS Workflows | Intermediate | Team models, issues, PRs, code review, branch protection, Conventional Commits |
| [06 — Advanced Git](./06-advanced-git/README.md) | Power Tools & History | Advanced | `stash`, `cherry-pick`, `reflog`, `revert`, `tag`, interactive rebase, `.gitignore`, `bisect` |
| [07 — Disaster Recovery Lab](./07-disaster-recovery-lab/README.md) | Safe Recovery Practice | Intermediate–Advanced | 8 reproducible failure scenarios with isolated setup scripts and recovery guides |
| [08 — Real-World Projects](./08-real-world-projects/README.md) | End-to-End Simulations | All Levels | Personal project, 3-developer team simulation, OSS contribution, release management |

---

## Supporting Resources

- **[Visual Guides](./visual-guides/README.md)** — Mermaid architecture diagrams covering workflows, branching, merge vs. rebase, internals, and disaster recovery decision trees.
- **[Practice Lab](./practice-lab/README.md)** — Tiered hands-on challenges ([Beginner](./practice-lab/beginner/README.md), [Intermediate](./practice-lab/intermediate/README.md), [Advanced](./practice-lab/advanced/README.md)) with separated [Solutions](./practice-lab/solutions/README.md).
- **[Cheat Sheets](./cheat-sheets/README.md)** — Printable-style quick references for [Git Commands](./cheat-sheets/git-commands.md), [GitHub Workflows](./cheat-sheets/github-workflows.md), and [Troubleshooting](./cheat-sheets/troubleshooting.md).
- **[Resources](./resources/README.md)** — [Official Documentation](./resources/official-documentation.md), [Recommended Reading](./resources/recommended-reading.md), and [Glossary](./resources/glossary.md).

---

## Learning Path Diagram

```mermaid
flowchart LR
    M0["00 Getting Started"] --> M1["01 Git Fundamentals"]
    M1 --> M2["02 Essential Commands"]
    M2 --> M3["03 Branching and Merging"]
    M3 --> M4["04 GitHub and Remotes"]
    M4 --> M5["05 Collaboration and OSS"]
    M5 --> M6["06 Advanced Git"]
    M3 --> M7["07 Disaster Recovery Lab"]
    M5 --> M8["08 Real-World Projects"]
    M6 --> M8
```

---

## How to Use This Repository

1. **Read sequentially or jump by need:** Beginners should start at [Module 00](./00-getting-started/README.md). Developers with basic Git experience can jump directly to [Module 03](./03-branching-and-merging/README.md) or [Module 07](./07-disaster-recovery-lab/README.md).
2. **Never practice destructive commands on real work:** Every exercise and lab script runs inside an **isolated temporary directory**. Never run experimental `reset --hard`, `filter-repo`, or force-push exercises inside your actual project directories.
3. **Attempt exercises before checking solutions:** Each module keeps solutions and knowledge-check answer keys in separate files under `exercises/` (or `practice-lab/solutions/`) so you can genuinely test yourself.
4. **Preview locally:** Clone this repository or open it in any Markdown viewer (VS Code, GitHub web UI, Obsidian, or a local Markdown previewer). GitHub natively renders all Mermaid diagrams in this repository.

---

## Lesson Structure

Every major lesson in GitVerse follows a uniform nine-part structure:

1. **Learning Objectives** — Clear outcomes for the lesson.
2. **Prerequisites** — Required prior knowledge.
3. **Conceptual Explanation** — What the feature is, why it exists, and where it is used.
4. **Internal Working** — What Git actually writes and updates inside `.git/`.
5. **Visual Explanation** — Mermaid diagrams illustrating state changes and object relationships.
6. **Command Demonstrations** — Syntax, arguments, reproducible steps, and clearly labeled representative output.
7. **Practical Exercise** — Hands-on challenge with starting conditions, tasks, hints, and a separate solution file.
8. **Troubleshooting** — Common mistakes, error messages, and safe recovery steps.
9. **Knowledge Check** — Conceptual questions, multiple-choice questions, and practical tasks with a separate answer key.

---

## Safety & Conventions

- Representative terminal outputs are explicitly labeled **`Representative Output`** because commit hashes, timestamps, and local paths vary per machine.
- Destructive commands always explain **what changes**, **reversibility**, **impact on Working Tree / Index / History**, and **when NOT to use them**.
- Exercises involving leaked credentials emphasize that **rewriting Git history never revokes a leaked secret—credentials must always be rotated or revoked immediately**.

---

## Contributing & Community

Contributions, technical corrections, clearer diagrams, and new exercises are welcome!

- Read [CONTRIBUTING.md](./CONTRIBUTING.md) before opening a pull request.
- Follow our [CODE_OF_CONDUCT.md](./CODE_OF_CONDUCT.md).
- Report security issues or unsafe script bugs via [SECURITY.md](./SECURITY.md).
- Licensed under the [MIT License](./LICENSE).

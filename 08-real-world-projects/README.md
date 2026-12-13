[← Module 07](../07-disaster-recovery-lab/README.md) | **Module 08: Real-World Projects** | [Visual Guides →](../visual-guides/README.md)

# Module 08 — Real-World Projects

Theory and single-command drills click completely when you apply them across a full project lifecycle. These four end-to-end guided projects simulate real software engineering scenarios—all executable safely inside isolated temporary directories on your local machine.

---

## Guided Projects

| Project | Scenario | Key Skills Practiced |
| :--- | :--- | :--- |
| [01 — Personal Project Workflow](./01-personal-project-workflow/README.md) | Solo developer building and releasing a CLI utility (`v0.1.0` → `v1.0.0`) | `git init`, `.gitignore`, atomic commits, feature branches, README docs, annotated tags |
| [02 — Team Collaboration](./02-team-collaboration/README.md) | Three developers (`Asha`, `Bram`, `Chloe`) collaborating on a shared remote | Shared bare remote, parallel feature branches, PR reviews, merge conflicts, branch protection, integration |
| [03 — Open-Source Simulation](./03-open-source-simulation/README.md) | Contributing a fix to an unfamiliar public project | Discovering docs/guidelines, forking, cloning, issues, feature branch, PR submission, review iteration |
| [04 — Release Management](./04-release-management/README.md) | Shipping `v1.0.0`, stabilizing `release/1.1`, and patching `v1.0.1` hotfix | Semantic Versioning, annotated tags, release branches, release notes, hotfixes, back-merging |

---

## Before Starting Any Project

1. Always work inside a dedicated disposable temporary folder (`mktemp -d` or `$env:TEMP`)—never inside the GitVerse repository itself!
2. Follow each step in sequence and inspect `git status` and `git log --oneline --graph --all` frequently to verify your DAG shape matches the expected final result.

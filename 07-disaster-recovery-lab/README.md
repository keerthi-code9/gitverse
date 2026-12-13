[← Module 06](../06-advanced-git/README.md) | **Module 07: Disaster Recovery Lab** | [Next: Module 08 →](../08-real-world-projects/README.md)

# Module 07 — Disaster Recovery Lab

Every developer eventually hits an "oh no" moment in Git: committing a half-baked file, deleting a file by mistake, hard-resetting a commit, committing onto `main` instead of a feature branch, getting stuck in a nasty merge conflict, pushing a broken commit, or committing an API key.

This lab gives you a **100% safe sandbox** to intentionally create, diagnose, and recover from real-world Git disasters using isolated temporary directories and disposable setup scripts.

> **Golden Safety Rule:** Never practice disaster recovery commands (`reset --hard`, history rewrites, force-push drills) inside your real projects. Always run inside the isolated temporary directories created by the lab scripts (`scripts/`).

---

## Git Disaster Recovery Decision Tree

```mermaid
flowchart TD
    PROB{"What went wrong?"}
    PROB -->|"Uncommitted edit or deleted file"| UNCMT{"Was it ever committed?"}
    UNCMT -->|"Yes (in HEAD)"| REST["git restore <file> (from HEAD)"]
    UNCMT -->|"Staged once, then wiped"| FSCK["Check git fsck --lost-found"]
    PROB -->|"Wrong last commit (unpushed)"| AMEND["git commit --amend OR git reset --soft/--mixed HEAD~1"]
    PROB -->|"Committed on wrong branch (unpushed)"| WBR["Create target branch at HEAD, reset current branch back"]
    PROB -->|"Lost commit after reset/branch -D"| REFL["git reflog -> git switch -c rescue <hash>"]
    PROB -->|"Already pushed broken commit to shared branch"| REV["git revert <hash> (never force-push shared main)"]
    PROB -->|"Exposed secret / API key"| SEC["1. REVOKE & ROTATE SECRET FIRST -> 2. Untrack/rewrite if needed"]
```

---

## Scenarios

| Scenario | Failure Mode | Core Recovery Tool |
| :--- | :--- | :--- |
| [Wrong Commit](./wrong-commit.md) | Typo, forgotten file, or premature local commit | `git commit --amend`, `git reset --soft` |
| [Accidentally Deleted Files](./accidentally-deleted-files.md) | Deleted tracked files on disk or in past commit | `git restore`, `git restore --source=<hash>` |
| [Lost Commit](./lost-commit.md) | Overwrote commits via `reset --hard` or `branch -D` | `git reflog`, `git switch -c` |
| [Wrong Branch](./wrong-branch.md) | Committed feature work directly onto `main` | `git branch` + `git reset --hard` (unpushed) or `cherry-pick` + `revert` (pushed) |
| [Merge Conflict Simulation](./merge-conflict-simulation.md) | Multi-file / same-line collision between two branches | `git ls-files -u`, `zdiff3` markers, `git merge --abort` |
| [Undo Pushed Changes](./undo-pushed-changes.md) | Bad commit or merge already pushed to shared `origin/main` | `git revert`, `git revert -m 1` |
| [Accidentally Exposed Secrets](./accidentally-exposed-secrets.md) | Dummy credential committed and pushed | **Revoke/rotate first**, `git rm --cached`, history purge caveat |

---

## Practice Setup Scripts & Exercises

- **[Lab Setup Scripts](./scripts/README.md)** — Portable Bash (`.sh`) and PowerShell (`.ps1`) scripts that spin up disposable disaster scenarios inside isolated temp folders.
- **[Lab Exercises](./exercises/README.md)** — Eight hands-on recovery challenges (including unwanted uncommitted changes) with separate [Solutions](./exercises/solutions.md) and [Answer Key](./exercises/answers.md).

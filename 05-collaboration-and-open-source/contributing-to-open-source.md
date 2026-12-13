[← Conventional Commits](./conventional-commits.md) | [Module 05](./README.md) | [Next: Module 06 →](../06-advanced-git/README.md)

# Contributing to Open Source

## A. Learning Objectives

After completing this lesson, you will be able to:

- Evaluate an unfamiliar open-source repository before contributing (`README.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, license).
- Find beginner-friendly issues (`good first issue`, `documentation`) and check whether anyone is already working on them.
- Execute the full **Fork → Clone → Upstream → Branch → Commit → Push → PR → Review** cycle smoothly.

---

## B. Prerequisites

- [Module 04 — Forks and Clones](../04-github-and-remote-repositories/forks-and-clones.md)
- [Pull Requests](./pull-requests.md)
- [Code Reviews](./code-reviews.md)

---

## C. Conceptual Explanation

Contributing to open source (OSS) is one of the best ways to build real engineering experience, learn from experienced maintainers, and strengthen your developer portfolio. Yet beginners often feel intimidated because they don't know the unwritten etiquette.

### Before Writing a Single Line of Code

1. **Read `CONTRIBUTING.md` and `CODE_OF_CONDUCT.md`:** Maintainers put setup steps, test commands, commit rules, and PR conventions here. Following them shows immediate respect for reviewers' volunteer time.
2. **Check open Issues & PRs first:** Look for labels like `good first issue`, `help wanted`, or `documentation`. Before starting work on an issue, check if another PR is already open for it, and leave a polite comment asking if you may take it.
3. **Start small and verified:** Typo fixes, broken links, missing test cases, and edge-case bug fixes are genuinely valuable contributions!

### During and After Your PR

- Keep changes strictly scoped to the issue (avoid reformatting unrelated files!).
- Run the project's test suite and linters locally before pushing.
- Fill out the repository's Pull Request template honestly—never tick `[x]` for tests you didn't run.
- Respond politely to review feedback and push updates to the **same branch** until merged.

---

## D. Internal Working

Across an OSS contribution, three repositories interact cleanly:
1. **`upstream` (Maintainer's GitHub repo):** Read-only for you; source of truth for `main`.
2. **`origin` (Your GitHub fork):** Your writable remote copy where feature branches are pushed.
3. **Local clone (Your computer):** Connects to both `origin` and `upstream`.

Because your work lives on a dedicated branch (e.g., `docs/fix-broken-link`) branched from `upstream/main`, you can simultaneously work on multiple unrelated PRs in separate branches without interference.

---

## E. Visual Explanation

```mermaid
flowchart TD
    DISC["1. Read README + CONTRIBUTING + Pick Issue"] --> FORK["2. Fork upstream repo on GitHub"]
    FORK --> CLONE["3. git clone fork + git remote add upstream"]
    CLONE --> BR["4. git switch -c fix/issue-12 upstream/main"]
    BR --> WORK["5. Edit + Run Local Tests + Commit"]
    WORK --> PUSH["6. git push -u origin fix/issue-12"]
    PUSH --> PR["7. Open Pull Request to upstream/main"]
    PR --> REV{"Review Feedback?"}
    REV -->|"Changes requested"| WORK
    REV -->|"Approved"| MERGED["8. Merged + Sync local main + Delete branch"]
```

---

## F. Command Demonstrations

### Complete End-to-End Local Commands Checklist

```bash
# After forking on GitHub:
git clone git@github.com:<your-username>/<repo>.git
cd <repo>
git remote add upstream git@github.com:<org>/<repo>.git

# Always start from fresh upstream/main
git fetch upstream
git switch main
git merge --ff-only upstream/main
git push origin main

# Create focused feature branch
git switch -c fix/42-typo

# ... make edits, run project tests, inspect git diff ...
git add <changed-files>
git commit -m "docs: fix broken CLI flag example in README"
git push -u origin fix/42-typo
# Open PR on GitHub from <your-username>:fix/42-typo -> <org>:main
```

### Common Mistakes

- **Opening an unsolicited huge rewrite PR without discussing first:** Maintainers may reject it if it conflicts with project direction. Always open or comment on an Issue before big changes.
- **Working directly on `main`:** Causes conflicts when syncing `upstream/main` later. Always branch off `upstream/main`!
- **Pinging maintainers impatiently after 2 hours:** Many OSS maintainers volunteer after work/weekends—wait several days politely before a gentle follow-up.

---

## G. Practical Exercise

Complete **Exercise 05.7: Full Offline Open-Source Contribution Simulation** in [Module 05 Exercises](./exercises/README.md#exercise-057-full-offline-open-source-contribution-simulation) (and try [Project 03: Open-Source Simulation](../08-real-world-projects/03-open-source-simulation/README.md) when ready!).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| Your PR shows 25 unrelated commits from last month | Branched off an outdated fork `main` or merged wrong branch | Rebase onto fresh `upstream/main` (`git fetch upstream && git rebase upstream/main`) and `git push --force-with-lease origin <pr-branch>` |
| CI fails on PR due to formatting or link check | Missed local validation check from `CONTRIBUTING.md` | Run the project's test/lint script locally, commit fix, and push to the same branch |

---

## I. Knowledge Check

Verify your answers in [Module 05 Answer Key](./exercises/answers.md#contributing-to-open-source).

1. **Conceptual:** Why is reading `CONTRIBUTING.md` before coding essential in open source?
2. **Multiple Choice:** Why should you **never** make PR commits directly on your fork's `main` branch?
   - A) GitHub deletes `main` forks every night
   - B) It mixes PR changes with `upstream/main`, creating conflicts and messy history when submitting multiple PRs
   - C) Git forbids committing on `main`
   - D) `upstream` ignores PRs from forks
3. **Practical Task:** Read GitVerse's own [CONTRIBUTING.md](../CONTRIBUTING.md) and list three rules contributors must follow here.

---

## References

- [GitHub Docs — Contributing to a project](https://docs.github.com/en/get-started/exploring-projects-on-github/contributing-to-a-project)

[← GitHub Issues](./github-issues.md) | [Module 05](./README.md) | [Next: Code Reviews →](./code-reviews.md)

# Pull Requests

## A. Learning Objectives

After completing this lesson, you will be able to:

- Explain what a **Pull Request (PR)** is and why teams review changes before merging.
- Write clear PR descriptions (what changed, why, how tested, linked issues).
- Distinguish GitHub's three PR merge strategies: **Create a merge commit**, **Squash and merge**, and **Rebase and merge**.
- Update an open Pull Request cleanly after receiving reviewer feedback.

---

## B. Prerequisites

- [GitHub Issues](./github-issues.md)
- [Module 03 — Merging Branches](../03-branching-and-merging/merging-branches.md)

---

## C. Conceptual Explanation

### What Is a Pull Request?

A **Pull Request (PR)** is a formal proposal on GitHub asking maintainers to pull commits from your branch (the **head/compare branch**, e.g., `feat/search` on your branch or fork) into a target branch (the **base branch**, e.g., `main`).

A PR gives your team a dedicated place to:
- View the exact combined diff across all commits on your branch.
- Run automated CI checks (tests, linters, link checkers) before merging.
- Discuss specific lines of code and request improvements.

### Draft Pull Requests

If you want early architectural feedback or CI test results while your branch is still work-in-progress, open a **Draft Pull Request**—GitHub disables the merge button until you mark it **Ready for review**.

### Three GitHub Merge Strategies

| Strategy | What Happens to Commits on `main` | When to Use |
| :--- | :--- | :--- |
| **Create a merge commit** (`--no-ff`) | Keeps all feature commits intact and adds a 2-parent merge commit on `main` | When individual commits on the PR are meaningful and you want exact branch provenance |
| **Squash and merge** | Combines all PR commits into **one single clean commit** on `main` | When a PR has noisy `"WIP"` / `"fix typo"` commits and the team prefers one commit per PR |
| **Rebase and merge** | Replays every PR commit linearly onto `main` without a merge commit | When the PR has clean atomic commits and the team enforces strictly linear history |

---

## D. Internal Working

A Pull Request is a **GitHub platform wrapper** around a branch comparison (`base...head`):
- Whenever you push a new commit to the PR's head branch (`git push origin feat/search`), GitHub automatically updates the PR diff and re-runs CI workflows!
- If you rebase your private PR branch locally and push with `--force-with-lease`, GitHub updates the PR diff to reflect the rebased commits.

---

## E. Visual Explanation

```mermaid
flowchart LR
    DEV["Developer pushes feat/search"] --> PR["Open Pull Request (feat/search -> main)"]
    PR --> CI["CI Tests Run"]
    PR --> REV["Peer Code Review"]
    REV -->|"Changes requested"| FIX["Push follow-up commit to feat/search"]
    FIX --> PR
    CI -->|"Checks green + Approved"| MERGE{"Merge Strategy"}
    MERGE -->|"Merge commit"| M1["2-parent merge on main"]
    MERGE -->|"Squash and merge"| M2["Single squashed commit on main"]
    MERGE -->|"Rebase and merge"| M3["Linear commits replayed on main"]
```

---

## F. Command Demonstrations

### Updating an Open PR After Review Feedback (Disposable Bare-Repo Simulation)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main origin.git
git clone origin.git dev
cd dev
printf 'def add(a, b): return a + b\n' > calc.py
git add calc.py && git commit -m "Initial calc"
git push -u origin main

# Open PR branch
git switch -c feat/sub
printf 'def sub(a, b): return a - b\n' >> calc.py
git add calc.py && git commit -m "feat: add sub function"
git push -u origin feat/sub

# Reviewer asks for docstring -> add follow-up commit and push to SAME branch!
printf 'def sub(a, b):\n    """Subtract b from a."""\n    return a - b\n' > calc.py
# (preserving add too in real edit)
git add calc.py && git commit -m "docs: add docstring to sub per review"
git push
git log --oneline -3
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
To /tmp/tmp.A1b2C3/origin.git
   1a2b3c4..7f8e9d0  feat/sub -> feat/sub
```

### What Changed

Pushing the new commit to `feat/sub` automatically updates the open Pull Request—you never close and reopen a new PR just to add review fixes!

### Common Mistakes

- **Closing a PR and opening a brand-new PR to address review comments:** Loses the entire review conversation! Simply push new commits to the *same* branch.
- **Putting unrelated changes in one PR ("drive-by refactors"):** Makes PRs hard to review and revert. Keep each PR focused on one issue or feature.

---

## G. Practical Exercise

Complete **Exercise 05.3: Simulate a PR Update & Compare Squash vs. Merge Commit** in [Module 05 Exercises](./exercises/README.md#exercise-053-simulate-a-pr-update--compare-squash-vs-merge-commit).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| GitHub says `"This branch has conflicts that must be resolved"` | `main` moved forward touching the same lines as your PR branch | Locally `git fetch origin && git merge origin/main` (or `rebase origin/main`), resolve conflicts, and push to your PR branch |
| PR accidentally includes commits from another feature | Branched off `feat/a` instead of `main` | Always branch from updated `main`, or `git rebase --onto main feat/a feat/b` |

---

## I. Knowledge Check

Verify your answers in [Module 05 Answer Key](./exercises/answers.md#pull-requests).

1. **Conceptual:** Why shouldn't you close your Pull Request and open a new one when a reviewer requests changes?
2. **Multiple Choice:** Which GitHub merge option collapses 8 messy `"WIP"` commits in a PR into **one single commit** on `main`?
   - A) Create a merge commit
   - B) Squash and merge
   - C) Rebase and merge
   - D) Fast-forward push
3. **Practical Task:** Inspect GitVerse's [`.github/pull_request_template.md`](../.github/pull_request_template.md) and explain what checklist items it enforces.

---

## References

- [GitHub Docs — About pull requests](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests/about-pull-requests)
- [GitHub Docs — About pull request merges](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/incorporating-changes-from-a-pull-request/about-pull-request-merges)

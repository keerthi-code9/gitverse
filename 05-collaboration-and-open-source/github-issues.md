[← Team Workflows](./team-workflows.md) | [Module 05](./README.md) | [Next: Pull Requests →](./pull-requests.md)

# GitHub Issues

## A. Learning Objectives

After completing this lesson, you will be able to:

- Use **GitHub Issues** to report bugs, propose features, and track project tasks clearly.
- Write reproducible bug reports (environment, steps to reproduce, expected vs. actual behavior).
- Use **labels**, **assignees**, **milestones**, and **closing keywords** (`Fixes #12`, `Closes #12`) to connect Issues directly to Pull Requests.

---

## B. Prerequisites

- [Module 00 — Git vs. GitHub](../00-getting-started/03-git-vs-github.md)

---

## C. Conceptual Explanation

### What Are GitHub Issues?

**GitHub Issues** are the discussion and task-tracking system attached to a GitHub repository. Before writing code for a bug fix or new feature in a team or open-source project, teams track the *what* and *why* in an Issue so:
1. Two contributors don't accidentally build the exact same fix simultaneously.
2. Maintainers can agree on scope *before* you invest hours coding.
3. Future developers can trace *why* a commit exists by clicking back to the linked Issue.

### Anatomy of a Great Bug Report

- **Clear title:** Specific symptom (e.g., `Parser crashes on empty CSV input` instead of `Bug in parser`).
- **Environment:** OS, runtime/Git version, library version.
- **Steps to Reproduce:** Minimal commands or input file triggering the issue.
- **Expected vs. Actual Behavior:** What should happen vs. the exact error message/output.

### Linking Issues to Pull Requests

In a Pull Request description (or commit message), using a GitHub closing keyword—such as `Closes #42`, `Fixes #42`, or `Resolves #42`—automatically links the PR to Issue `#42` and **closes Issue `#42` the moment the PR merges into the default branch**.

---

## D. Internal Working

GitHub Issues live inside GitHub's platform database (not inside `.git/objects/`). However, GitHub parses commit messages and PR descriptions when PRs merge into the repository's default branch (`main`):
- Reference `#42` creates a clickable cross-reference timeline event on Issue `#42`.
- Closing keyword `Fixes #42` (or `Closes org/repo#42` across repos) registers a `Closing` link on the PR sidebar and transitions Issue `#42` from `Open` to `Closed` upon merge to the default branch.

---

## E. Visual Explanation

```mermaid
flowchart LR
    ISS["Issue #42 Opened (Bug Report + Reproduction)"] -->|"Assigned / Discussed"| BR["Developer creates branch fix/42-empty-csv"]
    BR -->|"Commits + Push"| PR["Pull Request Opened (Description includes: Fixes #42)"]
    PR -->|"Merged to main"| AUTO["GitHub automatically closes Issue #42"]
```

---

## F. Command Demonstrations

While Issues are created in the GitHub UI (or via the GitHub CLI `gh issue create`), your **Git commit messages** connect directly to them:

```bash
git commit -m "fix(parser): handle empty CSV input without IndexError

Guards against zero-row files before reading header columns.

Fixes #42"
```

**Representative Output (Commit History):**

```text
commit 4f9a1c2 (HEAD -> fix/42-empty-csv)
    fix(parser): handle empty CSV input without IndexError

    Guards against zero-row files before reading header columns.

    Fixes #42
```

### Related GitHub Features

- **Issue Templates** (`.github/ISSUE_TEMPLATE/`): Structured forms (like the ones in this repository's `.github/ISSUE_TEMPLATE/` folder!) ensuring reporters include required reproduction details.
- **Labels:** Standard tags such as `bug`, `enhancement`, `documentation`, `good first issue`, `help wanted`.

### Common Mistakes

- **Writing `Fixes #42` inside a PR that doesn't actually fix all of `#42`:** Closes the issue prematurely on merge. Use `Relates to #42` or `Part of #42` for partial PRs!
- **Opening an Issue with "It doesn't work, please help":** Gives maintainers zero reproduction info.

---

## G. Practical Exercise

Complete **Exercise 05.2: Draft a Reproducible Issue & Linked Commit Message** in [Module 05 Exercises](./exercises/README.md#exercise-052-draft-a-reproducible-issue--linked-commit-message).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| PR merged, but Issue `#42` did not close automatically | PR merged into a non-default branch (e.g., `develop`), or used `See #42` instead of a closing keyword | Close manually or use `Fixes #42` targeting the default branch |

---

## I. Knowledge Check

Verify your answers in [Module 05 Answer Key](./exercises/answers.md#github-issues).

1. **Conceptual:** Why should you check existing open/closed Issues and discuss a new feature in an Issue before opening a large Pull Request?
2. **Multiple Choice:** Which phrase in a PR description automatically closes Issue `#18` when the PR merges into the default branch (`main`)?
   - A) `Issue #18`
   - B) `Fixes #18`
   - C) `Mentions #18`
   - D) `Tag #18`
3. **Practical Task:** Inspect one of GitVerse's own issue templates in `.github/ISSUE_TEMPLATE/` and list three fields it requests.

---

## References

- [GitHub Docs — Linking a pull request to an issue](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/linking-a-pull-request-to-an-issue)

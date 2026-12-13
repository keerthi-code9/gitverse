[← Code Reviews](./code-reviews.md) | [Module 05](./README.md) | [Next: Conventional Commits →](./conventional-commits.md)

# Branch Protection

## A. Learning Objectives

After completing this lesson, you will be able to:

- Explain why shared branches like `main` need server-side **Branch Protection rules / Rulesets**.
- Configure essential safeguards: requiring Pull Requests, required approvals, required CI status checks, blocking force-pushes, and blocking branch deletion.
- Define a **`CODEOWNERS`** file to automatically route reviews to domain owners.

---

## B. Prerequisites

- [Code Reviews](./code-reviews.md)

---

## C. Conceptual Explanation

### Why Branch Protection Matters

Even senior engineers accidentally run commands in the wrong terminal window—like pushing directly to `main`, forgetting to run tests, or force-pushing onto a shared branch.

**Branch Protection Rules** (and newer GitHub **Repository Rulesets**) enforce guardrails on the server so nobody—sometimes not even repository admins—can bypass team quality gates on `main` or `release/*`.

### Key Protection Controls

1. **Require a Pull Request before merging:** Blocks direct `git push origin main`.
2. **Require approvals (e.g., 1 or 2 reviewers):** Ensures peer eyes verify every change.
3. **Dismiss stale pull request approvals when new commits are pushed:** Prevents sneaking unreviewed edits in after approval.
4. **Require status checks to pass before merging:** Blocks merging if CI unit tests or linters fail.
5. **Require conversation resolution:** Ensures every review comment is addressed or resolved.
6. **Block force pushes & branch deletions:** Prevents rewriting or erasing `main`'s history.

---

## D. Internal Working

Git itself has no built-in knowledge of GitHub reviews or CI statuses—branch protection lives in GitHub's **pre-receive hook / policy engine** on the server:
- When a `git push` reaches GitHub targeting `refs/heads/main`, GitHub checks the repository's ruleset.
- If direct pushes are disallowed or force-push is rejected, GitHub aborts the ref update on the server and sends back a `remote: error: GH006: Protected branch update failed` message before `refs/heads/main` moves.
- Meanwhile, a `.github/CODEOWNERS` file inside the repository maps path patterns (e.g., `/docs/ @docs-team`, `*.py @backend-leads`) so GitHub automatically requests review from matching owners when a PR touches those paths.

---

## E. Visual Explanation

```mermaid
flowchart TD
    PUSH["Attempt to update main"] --> WAY{"Direct git push or Pull Request?"}
    WAY -->|"Direct git push / force-push"| DENY["REJECTED by Branch Protection (GH006)"]
    WAY -->|"Pull Request"| GATES["Check Rules: Required Approvals + CODEOWNERS + CI Checks + Up-to-date"]
    GATES -->|"Any gate missing"| WAIT["Merge button blocked"]
    GATES -->|"All gates satisfied"| ALLOW["PR Merge Allowed"]
```

---

## F. Command Demonstrations

### Example `.github/CODEOWNERS` Syntax

```text
# Default owners for everything in the repo
* @org/core-maintainers

# Documentation & security files require specific team review
/docs/ @org/docs-team
SECURITY.md @org/security-team
```

### Local Pre-Push Mindset (Testing Before Pushing)

Before pushing a PR branch to a protected repository, run local checks so CI doesn't fail on obvious errors:

```bash
# Example: check repository links and status before pushing
git status
python .github/scripts/validate_repo.py
```

**Representative Output (If someone attempts a direct push to protected `main`):**

```text
remote: error: GH006: Protected branch update failed for refs/heads/main.
remote: error: Changes must be made through a pull request.
! [remote rejected] main -> main (protected branch hook declined)
```

### Common Mistakes

- **Forgetting to check "Include administrators" (or Ruleset bypass lists) in production repos:** Leads admins to accidentally bypass CI checks during late-night fixes.
- **Requiring exact status check names that don't run on docs-only PRs:** Can deadlock merging unless workflows emit consistent check statuses or rules account for path filters.

---

## G. Practical Exercise

Complete **Exercise 05.5: Design a Branch Protection Policy & `CODEOWNERS` File** in [Module 05 Exercises](./exercises/README.md#exercise-055-design-a-branch-protection-policy--codeowners-file).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `GH006: Protected branch update failed` when pushing to `main` | Direct pushes to `main` are blocked by protection rules | Create a feature branch (`git switch -c feat/my-change`), push that branch, and open a Pull Request |
| PR merge blocked by "Expected — Waiting for status to be reported" | Required CI check didn't trigger (e.g., skipped by path filter or renamed workflow job) | Inspect `.github/workflows/` job name and branch protection check list |

---

## I. Knowledge Check

Verify your answers in [Module 05 Answer Key](./exercises/answers.md#branch-protection).

1. **Conceptual:** Why is blocking force-pushes on `main` critical even in a small trusted team?
2. **Multiple Choice:** What does `.github/CODEOWNERS` automate?
   - A) Encrypts files inside `.git/objects/`
   - B) Automatically assigns/requests PR reviews from designated owners for matching file paths
   - C) Deletes stale local branches
   - D) Generates SSH keys
3. **Practical Task:** Draft a `CODEOWNERS` snippet mapping `/security/` to a security team and `*.md` to a docs team.

---

## References

- [GitHub Docs — About protected branches](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches)
- [GitHub Docs — About code owners](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-code-owners)

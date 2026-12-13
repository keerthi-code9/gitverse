[← Pull Requests](./pull-requests.md) | [Module 05](./README.md) | [Next: Branch Protection →](./branch-protection.md)

# Code Reviews

## A. Learning Objectives

After completing this lesson, you will be able to:

- Prepare a Pull Request that is pleasant and fast for teammates to review (self-review first!).
- Conduct thorough, respectful, and actionable code reviews.
- Distinguish blocking defects from optional nitpicks (`nit:`).
- Use GitHub's three review verdicts (`Comment`, `Approve`, `Request changes`) responsibly.

---

## B. Prerequisites

- [Pull Requests](./pull-requests.md)

---

## C. Conceptual Explanation

### Why Code Reviews Exist

Code review is not about gatekeeping or nitpicking formatting—it is a collaborative engineering practice that:
1. Catches subtle bugs, edge cases, and security gaps before production.
2. Spreads architectural knowledge across the team (no single "bus factor" owner).
3. Keeps code readable and maintainable for future engineers.

### Author Checklist (Before Requesting Review)

1. **Self-review your diff first** (`git diff main...HEAD` or on GitHub's Files Changed tab).
2. **Keep PRs small and focused** (200–400 changed lines is far easier to review thoroughly than 3,000 lines).
3. **Explain the *why* in the PR description** and verify tests/linters pass.

### Reviewer Guidelines (Kind, Specific, Actionable)

- **Critique the code, never the person:** Write *"Could we extract this loop to avoid O(n²)?"* instead of *"Why did you write this so inefficiently?"*.
- **Label severity clearly:** Prefix minor style preferences with `nit:` or `optional:` so authors know what actually blocks approval.
- **Explain *why*:** Share reasoning or documentation links rather than unexplained commands.
- **Recognize good work:** Point out clean tests, clever simplifications, or helpful docstrings!

---

## D. Internal Working

GitHub stores review threads anchored to specific file paths and line ranges (commit blob hunks). When the author pushes follow-up commits addressing a thread, GitHub marks outdated hunks automatically while preserving conversation history for auditability.

GitHub provides three review submission options:
- **Comment:** General feedback without explicit approval or block.
- **Approve:** Signals the PR meets standards and is ready to merge (satisfies required-approval branch rules).
- **Request changes:** Explicitly blocks merging (when branch protection requires resolved conversations/approvals) until addressed and re-approved.

---

## E. Visual Explanation

```mermaid
flowchart TD
    SELF["Author self-reviews diff & runs tests"] --> REQ["Request review from teammate / CODEOWNERS"]
    REQ --> REV["Reviewer inspects logic, edge cases, tests, clarity"]
    REV --> VERDICT{"Review Verdict"}
    VERDICT -->|"Approve"| MERGE["Ready to merge!"]
    VERDICT -->|"Request changes"| FIX["Author pushes fixes + replies to threads"]
    FIX --> REV
```

---

## F. Command Demonstrations

Reviewing a teammate's PR locally before approving lets you run tests and inspect full context:

```bash
# Fetch a remote PR branch locally (standard GitHub refspec or gh CLI)
git fetch origin
git diff main...origin/feat/search --stat
git diff main...origin/feat/search
```

Notice the **three-dot diff** (`main...origin/feat/search`): it shows **only** what `feat/search` introduced since branching off `main`, ignoring unrelated commits merged into `main` afterward!

**Representative Output (`--stat`):**

```text
 src/search.py       | 42 ++++++++++++++++++++++++++++++++++++++++--
 tests/test_search.py| 28 ++++++++++++++++++++++++++++
 2 files changed, 68 insertions(+), 2 deletions(-)
```

### Common Mistakes

- **Rubber-stamping huge PRs with `"LGTM"` in 10 seconds:** Misses real bugs. Ask the author to split oversized PRs if needed.
- **Blocking a PR over subjective formatting tabs/spaces:** Use automated formatters (Prettier, Ruff, Black) in CI so humans focus on logic and design.

---

## G. Practical Exercise

Complete **Exercise 05.4: Perform a Structured Self-Review and Draft Constructive Review Comments** in [Module 05 Exercises](./exercises/README.md#exercise-054-perform-a-structured-self-review-and-draft-constructive-review-comments).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `git diff main..feat` shows dozens of unrelated files someone else merged to `main` | Used two dots (`..`) instead of three dots (`...`) | Use three dots `git diff main...feat` to compare from the common merge base |

---

## I. Knowledge Check

Verify your answers in [Module 05 Answer Key](./exercises/answers.md#code-reviews).

1. **Conceptual:** Why is `git diff main...feat` (three dots) usually better than `git diff main..feat` (two dots) when reviewing a feature branch?
2. **Multiple Choice:** Why should a reviewer mark minor stylistic suggestions with `nit:`?
   - A) It deletes the line automatically
   - B) It signals the comment is optional and does not need to block merging
   - C) It triggers GitHub Actions
   - D) It rejects the Pull Request permanently
3. **Practical Task:** Practice inspecting `git diff main...feat` in a disposable repo where `main` moved ahead after `feat` branched off.

---

## References

- [GitHub Docs — Reviewing proposed changes in a pull request](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/reviewing-changes-in-pull-requests/reviewing-proposed-changes-in-a-pull-request)

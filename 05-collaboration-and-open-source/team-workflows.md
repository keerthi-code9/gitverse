[Module 05](./README.md) | [Next: GitHub Issues →](./github-issues.md)

# Team Workflows

## A. Learning Objectives

After completing this lesson, you will be able to:

- Compare six major team workflows: **Feature Branch**, **GitHub Flow**, **Git Flow**, **Trunk-Based Development**, **Forking**, and **Pull Request** workflows.
- Explain the trade-offs of each model (release cadence, branch complexity, CI requirements).
- Recommend the right branching strategy for a startup web app, a versioned library, or a public open-source project.

---

## B. Prerequisites

- [Module 03 — Merging Branches](../03-branching-and-merging/merging-branches.md)
- [Module 04 — Forks and Clones](../04-github-and-remote-repositories/forks-and-clones.md)

---

## C. Conceptual Explanation

Git lets you create any branching topology you want—which means a team must agree on a shared **workflow** so everyone knows where new work starts, how it gets reviewed, and what branch represents production.

### Six Industry Workflows Compared

| Workflow | Core Idea | Appropriate When | Trade-Offs |
| :--- | :--- | :--- | :--- |
| **Feature Branch Workflow** | Every feature/fix lives on its own branch off `main`, merged back via PR/MR | Almost all teams moving beyond solo commits | Simple; requires discipline to keep branches short-lived |
| **GitHub Flow** | `main` is **always deployable**; short-lived branches off `main` → PR + CI + review → merge & deploy | Web apps, SaaS, APIs with continuous deployment | Clean & fast; assumes automated tests exist before merge |
| **Git Flow** | Two long-lived branches (`main` + `develop`) plus `feature/*`, `release/*`, `hotfix/*` | Software with scheduled, multi-version releases (desktop apps, mobile binaries, enterprise SDKs) | Structured release isolation; high overhead & merge friction for continuous web apps |
| **Trunk-Based Development (TBD)** | Everyone integrates small commits into `main` (the "trunk") at least daily—directly or via tiny <1-day PRs—using feature flags | High-velocity teams with strong CI/CD and feature toggles | Minimizes merge conflicts; requires mature automated testing and feature flags |
| **Forking Workflow** | Contributors do **not** push to the central repo; they push to personal forks and submit PRs upstream | Public open-source projects or inner-source across untrusted boundaries | Scales to thousands of external contributors securely; extra `upstream` sync step |
| **Pull Request Workflow** | Code enters protected branches *only* via peer-reviewed PRs + automated checks (paired with Feature, GitHub Flow, or Forking) | Nearly every professional & OSS codebase | Higher code quality & shared knowledge; slower if reviews stall |

---

## D. Internal Working

At the Git mechanics level, workflows are simply **naming and merge policies** enforced by convention and server-side branch protection:
- **GitHub Flow** enforces that `refs/heads/main` always passes CI and moves via PR merges.
- **Git Flow** maintains `refs/heads/main` (tagged production releases) alongside `refs/heads/develop` (integration branch), merging `release/*` into *both* `main` and `develop`.
- **Trunk-Based Development** keeps branch lifetimes under 24 hours so `merge-base` never drifts far from `main`, eliminating massive multi-file merge conflicts.

---

## E. Visual Explanation

### GitHub Flow vs. Git Flow

```mermaid
flowchart LR
    subgraph GHF["GitHub Flow (Continuous Deployment)"]
        M1["main (always deployable)"] -->|"Branch"| F1["feat/checkout"]
        F1 -->|"PR + CI + Review"| M2["Merge to main & deploy"]
    end

    subgraph GF["Git Flow (Versioned Releases)"]
        DEV["develop"] -->|"Branch"| FEAT["feature/x"]
        FEAT -->|"Merge"| DEV
        DEV -->|"Branch"| REL["release/1.2"]
        REL -->|"Merge + Tag v1.2.0"| MAIN["main"]
        REL -->|"Back-merge"| DEV
    end
```

---

## F. Command Demonstrations

### Simulating GitHub Flow Locally (Disposable Bare Remote)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main origin.git
git clone origin.git dev
cd dev
printf 'v1\n' > app.py && git add app.py && git commit -m "Initial deployable main"
git push -u origin main

# 1. Start short-lived feature branch from latest main
git switch -c feat/healthcheck main
printf 'def health(): return "ok"\n' >> app.py
git add app.py && git commit -m "Add /health endpoint"

# 2. Push feature branch for PR + CI review
git push -u origin feat/healthcheck

# 3. Simulate PR approval & merge back into main + delete feature branch
git switch main
git merge --no-ff feat/healthcheck -m "Merge PR #1: Add /health endpoint"
git push origin main
git branch -d feat/healthcheck
git push origin --delete feat/healthcheck
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
Switched to a new branch 'feat/healthcheck'
To /tmp/tmp.A1b2C3/origin.git
 * [new branch]      feat/healthcheck -> feat/healthcheck
Merge made by the 'ort' strategy.
Deleted branch feat/healthcheck (was ...).
 - [deleted]         feat/healthcheck
```

### Common Mistakes

- **Adopting Git Flow for a small 3-person web app:** Maintaining `develop`, `release/*`, and back-merges slows small web teams down needlessly—prefer **GitHub Flow** instead.
- **Long-lived feature branches ("dark branches" open for 3 weeks):** Drift far from `main` and cause painful mega-conflicts. Keep branches small and focused!

---

## G. Practical Exercise

Complete **Exercise 05.1: Choose the Right Team Workflow** in [Module 05 Exercises](./exercises/README.md#exercise-051-choose-the-right-team-workflow).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| Massive merge conflicts every Friday when integrating features | Feature branches live too long without syncing with `main` | Slice work into smaller PRs (1–2 days max) or use feature flags (Trunk-Based Development) |
| Confusion over whether production runs `main` or `develop` | Unclear team branching agreement | Document the chosen workflow in `CONTRIBUTING.md` |

---

## I. Knowledge Check

Verify your answers in [Module 05 Answer Key](./exercises/answers.md#team-workflows).

1. **Conceptual:** Why is **GitHub Flow** usually a better fit than **Git Flow** for a SaaS web application deployed multiple times per day?
2. **Multiple Choice:** Which workflow relies on **short-lived branches (< 1 day) or direct commits to `main`** paired with feature flags and automated CI?
   - A) Git Flow
   - B) Trunk-Based Development
   - C) Forking-Only Workflow
   - D) Manual Snapshot Workflow
3. **Practical Task:** Practice a complete GitHub Flow cycle (`switch -c` → commit → push → merge `--no-ff` → delete local & remote branch) inside a disposable bare-remote repo.

---

## References

- [GitHub Docs — GitHub flow](https://docs.github.com/en/get-started/using-github/github-flow)

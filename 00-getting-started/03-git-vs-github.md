[← 02 — What Is Git?](./02-what-is-git.md) | [Module 00](./README.md) | [Next: 04 — Installing Git →](./04-installing-git.md)

# 03 — Git vs. GitHub

## A. Learning Objectives

After completing this lesson, you will be able to:

- Clearly distinguish between **Git** (version control software) and **GitHub** (a web-based collaboration and hosting platform).
- List features that belong exclusively to Git vs. features provided by GitHub.
- Identify alternative Git hosting platforms (GitLab, Bitbucket, Codeberg, self-hosted Gitea).
- Explain how your local Git workflow connects to a remote GitHub repository.

---

## B. Prerequisites

- [02 — What Is Git?](./02-what-is-git.md)

---

## C. Conceptual Explanation

Beginners frequently treat "Git" and "GitHub" as synonyms. They are not the same thing:

- **Git** is a command-line version control engine installed on your computer. It tracks snapshots, branches, and commits locally—even with Wi-Fi turned off.
- **GitHub** is an online hosting and collaboration platform built around Git repositories. It stores a remote copy of your Git repository and adds social, project-management, security, and automation tools on top.

A helpful analogy: **Git is to GitHub what HTML is to a web hosting service** (or what email software is to Gmail). You can use Git without GitHub, and you can host Git repositories on other platforms such as **GitLab**, **Bitbucket**, **Codeberg**, or your own company server.

### Feature Comparison

| Capability | Provided by Git (Local Tool) | Provided by GitHub (Cloud Platform) |
| :--- | :---: | :---: |
| Track file history & commits | Yes | Stores pushed history |
| Create & merge branches | Yes | Web UI visualization & merge buttons |
| Work offline | Yes | No (cloud service) |
| Pull Requests & code review UI | No (Git has email patches / `request-pull`) | Yes |
| Issue tracking & Project boards | No | Yes |
| Branch protection rules & required reviewers | No (local hooks only) | Yes |
| GitHub Actions (CI/CD automation) | No | Yes |
| Forking repositories with one click | No | Yes |

### Real-World Usage

In professional teams, developers write code, commit changes, and switch branches using **Git** locally, then synchronize their branches with **GitHub** to open Pull Requests, trigger automated tests, and request teammate reviews.

---

## D. Internal Working

Git itself has **no concept of GitHub accounts, Pull Requests, or Issues**. Instead, Git knows how to talk to another copy of a repository over transport protocols (**SSH** or **HTTPS**) using a small set of synchronization commands (`git clone`, `git fetch`, `git pull`, `git push`).

When you push a branch to `https://github.com/username/project.git`:

1. Git packages the missing commit, tree, and blob objects into a compressed **packfile**.
2. Git transmits that packfile to GitHub's Git server over HTTPS or SSH.
3. GitHub updates the branch reference on its server and then triggers platform features (such as updating an open Pull Request or running a GitHub Actions workflow).

---

## E. Visual Explanation

### Boundary Between Local Git and GitHub Platform

```mermaid
flowchart LR
    subgraph Local["Your Computer (Git Engine)"]
        WD["Working Directory"]
        SA["Staging Area (Index)"]
        LR["Local Repository (.git)"]
        WD --> SA --> LR
    end

    subgraph Cloud["GitHub Platform (Remote Host + Collaboration)"]
        RR["Remote Git Repository"]
        PR["Pull Requests & Code Review"]
        IS["Issues & Discussions"]
        CI["GitHub Actions (CI/CD)"]
        RR --- PR
        RR --- IS
        RR --- CI
    end

    LR -->|"git push"| RR
    RR -->|"git fetch / git pull"| LR
```

---

## F. Command Demonstrations

Git tracks where remote repositories live using named URLs called **remotes** (covered in detail in [Module 04](../04-github-and-remote-repositories/README.md)). Let's see how you inspect Git's view of a remote without touching GitHub yet.

### Syntax

```bash
git remote -v
```

- `remote`: Manages the list of tracked remote repository aliases (most commonly `origin`).
- `-v` (`--verbose`): Displays the fetch and push URLs for each remote.

### Reproducible Example

Inside any cloned repository (for example, after cloning a project from GitHub):

```bash
git remote -v
```

**Representative Output:**

```text
origin  https://github.com/octocat/Spoon-Knife.git (fetch)
origin  https://github.com/octocat/Spoon-Knife.git (push)
```

If you run `git remote -v` inside a brand-new local repository created with `git init`, it outputs nothing—proving that a Git repository works fine locally without any GitHub remote attached.

### What Changed

Read-only inspection; no files or Git references changed.

### Related Commands

- `git clone <url>`: Downloads a remote repository and automatically registers `origin`.
- `git push` / `git pull`: Sends or retrieves commits between local Git and a remote host.

### Common Mistakes

- **Assuming `git commit` uploads code to GitHub:** `git commit` only saves to your **local** `.git` database. You must run `git push` to upload commits to GitHub.
- **Assuming GitHub is the only way to use Git:** You can use Git purely on your laptop or push to GitLab, Bitbucket, Codeberg, or a local bare repository.

---

## G. Practical Exercise

Complete **Exercise 00.3: Classify Git vs. GitHub Features** in the [Module 00 Exercises](./exercises/README.md#exercise-003-classify-git-vs-github-features).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| "I committed my code, why isn't it showing on GitHub?" | `git commit` only updates your local repository | Configure a remote if needed and run `git push` |
| `fatal: not a git repository` when running `git remote -v` | Current terminal directory is not inside a Git repository | `cd` into a repository folder or initialize one first |

---

## I. Knowledge Check

Verify your answers in the [Module 00 Answer Key](./exercises/answers.md#lesson-03--git-vs-github).

1. **Conceptual:** Explain the difference between Git and GitHub to a classmate who has never coded before.
2. **Multiple Choice:** Which feature is provided by **GitHub** (the platform) rather than **Git** (the version control engine)?
   - A) Staging modified files
   - B) Creating a commit snapshot
   - C) Opening a web-based Pull Request with reviewer approvals
   - D) Inspecting local commit history with `git log`
3. **Multiple Choice:** Can you track a coding project with Git if you have no internet connection and no GitHub account?
   - A) No, Git requires an active GitHub account to initialize a repo
   - B) Yes, Git operates locally and only needs a remote host when sharing or backing up online
   - C) Only if you pay for a GitHub Enterprise license
   - D) Only for plain text files, not source code
4. **Practical Task:** List two Git hosting platforms besides GitHub.

---

## References

- [GitHub Docs — What is GitHub?](https://docs.github.com/en/get-started/start-your-journey/what-is-github)
- [Git Documentation — `git-remote`](https://git-scm.com/docs/git-remote)

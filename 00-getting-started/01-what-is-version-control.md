[Module 00](./README.md) | [Next: 02 — What Is Git? →](./02-what-is-git.md)

# 01 — What Is Version Control?

## A. Learning Objectives

After completing this lesson, you will be able to:

- Define a Version Control System (VCS) and explain the problems it solves in software development.
- Compare manual folder-copying backups against structured version control.
- Contrast Local VCS, Centralized VCS (CVCS), and Distributed VCS (DVCS) architectures.
- Identify why modern engineering teams rely on distributed version control.

---

## B. Prerequisites

- None. This is the first lesson in GitVerse.

---

## C. Conceptual Explanation

### What Is Version Control?

A **Version Control System (VCS)** is software that records changes to files over time so that you can recall specific versions later, inspect who changed what and why, and coordinate edits across multiple contributors without overwriting each other's work.

### Why It Exists and What Problem It Solves

Anyone who has worked on a report, design, or coding project without version control has probably created files named like:

- `assignment.py`
- `assignment_v2.py`
- `assignment_working.py`
- `assignment_FINAL_fixed.py`

This ad-hoc approach breaks down quickly:

1. **No context:** A filename tells you nothing about *what* changed inside the file or *why*.
2. **High risk of accidental overwrites:** Two teammates editing `assignment_FINAL_fixed.py` simultaneously will clobber each other's changes when copying files back and forth.
3. **Painful rollback:** If a bug appears three edits later, finding the exact line that broke things requires manual line-by-line comparison.
4. **Wasted storage:** Duplicating an entire project folder for every checkpoint wastes space and creates clutter.

### Real-World Usage

Version control is used not only for application source code, but also for documentation (like GitVerse itself), infrastructure configuration, research scripts, technical books, and website content.

### Evolution of Version Control Architectures

| Architecture | How It Works | Strengths | Limitations |
| :--- | :--- | :--- | :--- |
| **Local VCS** | Tracks file changes in a database on your single computer | Simple; works offline | Zero collaboration; single-disk failure loses history |
| **Centralized VCS (CVCS)** (e.g., Subversion, Perforce) | One central server holds the entire versioned history; developers check out working files | Clear single source of truth; fine-grained access control | Requires network access for history/commits; central server is a single point of failure |
| **Distributed VCS (DVCS)** (e.g., Git, Mercurial) | Every developer clones the **complete repository**, including its full history | Fast local operations; works offline; resilient backups; flexible branching and collaboration | Slightly steeper mental model at first; huge binary files need extra tooling |

---

## D. Internal Working

Under the hood, a VCS stores two essential things for every recorded checkpoint:

1. **Content state** — Either the differences (*deltas*) between file versions or full immutable **snapshots** of the tracked files.
2. **Metadata** — Who made the change, when it was made, a human-written explanation, and a pointer to the preceding version(s).

In a **Distributed VCS**, your local `.git` directory holds the entire database of snapshots and metadata, not just a single checked-out copy of the current files. That is why inspecting history from three years ago happens in milliseconds on your own disk without contacting a server.

---

## E. Visual Explanation

### Centralized vs. Distributed Version Control

```mermaid
flowchart TB
    subgraph CVCS["Centralized VCS (Single Central History)"]
        CS["Central Server (Full History)"]
        C1["Developer A (Working Copy Only)"]
        C2["Developer B (Working Copy Only)"]
        CS <-->|"Network required for history & commits"| C1
        CS <-->|"Network required for history & commits"| C2
    end

    subgraph DVCS["Distributed VCS (Full History Everywhere)"]
        RS["Remote Host e.g. GitHub (Full History)"]
        D1["Developer A (Full Local Repo + History)"]
        D2["Developer B (Full Local Repo + History)"]
        RS <-->|"Push / Pull when syncing"| D1
        RS <-->|"Push / Pull when syncing"| D2
    end
```

---

## F. Command Demonstrations

At this stage you do not need to run Git commands yet; instead, let's check whether Git is already installed on your machine.

### Syntax

```bash
git --version
```

- `--version`: Prints the installed Git version string and exits.

### Reproducible Example

Open a terminal (PowerShell or Git Bash on Windows; Terminal on macOS/Linux) and run:

```bash
git --version
```

**Representative Output:**

```text
git version 2.47.1
```

*(Your version number and OS suffix may differ, e.g., `2.55.0.windows.2` or `2.39.5 (Apple Git-154)`.)*

### What Changed

Nothing changed on disk—`git --version` only queries the installed Git executable.

### Related Commands

- `git help`: Displays top-level Git help summary.

### Common Mistakes

- **`command not found` / `'git' is not recognized`**: Git is either not installed or not on your system `PATH`. You will resolve this in [04 — Installing Git](./04-installing-git.md).

---

## G. Practical Exercise

Complete **Exercise 00.1: Audit a Versionless Project** in the [Module 00 Exercises](./exercises/README.md#exercise-001-audit-a-versionless-project).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `git` not recognized in terminal | Git not installed, or terminal was opened before installation updated `PATH` | Install Git ([Lesson 04](./04-installing-git.md)) or close and reopen your terminal |
| Unsure whether your project already uses VCS | Hidden `.git` directory might exist | Run `ls -la` (Bash) or `Get-ChildItem -Force` (PowerShell) inside the folder |

---

## I. Knowledge Check

Answer the questions below, then verify your work in the [Module 00 Answer Key](./exercises/answers.md#lesson-01--what-is-version-control).

1. **Conceptual:** Why is copying a folder as `project_v1`, `project_v2`, `project_final` inadequate for team software development? Give at least three concrete reasons.
2. **Multiple Choice:** In a Distributed Version Control System (DVCS), what does a developer receive when cloning a project?
   - A) Only the newest version of each file
   - B) A read-only PDF of commit logs
   - C) A full copy of the repository, including its commit history
   - D) Exclusive file locks on the central server
3. **Multiple Choice:** Which operation requires network access in a **Centralized** VCS that works completely offline in a **Distributed** VCS?
   - A) Saving a file in a text editor
   - B) Recording a new commit and viewing past commit history
   - C) Creating a new local directory
   - D) Renaming an untracked temporary file
4. **Practical Task:** Run `git --version` in your terminal and note whether Git is already installed and which version you have.

---

## References

- [Pro Git Book — Chapter 1.1: About Version Control](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control)
- [Git Official Documentation](https://git-scm.com/docs)

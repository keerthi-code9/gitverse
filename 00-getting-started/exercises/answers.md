[← Exercises](./README.md) | [Module 00](../README.md) | [Solutions](./solutions.md)

# Module 00 — Knowledge Check Answer Key

---

## Lesson 01 — What Is Version Control?

1. **Conceptual:** Manual folder copies lack change rationale/author metadata, invite accidental overwrites when multiple people edit files, waste disk space duplicating unchanged files, and make pinpointing the exact breaking line slow.
2. **Multiple Choice:** **C** — A DVCS clone gives every developer a full copy of the repository and its commit history.
3. **Multiple Choice:** **B** — Recording commits and inspecting history require server connectivity in a CVCS, whereas both are purely local in a DVCS.
4. **Practical Task:** Verified when `git --version` prints an installed Git version string.

---

## Lesson 02 — What Is Git?

1. **Conceptual:** Storing *snapshots* means each commit points to the complete state of tracked files at that point in time rather than a chain of file-level patches. Unchanged files are not duplicated; Git links to the existing stored blob object via its hash.
2. **Multiple Choice:** **B** — Cryptographic hashes checksum every object so silent corruption or tampering breaks hash verification.
3. **Multiple Choice:** **C** — Pushing commits to a remote GitHub repository requires network connectivity; the others are purely local.
4. **Practical Task:** `git help git` lists Git's primary command categories (`start a working area`, `work on the current change`, `examine the history and state`, etc.).

---

## Lesson 03 — Git vs. GitHub

1. **Conceptual:** Git is the local tool on your computer that tracks file versions over time; GitHub is an online website/service that hosts copies of Git repositories and adds collaboration features like Pull Requests, Issues, and automated checks.
2. **Multiple Choice:** **C** — Pull Requests with reviewer approvals are a GitHub platform feature.
3. **Multiple Choice:** **B** — Git works 100% locally offline without any GitHub account.
4. **Practical Task:** Examples include **GitLab**, **Bitbucket**, **Codeberg**, **SourceHut**, or self-hosted **Gitea** / **Forgejo**.

---

## Lesson 04 — Installing Git

1. **Conceptual:** An already-open terminal keeps the old `PATH` environment variable snapshot from before installation; opening a new terminal loads the updated `PATH` containing the `git` executable.
2. **Multiple Choice:** **B** — Windows uses CRLF (`\r\n`) while macOS/Linux use LF (`\n`), and inconsistent handling causes spurious whole-file diffs.
3. **Practical Task:** Verified when both `git --version` and `which git` / `where.exe git` succeed.

---

## Lesson 05 — Setting Up Git

1. **Conceptual:** Separating scopes lets system administrators set OS-wide defaults (`--system`), developers set a personal default (`--global`), and individual repositories override settings like work emails (`--local`) without affecting other projects.
2. **Multiple Choice:** **B** — `--local` overrides `--global`.
3. **Multiple Choice:** **B** — `git config --list --show-origin` prints every key, value, and source file path.
4. **Practical Task:** `git config --get init.defaultBranch` should output `main` if configured as recommended.

---

## Lesson 06 — Terminal Basics

1. **Conceptual:** Git stores its repository database in `.git/` and ignore rules in `.gitignore`, both of which are dotfiles hidden by default listings.
2. **Multiple Choice:** **B** — `..` always refers to the immediate parent directory (`/home/dev/app`).
3. **Multiple Choice:** **B** — Running `git init` in a parent folder like Desktop or Home turns your entire user folder into a Git repository.
4. **Practical Task:** Verified when the temporary folder is created, inspected, and cleanly removed afterward.

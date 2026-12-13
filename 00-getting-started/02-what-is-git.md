[← 01 — What Is Version Control?](./01-what-is-version-control.md) | [Module 00](./README.md) | [Next: 03 — Git vs. GitHub →](./03-git-vs-github.md)

# 02 — What Is Git?

## A. Learning Objectives

After completing this lesson, you will be able to:

- Explain the history and design goals of Git (speed, integrity, distributed workflow, cheap branching).
- Describe the fundamental difference between **delta-based** VCSs and Git's **snapshot-based** model.
- Explain what cryptographic integrity (content-addressable hashing) guarantees in Git.
- Understand why almost every Git operation is local.

---

## B. Prerequisites

- [01 — What Is Version Control?](./01-what-is-version-control.md)

---

## C. Conceptual Explanation

### What Is Git?

**Git** is a free, open-source, distributed version control system created in 2005 by Linus Torvalds and the Linux kernel community after the kernel project lost free access to its previous proprietary DVCS (BitKeeper).

### Why Git Exists and What Problem It Solves

The Linux kernel involves thousands of contributors modifying tens of thousands of files concurrently. Existing open-source tools of 2005 were either too slow, required constant central server connections, or made branching and merging painful. Git was designed around five core goals:

1. **Speed:** Committing, branching, and inspecting history take milliseconds because they run on your local disk.
2. **Simple, clean design:** Built on a small set of immutable data objects.
3. **Strong support for non-linear development:** Thousands of parallel branches can exist and merge cleanly.
4. **Fully distributed:** No single computer has special status in Git itself—every clone is a full repository.
5. **Cryptographic integrity:** Every file and every commit is checksummed; silent corruption or tampering cannot go undetected.

### Snapshots, Not File Deltas

Many older version control systems (like CVS or Subversion) think of history as a base file plus a list of line-by-line changes (*deltas*) applied over time.

Git thinks differently. Every time you commit, Git records a **snapshot** of what all your tracked files look like at that moment. To remain space-efficient, if a file has not changed since the previous commit, Git does not store a duplicate copy—it simply links to the identical stored file object from before.

---

## D. Internal Working

### Content-Addressable Storage

Git's database is essentially a **key-value store**. Whenever you give Git content (such as a file or a commit record), Git computes a cryptographic hash of that content—historically **SHA-1** (a 40-character hexadecimal string like `24b9da65...`), with modern Git also supporting **SHA-256** (64 hexadecimal characters)—and uses that hash as the **key** (name) of the object inside `.git/objects/`.

This has three huge consequences:

1. **Immutability & Integrity:** If even one bit of a file, commit message, author timestamp, or parent reference changes, the hash changes completely. You cannot silently alter past history without changing every subsequent commit hash.
2. **Automatic Deduplication:** Two identical files in different folders or commits produce the exact same hash and are stored once.
3. **Nearly Everything Is Local:** Because `.git/objects/` lives on your machine, commands like `git log`, `git diff`, and `git checkout`/`git switch` do not need internet access.

---

## E. Visual Explanation

### Delta-Based VCS vs. Git Snapshot Model

```mermaid
flowchart TB
    subgraph Delta["Traditional Delta VCS (Stores Changes Per File)"]
        DV1["v1: File A, File B, File C"]
        DV2["v2: delta A1, delta C1"]
        DV3["v3: delta B1"]
        DV1 --> DV2 --> DV3
    end

    subgraph Snap["Git Snapshot Model (References Unchanged Files)"]
        S1["Commit 1 Snapshot: A1, B1, C1"]
        S2["Commit 2 Snapshot: A2, (links B1), C2"]
        S3["Commit 3 Snapshot: (links A2), B2, (links C2)"]
        S1 --> S2 --> S3
    end
```

Notice how Commit 2 does not re-store `B1`; it reuses a pointer to `B1` while storing new snapshots for `A2` and `C2`.

---

## F. Command Demonstrations

You can verify Git's built-in documentation and inspect how Git hashes content using `git hash-object` (no repository even required when testing `--stdin`).

### Syntax

```bash
git hash-object --stdin
```

- `hash-object`: Plumbing command that computes the Git object ID (hash) for given content.
- `--stdin`: Reads content from standard input instead of a file.

### Reproducible Example

In Bash (Git Bash / macOS / Linux):

```bash
printf 'Hello, GitVerse!\n' | git hash-object --stdin
```

In PowerShell:

```powershell
"Hello, GitVerse!" | git hash-object --stdin
```

**Representative Output (from `printf 'Hello, GitVerse!\n'`):**

```text
7a8f2e9c4b... (40-character SHA-1 hex digest)
```

*(Running the exact same input bytes produces the exact same hash on every machine using SHA-1.)*

### What Changed

Nothing was written to disk because we omitted `-w` (write). Git simply computed the header (`blob <byte-length>\0`) plus content and printed the SHA-1 hash.

### Related Commands

- `git --version`: Check installed Git version.
- `git help <command>`: Open manual page for any Git command.

### Common Mistakes

- **Thinking Git requires an internet connection for commits:** Commits are 100% local. Network access is only needed when pushing to or fetching from a remote repository.
- **Confusing LF (`\n`) and CRLF (`\r\n`) bytes:** Notice that PowerShell piping vs. `printf` can pass different newline bytes (`\r\n` vs. `\n`), resulting in a different hash because Git hashes exact bytes.

---

## G. Practical Exercise

Complete **Exercise 00.2: Verify Content-Addressable Hashing** in the [Module 00 Exercises](./exercises/README.md#exercise-002-verify-content-addressable-hashing).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `git help <cmd>` opens a pager (`less`) and terminal seems "stuck" | Git sends long output to a pager | Press `q` to quit the pager and return to your prompt |
| Hash differs between two commands you thought were identical | Different trailing newline (`\n` vs. `\r\n` vs. no newline) | Use identical input bytes (e.g., `printf 'abc\n'`) to compare |

---

## I. Knowledge Check

Verify your answers in the [Module 00 Answer Key](./exercises/answers.md#lesson-02--what-is-git).

1. **Conceptual:** What does it mean to say that Git stores *snapshots* rather than *deltas*? How does Git avoid wasting disk space for unchanged files?
2. **Multiple Choice:** Why can Git detect accidental disk corruption or silent history modification?
   - A) Git uploads every keystroke to a cloud backup
   - B) Every object is checksummed with a cryptographic hash (SHA-1 or SHA-256)
   - C) Git locks files in read-only mode after saving
   - D) Git stores screenshots of your editor
3. **Multiple Choice:** Which of the following Git operations requires an internet connection?
   - A) Viewing the commit log of a repository you already cloned
   - B) Creating a new local commit
   - C) Pushing local commits to a remote server on GitHub
   - D) Computing a file hash locally
4. **Practical Task:** Run `git help git` (press `q` to exit the pager) and skim the short summary of Git's command groups.

---

## References

- [Pro Git Book — Chapter 1.3: What is Git?](https://git-scm.com/book/en/v2/Getting-Started-What-is-Git%3F)
- [Git Documentation — `git-hash-object`](https://git-scm.com/docs/git-hash-object)

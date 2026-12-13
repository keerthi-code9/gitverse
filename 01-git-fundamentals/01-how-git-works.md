[Module 01](./README.md) | [Next: 02 — Repositories →](./02-repositories.md)

# 01 — How Git Works

## A. Learning Objectives

After completing this lesson, you will be able to:

- Describe Git's **content-addressable object store** and explain why hashes guarantee history integrity.
- Identify the four Git object types (**blob**, **tree**, **commit**, and **annotated tag**) and what each stores.
- Explain what a **Directed Acyclic Graph (DAG)** is and how Git commits form one.
- Compare **SHA-1** (40 hex chars) and **SHA-256** (64 hex chars) Git repository formats.

---

## B. Prerequisites

- [Module 00 — Getting Started](../00-getting-started/README.md)

---

## C. Conceptual Explanation

### What Is Git's Architecture?

At its heart, Git is **not** a complex diff tracker—it is a **content-addressable filesystem** with a version-control user interface layered on top.

Whenever you store data in Git, Git calculates a cryptographic checksum of the header + content and stores the compressed object under that checksum. Think of it like a library where a book's shelf address is derived mathematically from the exact words inside the book: if you change even one comma, the shelf address changes completely.

### The Four Git Object Types

1. **Blob (Binary Large Object):** Stores the raw byte contents of a single file. Crucially, a blob stores **no filename, no permissions, and no timestamp**—just the file's contents. Two files with identical text in different folders share one blob!
2. **Tree:** Represents a directory. A tree maps filenames, file modes (permissions like `100644` or `100755`), and object types to blob hashes (for files) or other tree hashes (for subdirectories).
3. **Commit:** Represents a point-in-time snapshot of the project. A commit points to **one top-level tree object**, zero or more **parent commit hashes**, plus author/committer metadata and the commit message.
4. **Tag (Annotated Tag Object):** Stores a permanent reference to a specific commit (or object) along with the tagger's name, date, message, and optional GPG/SSH signature. *(Lightweight tags are simply branch-like pointer files, not tag objects.)*

### Git's Directed Acyclic Graph (DAG)

Commits point backward to their parent commit(s). Because each commit's hash depends on its parent hashes, a commit can never point forward to a future commit or form a cycle back to itself. Mathematically, this structure is a **Directed Acyclic Graph (DAG)**:

- **Directed:** Edges point from child commit → parent commit (`C2 -> C1`).
- **Acyclic:** No loops can exist.
- **Graph:** Branches can diverge and later merge (a merge commit simply has **two or more** parent pointers).

---

## D. Internal Working

### How Objects Live on Disk

Inside `.git/objects/`, objects are stored compressed with zlib. The first 2 hex characters of the object hash form a subdirectory name, and the remaining characters form the filename:

- Hash `e69de29bb2d1d6434b8b29ae775ad8c2e48c5391` → `.git/objects/e6/9de29bb2d1d6434b8b29ae775ad8c2e48c5391`

### SHA-1 vs. SHA-256 Repository Formats

Historically, Git has used **SHA-1** (160-bit, 40 hex characters) as its object hash format (`objectFormat = sha1`). Because theoretical collision attacks against SHA-1 were demonstrated, modern Git (2.29+) also supports **SHA-256** (`objectFormat = sha256`, 256-bit, 64 hex characters), initialized via `git init --object-format=sha256`.

- SHA-1 remains the default for ecosystem compatibility (including most existing GitHub repositories), while SHA-256 provides stronger collision resistance.
- A repository uses one object format configured in `.git/config` (`extensions.objectformat`).

---

## E. Visual Explanation

### Git Object Architecture (Commit, Tree, and Blob Relationships)

```mermaid
flowchart TB
    REF["refs/heads/main (Branch Pointer)"] --> C2["Commit C2 (points to Tree T2, parent C1)"]
    C2 -->|"parent"| C1["Commit C1 (points to Tree T1)"]
    C2 -->|"tree"| T2["Tree T2 (Root Snapshot at C2)"]
    C1 -->|"tree"| T1["Tree T1 (Root Snapshot at C1)"]
    T1 -->|"README.md"| B1["Blob B1 (v1 content)"]
    T1 -->|"src/"| ST1["Tree ST1 (src/)"]
    ST1 -->|"app.py"| B2["Blob B2 (app v1)"]
    T2 -->|"README.md (unchanged)"| B1
    T2 -->|"src/"| ST2["Tree ST2 (src/)"]
    ST2 -->|"app.py (updated)"| B3["Blob B3 (app v2)"]
```

Notice how `Tree T2` reuses `Blob B1` for the unchanged `README.md` while referencing the new `Blob B3` via `Tree ST2`!

---

## F. Command Demonstrations

You can inspect Git's internal objects directly using the plumbing command `git cat-file`.

### Syntax

```bash
git cat-file -t <object-hash>   # Show object type (blob, tree, commit, tag)
git cat-file -p <object-hash>   # Pretty-print object contents
```

### Reproducible Example (Disposable Directory)

In Bash:

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'Hello Git Objects\n' > notes.txt
git add notes.txt
git commit -m "Add notes"
git rev-parse HEAD
git cat-file -t HEAD
git cat-file -p HEAD
git cat-file -p HEAD^{tree}
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
Initialized empty Git repository in /tmp/tmp.Ab12Cd/.git/
[main (root-commit) a1b2c3d] Add notes
 1 file changed, 1 insertion(+)
 create mode 100644 notes.txt
a1b2c3d4e5f6... (40-char commit hash)
commit
tree 4b825dc6...
author Your Name <you@example.com> 1700000000 +0000
committer Your Name <you@example.com> 1700000000 +0000

Add notes
100644 blob 9f3c1e2a...	notes.txt
```

### What Changed

Git stored a **blob** for `notes.txt`, a **tree** mapping `"notes.txt"` to that blob, and a **commit** pointing to that tree. `git cat-file` read those compressed objects cleanly without altering the repository.

### Related Commands

- `git hash-object`: Computes (and optionally writes) a blob object hash.
- `git rev-parse <ref>`: Resolves a branch name or `HEAD` to its full object hash.

### Common Mistakes

- **Thinking blobs store filenames:** Filenames live inside **tree** objects, not **blob** objects. Renaming a file without changing its contents creates a new tree pointing to the exact same blob!
- **Editing files inside `.git/objects/` manually:** Never modify `.git/objects/` files by hand—changing even one byte breaks the hash checksum and corrupts the object.

---

## G. Practical Exercise

Complete **Exercise 01.1: Inspect Blobs, Trees, and Commits** in the [Module 01 Exercises](./exercises/README.md#exercise-011-inspect-blobs-trees-and-commits).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `fatal: Not a valid object name HEAD` | Repository was initialized (`git init`) but has zero commits yet | Make an initial commit before inspecting `HEAD` |
| `fatal: git cat-file: could not get object info` | Typo in abbreviated hash or ambiguous prefix | Copy at least 7+ characters from `git log --oneline` or use `git rev-parse` |

---

## I. Knowledge Check

Verify your answers in the [Module 01 Answer Key](./exercises/answers.md#lesson-01--how-git-works).

1. **Conceptual:** If two files in different directories (`a/license.txt` and `b/license.txt`) have identical contents, how many **blob** objects does Git store in `.git/objects/`? Why?
2. **Multiple Choice:** Which Git object stores filenames and directory structure?
   - A) Blob
   - B) Tree
   - C) Tag
   - D) Config
3. **Multiple Choice:** Why is Git's commit history called a **Directed Acyclic Graph (DAG)**?
   - A) Commits point forward in time to child commits in a loop
   - B) Commits point backward to parent commits and cannot form cycles
   - C) Branches are stored as linear linked lists with no merges allowed
   - D) Only one branch can exist per repository
4. **Practical Task:** In a disposable repo, create one commit and print the raw contents of both the commit object and its root tree object using `git cat-file -p`.

---

## References

- [Pro Git Book — Chapter 10.2: Git Internals - Git Objects](https://git-scm.com/book/en/v2/Git-Internals-Git-Objects)
- [Git Documentation — `git-cat-file`](https://git-scm.com/docs/git-cat-file)

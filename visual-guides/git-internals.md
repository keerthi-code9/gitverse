[← Merge vs. Rebase](./merge-vs-rebase.md) | [Visual Guides](./README.md) | [Diagrams Catalog →](./diagrams/README.md)

# Visual Guide — Git Internals

---

## 1. Git Object Model (Tags, Commits, Trees, Blobs)

```mermaid
flowchart TB
    TAGREF["refs/tags/v1.0.0"] --> TOBJ["Tag Object (tagger, msg, sig)"]
    TOBJ -->|"object"| C2
    MAIN["refs/heads/main"] --> C2["Commit C2 (tree T2, parent C1)"]
    C2 -->|"parent"| C1["Commit C1 (tree T1)"]
    C2 -->|"tree"| T2["Tree T2"]
    C1 -->|"tree"| T1["Tree T1"]
    T1 -->|"README.md"| B1["Blob B1 (v1)"]
    T1 -->|"app.py"| B2["Blob B2 (v1)"]
    T2 -->|"README.md (deduplicated!)"| B1
    T2 -->|"app.py (updated)"| B3["Blob B3 (v2)"]
```

---

## 2. Anatomy of `.git/`

```mermaid
flowchart LR
    DOTGIT[".git/"] --> HEAD["HEAD (active branch ref or detached hash)"]
    DOTGIT --> CFG["config (local settings + remotes)"]
    DOTGIT --> IDX["index (binary Staging Area)"]
    DOTGIT --> OBJ["objects/ (blobs, trees, commits, tags, packs)"]
    DOTGIT --> REFS["refs/ (heads/, tags/, remotes/)"]
    DOTGIT --> LOGS["logs/ (reflog history for HEAD and branches)"]
```

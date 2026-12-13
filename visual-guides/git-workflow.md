[← Visual Guides](./README.md) | [Next: Git Branching →](./git-branching.md)

# Visual Guide — Git Workflow & Three-Tree State Machine

Understanding how commands move data between Git's **three trees** (`HEAD`, Index/Staging Area, Working Directory) eliminates 90% of beginner confusion.

---

## 1. End-to-End Local Git Workflow

```mermaid
flowchart LR
    WD["Working Directory (Disk Files)"] -->|"git add <file>"| SA["Staging Area / Index (.git/index)"]
    SA -->|"git commit -m msg"| REPO["Local Repository (.git/objects + HEAD)"]
    REPO -->|"git push"| REM["Remote Repository (GitHub)"]
    REM -->|"git fetch"| RT["Remote-Tracking Refs (origin/*)"]
    RT -->|"git merge / rebase"| REPO
```

---

## 2. File State Transitions (`git status`)

```mermaid
stateDiagram-v2
    [*] --> Untracked: Create new file
    Untracked --> Staged: git add
    Unmodified --> Modified: Edit in editor
    Modified --> Staged: git add
    Staged --> ModifiedAndStaged: Edit again after git add (MM)
    ModifiedAndStaged --> Staged: git add again
    Staged --> Unmodified: git commit
    Staged --> Modified: git restore --staged
    Modified --> Unmodified: git restore (discards unstaged edit)
```

---

## 3. Undoing Changes Across the Three Trees (`restore` vs. `reset` vs. `revert`)

```mermaid
flowchart TD
    Q{"Where is the unwanted change?"}
    Q -->|"Unstaged in Working Directory"| R1["git restore <file> (overwrites disk from Index)"]
    Q -->|"Staged in Index only"| R2["git restore --staged <file> (safe: keeps disk edits)"]
    Q -->|"Committed locally (unpushed)"| R3["git reset --soft / --mixed HEAD~1"]
    Q -->|"Committed and pushed to shared branch"| R4["git revert <hash> (adds safe inverse commit)"]
```

---

## Key Takeaways

- **`git diff`** looks left-to-right between **Index → Working Directory**.
- **`git diff --staged`** looks between **`HEAD` → Index**.
- **`git restore --staged`** touches **only** the Index; **`git restore`** (without `--staged`) overwrites the Working Directory.

[← Git Workflow](./git-workflow.md) | [Visual Guides](./README.md) | [Next: Merge vs. Rebase →](./merge-vs-rebase.md)

# Visual Guide — Git Branching, Merging, and Conflicts

---

## 1. Branches Are Movable Pointers (`HEAD` → Branch → Commit)

```mermaid
flowchart RL
    C1["C1 (Root)"] <-- C2["C2 (Merge Base)"]
    C2 <-- C3["C3"]
    C2 <-- F1["F1"]
    MAIN["refs/heads/main"] --> C3
    FEAT["refs/heads/feat/ui"] --> F1
    HEAD["HEAD"] --> FEAT
```

---

## 2. Fast-Forward Merge vs. Three-Way Merge

```mermaid
flowchart LR
    subgraph FF["Fast-Forward (No Divergence)"]
        FA["C1"] <-- FB["C2"] <-- FC["C3 (main & feat/a)"]
    end

    subgraph TW["Three-Way Merge (Diverged Branches)"]
        TA["C1"] <-- TB["C2 (Merge Base)"]
        TB <-- TC["C3 (main before)"]
        TB <-- TF["F1 (feat/b)"]
        TC <-- TM["M1 (Merge Commit, main)"]
        TF <-- TM
    end
```

---

## 3. Merge Conflict Lifecycle

```mermaid
flowchart TD
    M["git merge feat/b"] --> C{"Same lines changed differently?"}
    C -->|"No"| OK["Auto-merged commit created"]
    C -->|"Yes"| CONF["Paused: MERGE_HEAD set + Index stages 1/2/3 created"]
    CONF --> ACT{"Choose Action"}
    ACT -->|"Cancel"| AB["git merge --abort"]
    ACT -->|"Fix"| ED["Edit markers -> git add <file> -> git commit"]
```

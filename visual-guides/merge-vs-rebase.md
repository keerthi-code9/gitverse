[← Git Branching](./git-branching.md) | [Visual Guides](./README.md) | [Next: Git Internals →](./git-internals.md)

# Visual Guide — Merge vs. Rebase

---

## 1. Topology Comparison

```mermaid
flowchart LR
    subgraph Start["Starting Diverged DAG"]
        S1["C1"] <-- S2["C2 (main)"]
        S1 <-- SF1["F1"] <-- SF2["F2 (feat)"]
    end

    subgraph MergeRes["After git merge feat (from main)"]
        M1["C1"] <-- M2["C2"]
        M1 <-- MF1["F1"] <-- MF2["F2"]
        M2 <-- MM["M1 (2 parents, main)"]
        MF2 <-- MM
    end

    subgraph RebaseRes["After git rebase main (from feat) + fast-forward"]
        R1["C1"] <-- R2["C2"] <-- RF1["F1' (new hash)"] <-- RF2["F2' (new hash, main)"]
    end
```

---

## 2. Decision Flowchart: Should I Merge or Rebase?

```mermaid
flowchart TD
    Q1{"Have the commits been pushed to a shared branch?"}
    Q1 -->|"Yes (shared by teammates)"| MERGE["Use MERGE (or git revert to undo) - NEVER rebase shared commits"]
    Q1 -->|"No (private local branch only)"| Q2{"Want clean linear commits before PR review?"}
    Q2 -->|"Yes"| REBASE["Use REBASE / rebase -i, then push PR branch"]
    Q2 -->|"No (preserve exact branch history)"| MERGE2["Use MERGE (--no-ff on integration)"]
```

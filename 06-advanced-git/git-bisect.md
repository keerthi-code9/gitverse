[← .gitignore](./gitignore.md) | [Module 06](./README.md) | [Next: Module 07 →](../07-disaster-recovery-lab/README.md)

# `git bisect`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Find the exact commit that introduced a bug across hundreds of commits in $O(\log_2 N)$ steps using `git bisect`.
- Run both **manual** bisect (`start`, `bad`, `good`, `reset`) and **automated** bisect (`git bisect run <test-command>`).
- Handle untestable commits cleanly (`git bisect skip`) and exit bisect cleanly (`git bisect reset`).

---

## B. Prerequisites

- [Module 02 — `git log`](../02-essential-commands/git-log.md)
- [Module 03 — Switching Branches](../03-branching-and-merging/switching-branches.md)

---

## C. Conceptual Explanation

Imagine returning to a project after 1,000 commits and discovering that a feature works in release `v1.0` from two months ago, **fails on `HEAD` today**, and nobody remembers which commit broke it.

Checking all 1,000 commits one by one is slow and tedious. **`git bisect`** performs a **binary search** over the commit graph:
- You mark one known **bad** commit (usually `HEAD`) and one known **good** ancestor (`v1.0`).
- Git checks out the **midpoint** commit (commit #500).
- You test it and tell Git `good` or `bad`.
- Git halves the search space every single step—finding the exact culprit commit out of 1,000 commits in roughly **10 checks** ($\log_2 1024 = 10$)!

Even better, if you have a reproducible test script or command (returning exit code `0` for pass, non-zero for fail), **`git bisect run <script>`** automates the entire search hands-free in seconds!

---

## D. Internal Working

During a bisect session, Git writes state files inside `.git/` (`BISECT_START`, `BISECT_TERMS`, `BISECT_LOG`, `BISECT_NAMES`) and moves `HEAD` into temporary detached states at each midpoint commit in the DAG between `good` and `bad`.

Once only one commit remains whose parent is `good` and itself is `bad`, Git prints `<hash> is the first bad commit` along with its author, date, message, and diff stat.

Running **`git bisect reset`** cleans up `.git/BISECT_*` and restores `HEAD` back to the exact branch you started from (`BISECT_START`).

---

## E. Visual Explanation

```mermaid
flowchart TD
    START["git bisect start -> bad HEAD, good C1"] --> MID["Git checks out midpoint commit (detached HEAD)"]
    MID --> TEST{"Does test pass?"}
    TEST -->|"Pass (exit 0)"| GOOD["git bisect good (discard earlier half)"]
    TEST -->|"Fail (exit != 0)"| BAD["git bisect bad (discard later half)"]
    GOOD --> DONE{"Only 1 commit left?"}
    BAD --> DONE
    DONE -->|"No"| MID
    DONE -->|"Yes"| CULPRIT["Reports: X is the first bad commit!"]
    CULPRIT --> RESET["git bisect reset (return to original branch)"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git bisect start [<bad> [<good>]]
git bisect bad [<rev>]
git bisect good [<rev>]
git bisect skip                 # Skip a commit that fails to build for unrelated reasons
git bisect run <cmd> [args...]  # Automated binary search (exit 0=good, 1..124/126..127=bad, 125=skip)
git bisect reset                # Always run when finished to return to original branch!
```

### Reproducible Example (Automated `git bisect run` in Disposable Repo)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main

# Create 8 commits; commit #5 introduces a subtle bug (VALUE=0 instead of positive)
for i in 1 2 3 4 5 6 7 8; do
  if [ "$i" -ge 5 ]; then
    printf 'VALUE=0\n' > config.sh
  else
    printf 'VALUE=42\n' > config.sh
  fi
  git add config.sh
  git commit -m "Commit #$i"
done

FIRST=$(git rev-list --max-parents=0 HEAD)
git bisect start HEAD "$FIRST"
git bisect run sh -c 'grep -q "VALUE=42" config.sh'
git bisect reset
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
running 'sh' '-c' 'grep -q "VALUE=42" config.sh'
...
8f3c2a1 is the first bad commit
commit 8f3c2a1
Date: ...

    Commit #5

 config.sh | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)
bisect run success
Previous HEAD position was ...
Switched to branch 'main'
```

### What Changed

Git automatically checked ~3 midpoint commits out of 8, pinpointed `Commit #5` (`8f3c2a1`) as the exact first bad commit, and `git bisect reset` returned cleanly to `main`.

### Common Mistakes

- **Forgetting `git bisect reset` at the end:** Leaves you stuck in detached `HEAD` with bisect state active! Always finish with `git bisect reset`.
- **Creating a test script inside the repo without keeping it untracked or outside the repo:** If checkout moves across commits, a tracked test script could vanish! Put temporary bisect test scripts outside the repo or ensure they stay untracked.

---

## G. Practical Exercise

Complete **Exercise 06.8: Automate Bug Hunting Across 16 Commits with `git bisect run`** in [Module 06 Exercises](./exercises/README.md#exercise-068-automate-bug-hunting-across-16-commits-with-git-bisect-run).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `Some good revs are not ancestors of the bad rev` | Swapped `good` and `bad`, or picked unrelated branch | Run `git bisect reset` and double-check commit order with `git log --oneline` |
| Stuck in detached `HEAD` (`main|BISECTING`) | Forgot to end bisect session | Run `git bisect reset` |

---

## I. Knowledge Check

Verify your answers in [Module 06 Answer Key](./exercises/answers.md#git-bisect).

1. **Conceptual:** Roughly how many test steps does `git bisect` take to locate 1 breaking commit among 1,024 commits? Why?
2. **Multiple Choice:** In `git bisect run <script>`, what exit code tells Git that the current commit is **good** (and what special code tells Git to **skip** an unbuildable commit)?
   - A) `0` = good, `125` = skip
   - B) `1` = good, `0` = skip
   - C) `255` = good, `1` = skip
   - D) `0` = bad, `1` = good
3. **Practical Task:** Generate 16 commits in a disposable repo where commit #11 introduces a bug, locate it automatically with `git bisect run`, and exit cleanly with `git bisect reset`.

---

## References

- [Git Documentation — `git-bisect`](https://git-scm.com/docs/git-bisect)
- [Pro Git Book — Chapter 7.10: Git Tools - Debugging with Git](https://git-scm.com/book/en/v2/Git-Tools-Debugging-with-Git)

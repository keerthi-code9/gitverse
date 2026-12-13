[← Exercises](./README.md) | [Module 06](../README.md) | [Solutions](./solutions.md)

# Module 06 — Knowledge Check Answer Key

---

## `git stash`

1. **Conceptual:** Stashes are local-only, unlabeled stacks easy to lose or forget over weeks; a temporary WIP commit on a private branch can be inspected in `git log` and backed up remotely via `git push`.
2. **Multiple Choice:** **B** — `-u` (`--include-untracked`).
3. **Practical Task:** Verified when `git stash list` shows the named stash and `git stash pop` restores both `main.py` and `helper.py`.

---

## `git cherry-pick`

1. **Conceptual:** No—`cherry-pick` applies the commit's diff onto a new parent commit (`HEAD`) with a new committer timestamp, producing a brand-new commit hash.
2. **Multiple Choice:** **B** — Appends `(cherry picked from commit <hash>)` to preserve traceability.
3. **Practical Task:** `git show HEAD` shows the `-x` reference line and `main` contains only `F2`'s changes.

---

## `git reflog`

1. **Conceptual:** `HEAD~1` walks 1 parent commit back in the DAG; `HEAD@{1}` looks 1 step back in your local chronological reflog journal regardless of branch/reset jumps.
2. **Multiple Choice:** **B** — `git reflog` can only recover committed (or stashed) objects.
3. **Practical Task:** `recovery` branch restores `important.txt`.

---

## `git revert`

1. **Conceptual:** `git revert` creates a new forward commit rather than rewriting history, keeping teammates' clones and protected branches intact.
2. **Multiple Choice:** **B** — Merge commits have 2+ parents, so `-m 1` tells Git which parent is the mainline to revert back toward.
3. **Practical Task:** `git log --oneline` shows 4 commits, with `README.md` preserved and `config.ini` reverted.

---

## `git tags`

1. **Conceptual:** Annotated tags create full tag objects storing tagger identity, timestamp, release message, and optional cryptographic signature—ideal for auditable releases.
2. **Multiple Choice:** **A** — Plain `git push` does not push tags unless explicitly requested.
3. **Practical Task:** `git cat-file -t` outputs `commit` for lightweight and `tag` for annotated.

---

## Interactive Rebase

1. **Conceptual:** `squash` combines the commit into the previous one and opens an editor to merge both messages; `fixup` combines the changes while automatically discarding the folded commit's message.
2. **Multiple Choice:** **B** — Oldest first (top) to newest last (bottom).
3. **Practical Task:** `git log --oneline` shows 1 polished commit without `temp.dbg`.

---

## `.gitignore`

1. **Conceptual:** When a directory (`logs/`) itself is ignored, Git skips descending into it for performance and therefore never sees files inside it to evaluate negation rules.
2. **Multiple Choice:** **B** — `git check-ignore -v cache.tmp`.
3. **Practical Task:** `logs/audit.log` appears as `??` while `logs/app.log` is matched by `logs/*`.

---

## `git bisect`

1. **Conceptual:** About 10 steps, because binary search halves the candidate range at each test ($\log_2 1024 = 10$).
2. **Multiple Choice:** **A** — Exit code `0` = good, `125` = skip (non-zero other than 125 = bad).
3. **Practical Task:** `git bisect run` identifies `Commit #11` and `git bisect reset` returns to `main`.

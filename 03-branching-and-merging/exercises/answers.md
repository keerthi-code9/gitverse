[← Exercises](./README.md) | [Module 03](../README.md) | [Solutions](./solutions.md)

# Module 03 — Knowledge Check Answer Key

---

## Understanding Branches

1. **Conceptual:** A Git branch is only a 41-byte pointer file containing a commit hash; Git does not duplicate project files when creating a branch.
2. **Multiple Choice:** **B** — The commit hash at the tip of `feature-x`.
3. **Practical Task:** `cat .git/refs/heads/<branch>` matches `git rev-parse <branch>`.

---

## Creating Branches

1. **Conceptual:** Branch slashes map to nested subdirectories inside `.git/refs/heads/`, and a filesystem path cannot simultaneously be both a regular file (`release`) and a directory (`release/v1`).
2. **Multiple Choice:** **B** — `git switch -c feat/b main`.
3. **Practical Task:** `git branch -d` refuses with `not fully merged`, while `git branch -D` deletes the pointer.

---

## Switching Branches

1. **Conceptual:** Git allows switching when uncommitted edits touch files identical between current `HEAD` and target branch; Git blocks switching if the target branch modifies those same uncommitted files to prevent overwriting your work.
2. **Multiple Choice:** **B** — `git switch -c saved-commits` anchors a new branch at your detached `HEAD` commit.
3. **Practical Task:** Verified when `saved-note` appears in `git branch` and holds the detached commit.

---

## Merging Branches

1. **Conceptual:** When the target branch (`main`) has received zero new commits since the feature branch split off (so `main` is a direct ancestor of `feat`).
2. **Multiple Choice:** **B** — It compares three snapshots: the common ancestor (merge base) plus both branch tips.
3. **Practical Task:** Fast-forward shows `Fast-forward` with no merge commit; three-way shows `Merge made by the 'ort' strategy.` and a 2-parent merge commit.

---

## Merge Conflicts

1. **Conceptual:** Stage `1` is the common ancestor (base), Stage `2` is `HEAD` ("ours"), and Stage `3` is the incoming branch ("theirs").
2. **Multiple Choice:** **B** — `git merge --abort`.
3. **Practical Task:** `git ls-files -u` lists stages 1, 2, 3 during conflict; `git add` + `git commit` resolves it cleanly.

---

## Rebasing

1. **Conceptual:** A commit's hash incorporates its `parent` hash and committer timestamp; replaying a commit onto a new parent commit changes its parent and metadata, yielding a brand-new commit hash.
2. **Multiple Choice:** **B** — Rewriting shared commit hashes causes teammates' branches to diverge and duplicate commits.
3. **Multiple Choice:** **B** — `git rebase --continue`.
4. **Practical Task:** Commit hash changes after `git rebase main`, and `git merge feat/api` performs a clean fast-forward.

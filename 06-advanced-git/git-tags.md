[← git revert](./git-revert.md) | [Module 06](./README.md) | [Next: Interactive Rebase →](./interactive-rebase.md)

# `git tags`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Explain what Git **tags** are and why they mark immutable release milestones (`v1.0.0`, `v2.1.3`).
- Distinguish **lightweight tags** from **annotated tags** internally in `.git/`.
- Push tags explicitly to remotes (`git push origin <tag>` or `--tags`) and delete tags safely.

---

## B. Prerequisites

- [Module 01 — How Git Works](../01-git-fundamentals/01-how-git-works.md)
- [Module 04 — `git push`](../04-github-and-remote-repositories/git-push.md)

---

## C. Conceptual Explanation

While branches move forward every time you commit, a **tag** pins a permanent human-readable label to a specific point in history—most commonly a software release (`v1.0.0`) following **Semantic Versioning (`MAJOR.MINOR.PATCH`)**.

### Lightweight vs. Annotated Tags

| Feature | Lightweight Tag (`git tag v1.0`) | Annotated Tag (`git tag -a v1.0 -m "..."`) |
| :--- | :--- | :--- |
| **What it is internally** | Just a plain pointer file in `.git/refs/tags/` storing a commit hash | A full **Git tag object** in `.git/objects/` + pointer in `.git/refs/tags/` |
| **Metadata stored** | None (just commit hash) | Tagger name, email, date, annotation message, optional GPG/SSH signature |
| **Recommended for** | Temporary local bookmarks | **All public releases and shared milestones** |

> **Important:** `git push` does **not** upload tags automatically! You must push tags explicitly (`git push origin v1.0.0` or `git push --follow-tags`).

---

## D. Internal Working

- **Lightweight tag:** Creates `.git/refs/tags/v1.0-lw` containing the target commit hash directly (`git cat-file -t v1.0-lw` outputs `commit`).
- **Annotated tag:** Writes a **tag object** inside `.git/objects/` (`object <commit-hash>`, `type commit`, `tag v1.0.0`, `tagger ...`, message), then writes that tag object's hash into `.git/refs/tags/v1.0.0` (`git cat-file -t v1.0.0` outputs `tag`).

---

## E. Visual Explanation

```mermaid
flowchart LR
    LW["refs/tags/v1.0-lw (Lightweight)"] -->|"Points directly to"| C2["Commit C2"]
    ANN["refs/tags/v1.0.0 (Annotated)"] -->|"Points to"| TOBJ["Tag Object (tagger, date, message, signature)"]
    TOBJ -->|"object"| C2
```

---

## F. Command Demonstrations

### Syntax

```bash
git tag -a v1.0.0 -m "Release v1.0.0"     # Create annotated tag on HEAD
git tag -a v0.9.0 <hash> -m "Backdated"   # Tag an earlier commit
git tag -l "v1.*"                         # List matching tags
git show v1.0.0                           # Inspect tag object + tagged commit
git push origin v1.0.0                    # Push specific tag
git push origin --follow-tags             # Push commits + reachable annotated tags
git tag -d v1.0.0                         # Delete local tag
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > app.py && git add app.py && git commit -m "feat: initial release"

git tag v1.0-lw
git tag -a v1.0.0 -m "First stable release"

git cat-file -t v1.0-lw
git cat-file -t v1.0.0
git show --no-patch v1.0.0
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
commit
tag
tag v1.0.0
Tagger: Your Name <you@example.com>
Date:   Sun Dec 13 10:30:00 2026 +0530

First stable release

commit 4a8c2d1 (HEAD -> main, tag: v1.0.0, tag: v1.0-lw)
...
```

### What Changed

`v1.0-lw` pointed straight to commit `4a8c2d1`, whereas `v1.0.0` created a full `tag` object in `.git/objects/` with tagger metadata.

### Common Mistakes

- **Running `git push` and wondering why release tags didn't appear on GitHub:** Tags must be pushed explicitly (`git push origin v1.0.0` or `git push --follow-tags`).
- **Moving an already-published release tag:** Breaks teammates' local tag caches and package checksums. Always bump to a new patch version (`v1.0.1`) instead!

---

## G. Practical Exercise

Complete **Exercise 06.5: Compare Annotated vs. Lightweight Tags and Push to a Bare Remote** in [Module 06 Exercises](./exercises/README.md#exercise-065-compare-annotated-vs-lightweight-tags-and-push-to-a-bare-remote).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `fatal: tag 'v1.0.0' already exists` | Tag name already created locally | Use a new version (`v1.0.1`), or delete local mistake with `git tag -d v1.0.0` before publishing |
| Checked out a tag (`git switch --detach v1.0.0`) and got detached `HEAD` warning | Tags are immutable pins, not movable branches | Read safely, or `git switch -c hotfix/1.0.1 v1.0.0` if making fixes |

---

## I. Knowledge Check

Verify your answers in [Module 06 Answer Key](./exercises/answers.md#git-tags).

1. **Conceptual:** Why are **annotated** tags preferred over **lightweight** tags for software releases?
2. **Multiple Choice:** Why does `git push origin --follow-tags` exist?
   - A) Normal `git push` does not upload tags automatically
   - B) It converts lightweight tags into branches
   - C) It deletes old tags on GitHub
   - D) It creates a Pull Request automatically
3. **Practical Task:** Create both a lightweight and annotated tag in a disposable repo and verify their object types with `git cat-file -t`.

---

## References

- [Git Documentation — `git-tag`](https://git-scm.com/docs/git-tag)
- [Pro Git Book — Chapter 2.6: Git Basics - Tagging](https://git-scm.com/book/en/v2/Git-Basics-Tagging)

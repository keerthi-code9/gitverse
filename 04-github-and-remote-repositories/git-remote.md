[← git clone](./git-clone.md) | [Module 04](./README.md) | [Next: git push →](./git-push.md)

# `git remote`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Inspect configured remotes and URLs using `git remote -v` and `git remote show <name>`.
- Add (`add`), rename (`rename`), update (`set-url`), and remove (`remove`) remote aliases.
- Explain the standard **`origin`** and **`upstream`** naming conventions.

---

## B. Prerequisites

- [git clone](./git-clone.md)

---

## C. Conceptual Explanation

A **remote** in Git is simply a short, friendly alias (nickname) for a repository URL—so instead of typing `https://github.com/organization/project.git` every time you push or fetch, you type `origin`.

One local repository can track **multiple** remotes at the same time:
- **`origin`**: Your primary remote (usually your own repo or your GitHub fork).
- **`upstream`**: Conventionally the original project repository you forked from (used to pull down updates from maintainers).

---

## D. Internal Working

`git remote` reads and edits `[remote "<name>"]` sections directly in `.git/config`:

```ini
[remote "origin"]
    url = git@github.com:learner/project.git
    fetch = +refs/heads/*:refs/remotes/origin/*
```

Removing a remote (`git remote remove <name>`) deletes that `[remote ...]` block from `.git/config` and removes cached `.git/refs/remotes/<name>/*` bookmarks locally—it **never** deletes anything on GitHub!

---

## E. Visual Explanation

```mermaid
flowchart LR
    LOCAL["Your Local Repo"] -->|"origin (your fork / main remote)"| FORK["github.com/you/project.git"]
    LOCAL -->|"upstream (original project)"| UP["github.com/org/project.git"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git remote -v
git remote add <name> <url>
git remote set-url <name> <new-url>
git remote rename <old-name> <new-name>
git remote remove <name>
git remote show <name>
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main remote-a.git
git init --bare -b main remote-b.git

git init -b main local-repo
cd local-repo
git remote add origin ../remote-a.git
git remote add upstream ../remote-b.git
git remote -v
git remote set-url origin ../remote-b.git
git remote remove upstream
git remote -v
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
origin	../remote-a.git (fetch)
origin	../remote-a.git (push)
upstream	../remote-b.git (fetch)
upstream	../remote-b.git (push)
origin	../remote-b.git (fetch)
origin	../remote-b.git (push)
```

### What Changed

`.git/config` gained `origin` and `upstream`, updated `origin`'s URL, and removed `upstream`—without touching either bare repository.

### Related Commands

- `git push` / `git fetch`: Use the remote names configured by `git remote`.

### Common Mistakes

- **Running `git remote add origin <url>` when `origin` already exists:** Fails with `error: remote origin already exists`. Use `git remote set-url origin <new-url>` to change an existing remote's URL (for instance, switching from HTTPS to SSH).

---

## G. Practical Exercise

Complete **Exercise 04.3: Configure and Update `origin` and `upstream` Remotes** in [Module 04 Exercises](./exercises/README.md#exercise-043-configure-and-update-origin-and-upstream-remotes).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `error: remote origin already exists.` | Repo was cloned (so `origin` exists) or already added | Run `git remote set-url origin <url>` to update it, or add under a different name like `upstream` |
| Switched from HTTPS to SSH and Git still asks for password | `origin` still stores `https://...` URL | Run `git remote set-url origin git@github.com:<user>/<repo>.git` |

---

## I. Knowledge Check

Verify your answers in [Module 04 Answer Key](./exercises/answers.md#git-remote).

1. **Conceptual:** Does `git remote remove origin` delete the repository on GitHub? Why or why not?
2. **Multiple Choice:** Which command switches an existing `origin` remote from an HTTPS URL to an SSH URL?
   - A) `git remote add origin git@github.com:...`
   - B) `git remote set-url origin git@github.com:...`
   - C) `git clone --ssh origin`
   - D) `git config --global remote.origin`
3. **Practical Task:** In a disposable repo, add two remotes (`origin` and `upstream`), inspect `git remote -v`, update `origin`, and remove `upstream`.

---

## References

- [Git Documentation — `git-remote`](https://git-scm.com/docs/git-remote)

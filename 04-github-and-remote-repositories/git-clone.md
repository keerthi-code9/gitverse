[← Local vs. Remote](./local-vs-remote.md) | [Module 04](./README.md) | [Next: git remote →](./git-remote.md)

# `git clone`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Download an existing remote repository and its full commit history with `git clone`.
- Choose between HTTPS, SSH, and local filesystem clone URLs.
- Use `--depth` (shallow clone), `--branch`, and custom target directory names appropriately.

---

## B. Prerequisites

- [Local vs. Remote](./local-vs-remote.md)

---

## C. Conceptual Explanation

`git clone` copies an existing repository from a remote location (such as GitHub) onto your computer. Unlike downloading a `.zip` file from GitHub:
- `git clone` downloads the **entire `.git` history**, all branches, and tags.
- It automatically configures a remote named **`origin`** pointing back to the source URL.
- It checks out the repository's default branch (`main`) into a ready-to-edit Working Directory.

### Clone URL Formats

| Protocol | Example URL | When to Use |
| :--- | :--- | :--- |
| **HTTPS** | `https://github.com/org/repo.git` | Works everywhere through firewalls; uses credential manager / Personal Access Token |
| **SSH** | `git@github.com:org/repo.git` | Fast, passwordless after one-time SSH key setup ([Lesson: SSH Authentication](./ssh-authentication.md)) |
| **Local Path** | `/path/to/server.git` | Offline practice, local backups, or bare-repo team simulations |

---

## D. Internal Working

Running `git clone <url> my-folder`:
1. Creates `my-folder/` and initializes `my-folder/.git/`.
2. Writes `[remote "origin"]` in `.git/config` with `url = <url>` and `fetch = +refs/heads/*:refs/remotes/origin/*`.
3. Downloads all reachable objects (commits, trees, blobs) as compressed packfiles into `.git/objects/pack/`.
4. Populates `.git/refs/remotes/origin/*` with all remote branches.
5. Creates a local branch matching the remote's `HEAD` (usually `main`), sets it to track `origin/main`, and checks out its files into `my-folder/`.

---

## E. Visual Explanation

```mermaid
flowchart LR
    REMOTE["Remote Repo (GitHub / Bare Repo)"] -->|"git clone url"| LOCAL["New Local Folder"]
    LOCAL --> GIT[".git/ (Full History + origin remote configured)"]
    LOCAL --> WD["Checked-out Working Tree (HEAD -> main)"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git clone <url> [<target-directory>]
git clone --depth 1 <url>           # Shallow clone (latest snapshot only, faster for huge repos)
git clone -b <branch> <url>         # Check out specific branch immediately
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main upstream-sim.git
git clone upstream-sim.git seed
cd seed
printf 'hello\n' > app.py && git add app.py && git commit -m "Initial commit"
git push -u origin main
cd "$WORK_DIR"

# Now clone into a custom directory name
git clone upstream-sim.git my-copy
cd my-copy
git remote -v
git log --oneline
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
Cloning into 'my-copy'...
done.
origin  /tmp/tmp.A1b2C3/upstream-sim.git (fetch)
origin  /tmp/tmp.A1b2C3/upstream-sim.git (push)
4c8a2d1 (HEAD -> main, origin/main, origin/HEAD) Initial commit
```

### What Changed

`my-copy/` was created with a full `.git/` database, `origin` automatically set to `upstream-sim.git`, and `main` checked out.

### Related Commands

- `git init`: Start a brand-new repository locally instead of copying an existing one.

### Common Mistakes

- **Cloning a repo *inside* another existing Git repository:** Creates a nested repository! Always `cd` out of any existing repo (`git status` should say `not a git repository`) before running `git clone`.
- **Cloning someone else's repo directly when you want to contribute via Fork:** Cloning gives you `origin` pointing to *their* repo (where you cannot push). Fork first on GitHub, then clone **your fork** ([Forks and Clones](./forks-and-clones.md)).

---

## G. Practical Exercise

Complete **Exercise 04.2: Clone into Custom Directories and Test Shallow Clone** in [Module 04 Exercises](./exercises/README.md#exercise-042-clone-into-custom-directories-and-test-shallow-clone).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `fatal: destination path 'repo' already exists and is not an empty directory` | Folder with same name already exists | Pass a different `<target-directory>` or remove/rename the existing empty folder |
| `fatal: repository '...' not found` | Typo in URL, or private repo lacking authentication | Verify exact URL on GitHub and check SSH/HTTPS credentials |

---

## I. Knowledge Check

Verify your answers in [Module 04 Answer Key](./exercises/answers.md#git-clone).

1. **Conceptual:** Why is `git clone` fundamentally different from downloading a repository as a `.zip` file from GitHub?
2. **Multiple Choice:** Which flag downloads only the single most recent commit snapshot (useful in CI builds on massive repos)?
   - A) `git clone --light`
   - B) `git clone --depth 1`
   - C) `git clone --bare`
   - D) `git clone --single`
3. **Practical Task:** Clone a disposable bare repo into a custom directory name and verify `git remote -v`.

---

## References

- [Git Documentation — `git-clone`](https://git-scm.com/docs/git-clone)

[← Exercises](./README.md) | [Module 04](../README.md) | [Solutions](./solutions.md)

# Module 04 — Knowledge Check Answer Key

---

## Local vs. Remote

1. **Conceptual:** Storing `origin/main` locally makes commands like `git status`, `git log`, and `git diff` instant and offline-capable, updating only when you explicitly sync via `fetch` or `push`.
2. **Multiple Choice:** **B** — Remote-tracking branches are read-only bookmarks; checking them out enters detached `HEAD`.
3. **Practical Task:** `git branch -vv` prints `[origin/main]` and ahead/behind counts.

---

## `git clone`

1. **Conceptual:** A `.zip` download gives only a snapshot of the current files with zero history or `.git/` database; `git clone` downloads the complete repository history, branches, tags, and configures `origin`.
2. **Multiple Choice:** **B** — `git clone --depth 1`.
3. **Practical Task:** `git remote -v` lists `origin` pointing to the bare repo path.

---

## `git remote`

1. **Conceptual:** No—`git remote remove` only removes the alias and cached tracking refs from your local `.git/` directory.
2. **Multiple Choice:** **B** — `git remote set-url origin git@github.com:...`.
3. **Practical Task:** Verified when `git remote -v` reflects updated URLs and removed remotes.

---

## `git push`

1. **Conceptual:** `--force-with-lease` verifies that the remote branch hasn't received unexpected commits since your last `fetch`, preventing accidental overwrite of teammates' work, whereas `--force` overwrites unconditionally.
2. **Multiple Choice:** **B** — Records `origin/feat/ui` as the upstream tracking branch.
3. **Practical Task:** `dev2`'s push triggers `! [rejected] ... (fetch first)`.

---

## `git fetch`

1. **Conceptual:** `git fetch` only downloads missing objects into `.git/objects/` and updates `.git/refs/remotes/*` bookmarks—never touching your Working Directory, Index, or local branches.
2. **Multiple Choice:** **B** — `git log main..origin/main --oneline`.
3. **Practical Task:** `main..origin/main` lists incoming commits while local files stay unchanged.

---

## `git pull`

1. **Conceptual:** `git fetch` followed by `git merge` (or `git rebase` when `--rebase` is used).
2. **Multiple Choice:** **B** — Keeps local `main` cleanly fast-forwarded and alerts you if you accidentally committed directly on `main`.
3. **Practical Task:** `git pull --rebase` yields a straight-line graph without merge commits.

---

## SSH Authentication

1. **Conceptual:** Upload the **public** key (`id_ed25519.pub`) to GitHub; the **private** key (`id_ed25519`) signs authentication challenges locally and anyone who steals it could impersonate you.
2. **Multiple Choice:** **B** — `ssh -T git@github.com`.
3. **Practical Task:** Both `demo_key` and `demo_key.pub` appear inside `$WORK_DIR` and are deleted cleanly afterward.

---

## Forks and Clones

1. **Conceptual:** Forking creates a remote copy under *your* GitHub account where you have push permissions; cloning downloads that fork locally so you can edit, commit, and push branches before opening a PR back to `upstream`.
2. **Multiple Choice:** **B** — `origin` = your fork, `upstream` = original project.
3. **Practical Task:** `local-dev`, `my-fork.git`, and `upstream.git` all reach `C2`.

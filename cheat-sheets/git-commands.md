[← Cheat Sheets](./README.md) | [GitHub Workflows →](./github-workflows.md)

# Git Commands Cheat Sheet

---

## Setup & Identity

| Command | Purpose |
| :--- | :--- |
| `git --version` | Verify installed Git version |
| `git config --global user.name "Name"` | Set global commit author name |
| `git config --global user.email "you@example.com"` | Set global commit author email |
| `git config --global init.defaultBranch main` | Default new repos to `main` |
| `git config --list --show-origin` | List all active settings and their file paths |

## Starting & Inspecting Repositories

| Command | Purpose |
| :--- | :--- |
| `git init -b main` | Initialize a new local repo on `main` |
| `git clone <url>` | Clone a remote repository |
| `git status -sb` | Compact status with branch & upstream info |
| `git diff` | Show unstaged changes (Working Dir vs. Index) |
| `git diff --staged` | Show staged changes (Index vs. `HEAD`) |
| `git diff HEAD` | Show all uncommitted changes |

## Staging & Committing

| Command | Purpose |
| :--- | :--- |
| `git add <file>` | Stage specific file |
| `git add -p` | Interactively stage selected hunks |
| `git add -u` | Stage modified/deleted tracked files only |
| `git commit -m "message"` | Record staged snapshot |
| `git commit --amend --no-edit` | Fold newly staged edits into unpushed tip commit |
| `git rm --cached <file>` | Stop tracking file without deleting from disk |
| `git mv <old> <new>` | Rename/move tracked file and stage |

## History & Inspection

| Command | Purpose |
| :--- | :--- |
| `git log --oneline --graph --all --decorate` | Visual branch/commit map across all branches |
| `git log --follow -- <file>` | File history across renames |
| `git log -S "<text>" --oneline` | Find commits adding/removing `<text>` |
| `git show <rev>:<path>` | Read file as it existed at `<rev>` |
| `git check-ignore -v <path>` | Show which `.gitignore` rule ignores `<path>` |

## Branching, Merging & Rebasing

| Command | Purpose |
| :--- | :--- |
| `git branch -vv` | List local branches with upstream tracking info |
| `git switch -c <branch>` | Create and switch to a new branch |
| `git switch -` | Switch back to previous branch |
| `git merge <branch>` | Merge `<branch>` into current branch |
| `git merge --no-ff <branch>` | Merge keeping an explicit merge commit |
| `git merge --abort` | Cancel a conflicted merge cleanly |
| `git rebase <base>` | Replay current **private** branch onto `<base>` |
| `git rebase -i <base>` | Interactive rebase (`pick`, `reword`, `squash`, `fixup`, `drop`) |

## Remotes & Syncing

| Command | Purpose |
| :--- | :--- |
| `git remote -v` | Show remote names and URLs |
| `git fetch origin --prune` | Download remote updates safely & prune deleted remote refs |
| `git pull --ff-only` | Fast-forward update current branch from upstream |
| `git pull --rebase` | Fetch and replay local unpushed commits on top |
| `git push -u origin <branch>` | Push branch and set upstream tracking |
| `git push --force-with-lease` | Safer force-push for rebased **private** PR branches only |

## Undo, Recovery & Power Tools

| Command | Purpose |
| :--- | :--- |
| `git restore --staged <file>` | Unstage file safely (keeps disk edits) |
| `git restore <file>` | Discard unstaged disk edits (irreversible!) |
| `git reset --soft HEAD~1` | Undo local commit, keep edits staged |
| `git reset --mixed HEAD~1` | Undo local commit, unstage edits (keep on disk) |
| `git revert <commit>` | Create new inverse commit (safe for shared branches!) |
| `git stash push -u -m "msg"` | Shelve tracked + untracked dirty work |
| `git stash pop` | Reapply and remove top stash |
| `git cherry-pick -x <hash>` | Copy single commit onto current branch |
| `git reflog` | View local `HEAD` movement history to rescue lost commits |
| `git tag -a v1.0.0 -m "msg"` | Create annotated release tag (`git push origin v1.0.0`) |
| `git bisect start` / `run` / `reset` | Binary-search commits to pinpoint a regression |

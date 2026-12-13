[← GitHub Workflows](./github-workflows.md) | [Cheat Sheets](./README.md)

# Troubleshooting Quick Reference

| Error / Situation | Why It Happened | Safe Fix |
| :--- | :--- | :--- |
| `fatal: not a git repository` | Terminal is outside a `.git/` folder | `cd` into your repo root (or `git init -b main` if starting fresh) |
| `Author identity unknown` | `user.name` / `user.email` unset | `git config --global user.name "..."` and `user.email "..."` |
| Committed on `main` instead of a new branch *(unpushed)* | Forgot `git switch -c` first | `git branch feat/x && git reset --hard HEAD~N && git switch feat/x` |
| Lost commits after `reset --hard` or `branch -D` | Branch pointer moved/deleted | `git reflog` → `git switch -c rescued <hash>` |
| `! [rejected] ... (fetch first)` on `git push` | Remote has commits you lack locally | `git pull --rebase` (or `git fetch` + `merge`), resolve conflicts, then `git push` |
| `GH006: Protected branch update failed` | Direct push to protected `main` blocked | Push to a feature branch and open a Pull Request |
| `You are in 'detached HEAD' state` | Checked out commit hash, tag, or `origin/main` | `git switch main` (or `git switch -c save` if you committed work there) |
| `.gitignore` doesn't ignore a file | File was committed *before* adding to `.gitignore` | `git rm --cached <file>` + commit `.gitignore` |
| Stuck mid-conflict during `merge` / `rebase` | Both sides modified same lines | Resolve markers, `git add <file>`, `git commit` / `git rebase --continue` (or `--abort`) |
| `Permission denied (publickey)` on GitHub SSH | SSH key not loaded or `.pub` missing from GitHub | `ssh-add -l`, check GitHub SSH Settings, test `ssh -T git@github.com` |
| Accidentally committed & pushed an API secret | Secret pushed into remote history | **1. REVOKE/ROTATE credential first!** 2. `git rm --cached`, `.gitignore`, purge history if needed |

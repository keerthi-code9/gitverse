[← Lab Exercises](./README.md) | [Module 07](../README.md) | [Solutions](./solutions.md)

# Module 07 — Lab Verification & Quiz Answer Key

1. **Why must credentials be rotated even after rewriting Git history?**
   - Forks, clones, bots, CI logs, and server caches may already hold copies of the pushed commit; history rewrites only alter future/updated clones and never invalidate an active secret.
2. **Why create the new feature branch *before* running `git reset --hard HEAD~2` in the Wrong Branch scenario?**
   - Pinning the branch first keeps the commits reachable and avoids needing `git reflog` to hunt down orphaned hashes.
3. **Why run `git clean -n` before `git clean -f`?**
   - `git clean -f` permanently deletes untracked files (which have no backup in `.git/objects/`). `-n` (`--dry-run`) confirms exactly which files will be deleted beforehand.
4. **Why is `git revert` safe on `origin/main` while `git reset --hard` is not?**
   - `git revert` appends a new commit preserving all shared commit hashes, allowing every teammate to fast-forward pull cleanly.

[← Module 05](../05-collaboration-and-open-source/README.md) | **Module 06: Advanced Git** | [Next: Module 07 →](../07-disaster-recovery-lab/README.md)

# Module 06 — Advanced Git

Once you are comfortable branching, merging, and collaborating on GitHub, Git's power tools turn hours of manual troubleshooting into clean, surgical operations. In this module you will learn how to shelve unfinished edits, port single commits across branches, rescue seemingly lost commits with `reflog`, safely undo shared commits with `revert`, manage versioned releases with tags, polish commit history with interactive rebase, craft rock-solid `.gitignore` rules, and binary-search bugs with `git bisect`.

---

## Module Learning Objectives

By the end of this module, you will be able to:

- Shelve and restore dirty changes cleanly using `git stash` (and decide when a temporary WIP commit is better).
- Apply a single commit from one branch to another using `git cherry-pick`.
- Recover commits after accidental resets or branch deletions using `git reflog`.
- Safely reverse commits already pushed to shared branches using `git revert`.
- Distinguish **annotated** vs. **lightweight** tags and manage releases with `git tag`.
- Reorder, squash, fixup, reword, and drop unpushed commits with `git rebase -i`.
- Write accurate `.gitignore` patterns and diagnose ignore rules with `git check-ignore -v`.
- Pinpoint the exact commit that introduced a regression in $O(\log N)$ steps using `git bisect`.

---

## Lessons

| Lesson | Topic | Core Concepts |
| :--- | :--- | :--- |
| [git stash](./git-stash.md) | Shelving Work | `push -m`, `-u`, `pop` vs. `apply`, `stash` vs. temporary WIP commit |
| [git cherry-pick](./git-cherry-pick.md) | Transplanting Commits | Copying single commits across branches, `-x`, conflict handling |
| [git reflog](./git-reflog.md) | Local Safety Net | `.git/logs/HEAD`, `HEAD@{n}`, expiration, recovering dropped commits |
| [git revert](./git-revert.md) | Safe Shared Undo | `revert` vs. `reset`, inverse commit, reverting merge commits (`-m 1`) |
| [git tags](./git-tags.md) | Release Milestones | Lightweight vs. annotated tag objects, pushing tags, SemVer |
| [Interactive Rebase](./interactive-rebase.md) | Polishing History | `rebase -i`, `squash`, `fixup`, `reword`, `drop`, safety boundaries |
| [.gitignore](./gitignore.md) | Ignoring Files | Pattern syntax, negation `!`, precedence, `check-ignore`, `.git/info/exclude` |
| [git bisect](./git-bisect.md) | Binary Bug Search | `start`/`bad`/`good`, automated `git bisect run`, `reset` |

---

## Exercises & Knowledge Checks

- **[Exercises Index](./exercises/README.md)** — Hands-on drills for every advanced command
- **[Exercise Solutions](./exercises/solutions.md)** — Verified solutions (open after attempting)
- **[Knowledge Check Answer Key](./exercises/answers.md)** — Answers and explanations for Module 06 quizzes

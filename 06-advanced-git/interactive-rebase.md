[← git tags](./git-tags.md) | [Module 06](./README.md) | [Next: .gitignore →](./gitignore.md)

# Interactive Rebase

## A. Learning Objectives

After completing this lesson, you will be able to:

- Polish **unpushed** local commits before opening a Pull Request using `git rebase -i <base>`.
- Use all six core interactive rebase actions: `pick`, `reword`, `edit`, `squash`, `fixup`, and `drop`.
- Recognize that interactive rebase **rewrites commit hashes**—and enforce the strict safety rule against rewriting shared branches.

---

## B. Prerequisites

- [Module 03 — Rebasing](../03-branching-and-merging/rebasing.md)
- [git reflog](./git-reflog.md)

---

## C. Conceptual Explanation

While developing a feature on your private branch, your commit history often looks messy:
- `a1b2c3d feat: add user search`
- `d4e5f6a wip`
- `7g8h9i0 fix typo`
- `j1k2l3m add missing test`

**Interactive Rebase (`git rebase -i`)** lets you act as an editor before sharing your branch with teammates: combining `"wip"` and `"fix typo"` into the main commit, fixing typos in commit messages, reordering commits logically, or dropping temporary commits!

### Interactive Rebase Actions

| Action | Short | What It Does |
| :--- | :---: | :--- |
| `pick` | `p` | Keep the commit as-is |
| `reword` | `r` | Keep changes, edit the commit message |
| `edit` | `e` | Pause rebase at this commit so you can modify files/split commits (`--amend`), then `git rebase --continue` |
| `squash` | `s` | Merge this commit into the **previous** commit and combine/edit commit messages |
| `fixup` | `f` | Merge this commit into the **previous** commit and **discard** this commit's message (ideal for `"fix typo"`!) |
| `drop` | `d` | Delete this commit completely |

> **Safety Warning:**
> - **What `git rebase -i` changes:** Rewrites every commit from the first modified commit onward (assigning brand-new commit hashes) and moves the current branch tip.
> - **Reversible?** Previous commits stay in `git reflog` locally for ~30–90 days.
> - **When NOT to use it:** **NEVER** interactive-rebase commits already pushed to `main` or any branch shared with other developers! Use it strictly on local/private feature branches prior to final review.

---

## D. Internal Working

When you run `git rebase -i HEAD~3`:
1. Git lists the last 3 commits in **chronological order (oldest at top, newest at bottom—opposite of `git log`!)** inside `.git/rebase-merge/git-rebase-todo` and opens your editor.
2. When you save and close the editor, Git detaches `HEAD` to `HEAD~3` and executes each todo line sequentially—cherry-picking, squashing, pausing, or dropping—then updates your branch pointer to the newly crafted tip commit.

---

## E. Visual Explanation

```mermaid
flowchart LR
    subgraph Before["Messy Private Feature Branch"]
        C0["main (base)"] <-- C1["F1: add search"] <-- C2["F2: wip typo"] <-- C3["F3: debug print"]
    end

    subgraph Todo["git rebase -i HEAD~3"]
        T1["pick F1 -> fixup F2 -> drop F3"]
    end

    subgraph After["Polished Branch Ready for PR"]
        A0["main (base)"] <-- A1["F1': add search (clean single commit)"]
    end
```

---

## F. Command Demonstrations

### Syntax

```bash
git rebase -i HEAD~<N>         # Edit last N commits
git rebase -i main             # Edit all commits on current branch since branching from main
git rebase --abort             # Cancel and restore exact pre-rebase branch state
```

### Non-Interactive Scriptable Demo (Disposable Directory)

*(Note: Normally `git rebase -i` opens your text editor. Below, `GIT_SEQUENCE_EDITOR` lets us automate the todo edit reproducibly in a script!)*

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'base\n' > app.py && git add app.py && git commit -m "C1: base"

git switch -c feat/clean
printf 'def hello(): return "helo"\n' > greet.py && git add greet.py && git commit -m "feat: add greeting"
printf 'def hello(): return "hello"\n' > greet.py && git add greet.py && git commit -m "fix typo"
printf 'temp=1\n' > debug.tmp && git add debug.tmp && git commit -m "debug temp"

git log --oneline -4

# Automate todo: keep F1, fixup F2 into F1, drop F3!
GIT_SEQUENCE_EDITOR="sed -i '2s/^pick/fixup/; 3s/^pick/drop/'" git rebase -i HEAD~3
git log --oneline
ls -la
cd ~ && rm -rf "$WORK_DIR"
```

*(On macOS BSD `sed`, `-i ''` is needed instead of `-i`; interactively in your normal workflow, simply edit the lines in VS Code/nano/vim!)*

**Representative Output:**

```text
9c1d2e3 (HEAD -> feat/clean) debug temp
4b5a6c7 fix typo
2e3f4a5 feat: add greeting
1a2b3c4 (main) C1: base
Successfully rebased and updated refs/heads/feat/clean.
7f8e9d0 (HEAD -> feat/clean) feat: add greeting
1a2b3c4 (main) C1: base
```

### What Changed

Three messy commits (`feat: add greeting`, `fix typo`, `debug temp`) became **one** clean commit `7f8e9d0 feat: add greeting` with the typo fixed and `debug.tmp` completely dropped from the branch.

### Common Mistakes

- **Confusing commit order in the todo list:** `git log` shows newest at the top, whereas `git rebase -i` lists **oldest at the top**! Putting `fixup` on line 1 fails because there is no preceding commit to fold into.
- **Attempting `git rebase -i` with uncommitted edits:** Always commit or `git stash` first.

---

## G. Practical Exercise

Complete **Exercise 06.6: Squash, Reword, and Drop Messy Commits** in [Module 06 Exercises](./exercises/README.md#exercise-066-squash-reword-and-drop-messy-commits).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| Rebase paused or broke mid-way and you want out | Confusing conflict or accidental `drop` | Run `git rebase --abort` if still in progress; if already finished, check `git reflog` and `git reset --hard <pre-rebase-hash>` |
| `cannot 'squash' without a previous commit` | Marked the very first (top) line as `squash` or `fixup` | Keep the top commit as `pick` (or `reword`) and mark subsequent lines `squash`/`fixup` |

---

## I. Knowledge Check

Verify your answers in [Module 06 Answer Key](./exercises/answers.md#interactive-rebase).

1. **Conceptual:** What is the difference between `squash` and `fixup` in `git rebase -i`?
2. **Multiple Choice:** In the interactive rebase todo editor, in what order are commits listed from top to bottom?
   - A) Alphabetical by message
   - B) Oldest first (top) to newest last (bottom)
   - C) Newest first (top) to oldest last (bottom)
   - D) Random hash order
3. **Practical Task:** Create 3 unpushed commits on a feature branch in a disposable repo and fold the 2nd into the 1st using `fixup` while dropping the 3rd.

---

## References

- [Git Documentation — `git-rebase`](https://git-scm.com/docs/git-rebase)
- [Pro Git Book — Chapter 7.6: Git Tools - Rewriting History](https://git-scm.com/book/en/v2/Git-Tools-Rewriting-History)

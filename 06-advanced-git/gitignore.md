[← Interactive Rebase](./interactive-rebase.md) | [Module 06](./README.md) | [Next: git bisect →](./git-bisect.md)

# `.gitignore`

## A. Learning Objectives

After completing this lesson, you will be able to:

- Write accurate `.gitignore` rules using wildcards, directory slashes, root anchors (`/`), and negation (`!`).
- Distinguish **project `.gitignore`** (committed & shared) from **`.git/info/exclude`** (local repo-only) and **global excludes** (`core.excludesFile`, for OS/IDE clutter).
- Debug *why* a file is ignored using `git check-ignore -v`.
- Untrack files that were accidentally committed before adding `.gitignore`.

---

## B. Prerequisites

- [Module 02 — `git rm`](../02-essential-commands/git-rm.md)

---

## C. Conceptual Explanation

Repositories shouldn't track generated artifacts, dependency caches (`node_modules/`, `__pycache__/`, `dist/`), OS files (`.DS_Store`, `Thumbs.db`), or local secret configs (`.env`).

`.gitignore` is a plain-text file committed to your repository telling Git which **untracked** paths should stay invisible to `git status` and `git add`.

### Three Layers of Ignore Rules

1. **Committed `.gitignore` (project-wide, shared):** Build outputs, language caches, `.env` patterns that apply to every contributor.
2. **Global excludes (`~/.gitignore_global` via `core.excludesFile`):** Personal OS/editor clutter (`.DS_Store`, `.idea/`, `.vscode/`) so you don't pollute every repo's `.gitignore`.
3. **`.git/info/exclude` (single-repo, personal, never committed):** Temporary local notes or scripts unique to your copy of one repo.

### Important Pattern Rules

| Pattern | Matches |
| :--- | :--- |
| `*.log` | Any `.log` file in any directory |
| `/build/` | Only the `build/` directory at the repository root (anchored by leading `/`) |
| `temp/` | Any directory named `temp` anywhere in the repo (trailing `/` restricts to directories) |
| `!important.log` | Negates/un-ignores `important.log` (provided its parent directory wasn't ignored!) |
| `docs/*.pdf` | `.pdf` directly inside `docs/`, NOT in `docs/sub/` |
| `docs/**/*.pdf` | `.pdf` inside `docs/` at any depth |

---

## D. Internal Working

When Git scans untracked paths in the Working Directory:
- It evaluates ignore patterns in order from highest to lowest precedence: command-line flags → `.gitignore` in the current directory up to repo root (last matching rule wins!) → `.git/info/exclude` → global `core.excludesFile`.
- **Performance optimization:** If a directory itself matches an ignore rule (like `node_modules/`), Git skips descending into it completely—which also means a negation rule like `!node_modules/keep.js` **cannot** re-include a file inside an already-ignored parent directory!
- **Golden limitation:** `.gitignore` **never** affects files that are already tracked in `.git/index`. You must run `git rm --cached <file>` to stop tracking an already-committed file.

---

## E. Visual Explanation

```mermaid
flowchart TD
    FILE["File in Working Directory"] --> TRACK{"Already tracked in .git/index?"}
    TRACK -->|"Yes"| NOTIGN["NOT ignored (.gitignore does not apply until git rm --cached)"]
    TRACK -->|"No (Untracked)"| RULES{"Matches .gitignore / info/exclude / global?"}
    RULES -->|"No match"| UNTRK["Shown as Untracked (??)"]
    RULES -->|"Matches pattern (and not negated by !)"| IGN["Ignored by git status and git add"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git check-ignore -v <path>     # Show exact file and line number ignoring <path>
git status --ignored           # List ignored files alongside normal status
```

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main

cat <<'EOF' > .gitignore
*.log
!keep.log
/dist/
EOF

printf 'noise\n' > app.log
printf 'important\n' > keep.log
mkdir dist && printf 'artifact\n' > dist/bundle.js

git status -s
git check-ignore -v app.log dist/bundle.js
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
?? .gitignore
?? keep.log
.gitignore:1:*.log	app.log
.gitignore:3:/dist/	dist/bundle.js
```

Notice `keep.log` is visible (`?? keep.log`) thanks to `!keep.log`, while `app.log` and `dist/bundle.js` are ignored—and `git check-ignore -v` pinpoints the exact `.gitignore` rule line!

### Common Mistakes

- **Adding `.env` to `.gitignore` *after* committing `.env`:** Git keeps tracking `.env`! Always run `git rm --cached .env`, commit, and **rotate exposed secrets immediately**.
- **Ignoring a directory `logs/` and trying `!logs/keep.log`:** Fails because Git skips scanning inside ignored `logs/`. Instead write:
  ```gitignore
  logs/*
  !logs/keep.log
  ```

---

## G. Practical Exercise

Complete **Exercise 06.7: Write Negation Rules & Debug with `git check-ignore -v`** in [Module 06 Exercises](./exercises/README.md#exercise-067-write-negation-rules--debug-with-git-check-ignore--v).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| File keeps showing in `git status` even though it's in `.gitignore` | Already tracked in `.git/index` | Run `git rm --cached <file>` and commit |
| Negation `!sub/keep.txt` doesn't work | Parent directory `sub/` itself was ignored | Ignore `sub/*` instead of `sub/`, then add `!sub/keep.txt` |

---

## I. Knowledge Check

Verify your answers in [Module 06 Answer Key](./exercises/answers.md#gitignore).

1. **Conceptual:** Why does `!logs/audit.log` fail to un-ignore `audit.log` if the previous line is `logs/`?
2. **Multiple Choice:** Which command tells you the **exact `.gitignore` file and line number** causing `cache.tmp` to be ignored?
   - A) `git status --why cache.tmp`
   - B) `git check-ignore -v cache.tmp`
   - C) `git ls-files --ignored`
   - D) `git diff --gitignore`
3. **Practical Task:** Test `logs/*` + `!logs/audit.log` in a disposable repo and verify with `git status -s` and `git check-ignore -v`.

---

## References

- [Git Documentation — `gitignore`](https://git-scm.com/docs/gitignore)
- [Git Documentation — `git-check-ignore`](https://git-scm.com/docs/git-check-ignore)

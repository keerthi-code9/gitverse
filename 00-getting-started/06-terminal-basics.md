[← 05 — Setting Up Git](./05-setting-up-git.md) | [Module 00](./README.md) | [Next: Module 01 →](../01-git-fundamentals/README.md)

# 06 — Terminal Basics

## A. Learning Objectives

After completing this lesson, you will be able to:

- Navigate folders and inspect file paths from the command line.
- Create directories, create text files, view file contents, and list hidden files (such as `.git` and `.gitignore`).
- Translate common file commands smoothly between **Bash** (macOS / Linux / Git Bash) and **PowerShell** (Windows).

---

## B. Prerequisites

- [04 — Installing Git](./04-installing-git.md)

---

## C. Conceptual Explanation

### Why Learn the Command Line for Git?

Even though graphical Git tools and IDE integrations exist, learning Git in the terminal builds an accurate mental model:

1. **Clarity:** GUIs hide several Git commands behind a single button ("Sync" might run `fetch` + `merge` or `rebase` + `push`). The CLI shows you *exactly* what happened.
2. **Universality:** Every server, CI/CD runner, container, and tutorial uses Git CLI commands.
3. **Full power:** Advanced recovery tools (`git reflog`, `git rebase -i`, `git bisect`) are fastest and clearest on the command line.

### Essential Shell Concepts

- **Current Working Directory:** The folder your terminal is currently "standing inside." Almost every Git command operates relative to this folder.
- **Hidden Files (Dotfiles):** Files or folders starting with a dot (`.`), such as `.git` or `.gitignore`, are hidden in normal file listings unless you ask to see hidden items.
- **Relative vs. Absolute Paths:**
  - Relative: `docs/intro.md`, `../README.md` (`..` means parent directory; `.` means current directory).
  - Absolute: `/Users/ada/projects/app` (Unix) or `C:\Users\ada\projects\app` (Windows).

---

## D. Internal Working

Your shell (Bash, Zsh, or PowerShell) maintains a process state including your current working directory (`PWD`) and environment variables (`PATH`, `HOME`). When you type a command like `ls -la` or `git status`:

1. The shell parses the command name and arguments separated by spaces (quotes keep spaces inside one argument, e.g., `"initial commit"`).
2. It searches directories listed in `PATH` to find the executable (or runs a shell built-in like `cd`).
3. It passes your current working directory to `git`, which walks upward looking for a `.git/` directory to locate the repository root.

---

## E. Visual Explanation

### Path Navigation in a Project Tree

```mermaid
flowchart TD
    HOME["~ (Home Directory)"] --> PROJ["projects/"]
    PROJ --> APP["my-app/ (Repository Root)"]
    APP --> GIT[".git/ (Hidden Git Database)"]
    APP --> SRC["src/"]
    APP --> RD["README.md"]
    SRC --> MAIN["app.py"]
```

- If your working directory is `src/`, then `..` refers to `my-app/`, and `../README.md` refers to `README.md`.
- `.git/` sits at the repository root (`my-app/`), so Git tracks the entire tree under `my-app/`.

---

## F. Command Demonstrations

### Cross-Shell Quick Reference

| Task | Bash (macOS / Linux / Git Bash) | PowerShell (Windows) |
| :--- | :--- | :--- |
| Show current directory | `pwd` | `pwd` (or `Get-Location`) |
| List files (including hidden) | `ls -la` | `Get-ChildItem -Force` (or `ls -Force`) |
| Change directory | `cd folder-name` | `cd folder-name` |
| Go up one directory | `cd ..` | `cd ..` |
| Create directory | `mkdir my-project` | `mkdir my-project` |
| Create empty file | `touch notes.txt` | `New-Item notes.txt` |
| Write text to file | `printf 'Hello\n' > notes.txt` | `'Hello' \| Out-File -Encoding utf8 notes.txt` |
| Print file contents | `cat notes.txt` | `Get-Content notes.txt` (or `cat notes.txt`) |
| Remove a file | `rm notes.txt` | `Remove-Item notes.txt` (or `rm notes.txt`) |
| Clear terminal screen | `clear` | `clear` |

### Reproducible Example (Safe Temporary Directory)

In Bash:

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
pwd
mkdir demo-project
cd demo-project
printf 'print("Hello GitVerse")\n' > hello.py
ls -la
cat hello.py
```

**Representative Output (Bash):**

```text
/tmp/tmp.9xK2mP1a
total 4
drwxr-xr-x 2 user user 4096 Dec 13 10:00 .
drwxr-xr-x 3 user user 4096 Dec 13 10:00 ..
-rw-r--r-- 1 user user   24 Dec 13 10:00 hello.py
print("Hello GitVerse")
```

Clean up when finished:

```bash
cd ~
rm -rf "$WORK_DIR"
```

### What Changed

We created an isolated temporary directory, navigated into it, created `demo-project/hello.py`, inspected it, and removed the temporary folder afterward.

### Common Mistakes

- **Spaces in folder or file names without quotes:** `cd my project` passes two arguments (`my` and `project`). Always wrap paths with spaces in quotes: `cd "my project"`.
- **Running commands in the wrong folder:** Before running `git init` or `git status`, run `pwd` to confirm you are inside the exact project directory you intend.
- **Forgetting hidden files:** Running plain `ls` or `dir` hides `.git` and `.gitignore`. Use `ls -la` (Bash) or `Get-ChildItem -Force` (PowerShell).

---

## G. Practical Exercise

Complete **Exercise 00.6: Build and Inspect a Safe Sandbox Directory** in the [Module 00 Exercises](./exercises/README.md#exercise-006-build-and-inspect-a-safe-sandbox-directory).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `cd: too many arguments` | Directory name contains spaces and wasn't quoted | Wrap path in quotes: `cd "My Project"` |
| `No such file or directory` | Typo, wrong current folder, or case mismatch (Linux/macOS are case-sensitive) | Run `pwd` and `ls -la` to check exact spelling and location |
| `touch: command not found` in PowerShell | `touch` is a Unix utility, not built into Windows PowerShell | Use `New-Item filename.txt` in PowerShell or switch to Git Bash |

---

## I. Knowledge Check

Verify your answers in the [Module 00 Answer Key](./exercises/answers.md#lesson-06--terminal-basics).

1. **Conceptual:** Why is `ls -la` (or `Get-ChildItem -Force`) essential when working with Git repositories?
2. **Multiple Choice:** If you are currently in `/home/dev/app/src`, what does `cd ..` move you into?
   - A) `/home/dev/app/src/..` as a new folder
   - B) `/home/dev/app`
   - C) `/` (root directory)
   - D) `/home/dev/app/src/tests`
3. **Multiple Choice:** Why should beginners verify their location with `pwd` before running `git init`?
   - A) `git init` refuses to run unless `pwd` is called first
   - B) Initializing Git in a parent folder like your Home or Desktop accidentally tracks unrelated personal files
   - C) `pwd` automatically creates `.gitignore`
   - D) `pwd` installs Git credentials
4. **Practical Task:** Open your terminal, print your current directory, navigate into a fresh temporary folder, create a file, view its contents, and delete the temporary folder.

---

## References

- [Pro Git Book — Appendix A: Git in Other Environments](https://git-scm.com/book/en/v2/Appendix-A%3A-Git-in-Other-Environments-Git-in-Powershell)
- [Git Documentation — Command-Line Interface Conventions](https://git-scm.com/docs/gitcli)

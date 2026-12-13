[← 03 — Git vs. GitHub](./03-git-vs-github.md) | [Module 00](./README.md) | [Next: 05 — Setting Up Git →](./05-setting-up-git.md)

# 04 — Installing Git

## A. Learning Objectives

After completing this lesson, you will be able to:

- Install Git using the official, recommended method for Windows, macOS, or Linux.
- Choose sensible installation options (default branch name `main`, `PATH` configuration, line endings).
- Verify the installed Git binary and confirm it runs from your terminal.

---

## B. Prerequisites

- [03 — Git vs. GitHub](./03-git-vs-github.md)

---

## C. Conceptual Explanation

Git is distributed as a native command-line program for every major operating system. Installing Git gives you:

- The `git` CLI executable.
- Built-in credential helpers for HTTPS authentication.
- On Windows (**Git for Windows**): **Git Bash** (a Unix-like Bash shell + common CLI utilities like `ssh`, `ls`, `cat`, `grep`), plus integration with PowerShell and Command Prompt.

### Line Endings: Why OS Differences Matter

Windows traditionally terminates text lines with **CRLF** (`\r\n`, Carriage Return + Line Feed), while macOS and Linux use **LF** (`\n`, Line Feed). Without consistent settings, opening a file on Windows and saving it could make Git think *every single line* changed just because line endings flipped! Understanding and configuring line endings during installation prevents noisy diffs in cross-platform teams.

---

## D. Internal Working

When you install Git:

1. The `git` executable is placed in a system binary folder (e.g., `/usr/bin/git`, `/opt/homebrew/bin/git`, or `C:\Program Files\Git\cmd\git.exe`) and added to the `PATH` environment variable so any terminal can find it.
2. A **system-level** configuration file (`gitconfig`) is created inside the Git installation directory (for example, `C:\Program Files\Git\etc\gitconfig` on Windows or `/etc/gitconfig` on Linux) containing platform defaults such as line-ending or credential-helper defaults.

---

## E. Visual Explanation

### Installation & Verification Flow

```mermaid
flowchart TD
    OS{"Choose Operating System"}
    OS -->|"Windows"| WIN["Install Git for Windows (winget or official installer)"]
    OS -->|"macOS"| MAC["Install via Xcode CLT or Homebrew (brew install git)"]
    OS -->|"Linux"| LIN["Install via distro package manager (apt / dnf / pacman)"]
    WIN --> REOPEN["Open a NEW terminal window"]
    MAC --> REOPEN
    LIN --> REOPEN
    REOPEN --> CHECK["Run: git --version"]
    CHECK -->|"Version printed"| OK["Ready for Git Setup (Lesson 05)"]
    CHECK -->|"Command not found"| FIX["Check PATH or reinstall"]
```

---

## F. Command Demonstrations

### 1. Windows

**Option A — Official Installer:** Download from [https://git-scm.com/downloads/win](https://git-scm.com/downloads/win). During the wizard:
- Choose **"Use Git from Git Bash only"** or **"Git from the command line and also from 3rd-party software"** (recommended—lets PowerShell, VS Code, and Command Prompt find `git`).
- Set the default branch name override to **`main`**.
- Keep **"Checkout Windows-style, commit Unix-style line endings"** (`core.autocrlf = true`) if you work mostly with Windows editors, or configure `.gitattributes` per project.

**Option B — `winget` (Windows Package Manager):**

```powershell
winget install --id Git.Git -e --source winget
```

### 2. macOS

**Option A — Homebrew (recommended for staying up to date):**

```bash
brew install git
```

**Option B — Xcode Command Line Tools (built into macOS):**

```bash
xcode-select --install
```

### 3. Linux

**Debian / Ubuntu:**

```bash
sudo apt update && sudo apt install git
```

**Fedora:**

```bash
sudo dnf install git
```

**Arch Linux:**

```bash
sudo pacman -S git
```

### Verification Syntax

```bash
git --version
which git        # macOS / Linux / Git Bash
where.exe git    # Windows PowerShell
```

**Representative Output (Windows PowerShell):**

```text
git version 2.55.0.windows.2
C:\Program Files\Git\cmd\git.exe
```

### What Changed

Git binaries and documentation pages were installed on your system, and `git` is now discoverable via `PATH`.

### Related Commands

- `git update-git-for-windows`: Updates Git on Windows from Git Bash (when installed via the official Windows installer).

### Common Mistakes

- **Not restarting the terminal after installing:** Existing terminal windows keep their old `PATH`. Always open a fresh terminal after installation.
- **Using an outdated system Git on macOS/Linux without checking:** Some older OS distributions ship older Git versions missing `git switch` (added in Git 2.23). Aim for Git 2.28+ (ideally 2.40+).

---

## G. Practical Exercise

Complete **Exercise 00.4: Verify Installation & Binary Location** in the [Module 00 Exercises](./exercises/README.md#exercise-004-verify-installation--binary-location).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `'git' is not recognized` right after installing on Windows | Current terminal started before `PATH` updated, or "Git Bash only" was selected | Restart terminal; if still missing, open **Git Bash** or reinstall with `Git from the command line` enabled |
| `xcode-select: error: note: no developer tools were found` on macOS | Command Line Tools prompt waiting or canceled | Run `xcode-select --install` and click Install in the dialog |

---

## I. Knowledge Check

Verify your answers in the [Module 00 Answer Key](./exercises/answers.md#lesson-04--installing-git).

1. **Conceptual:** Why should you restart your terminal window after installing Git?
2. **Multiple Choice:** Why does Git for Windows ask about line endings (`CRLF` vs. `LF`) during installation?
   - A) Windows only supports filenames shorter than 8 characters
   - B) Windows uses `\r\n` by default whereas macOS/Linux use `\n`, which can cause false diffs if misconfigured
   - C) Git compresses `.txt` files only on macOS
   - D) GitHub blocks Windows users unless `CRLF` is deleted
3. **Practical Task:** Verify your Git version and the exact path to the `git` executable on your machine.

---

## References

- [Pro Git Book — Chapter 1.5: Installing Git](https://git-scm.com/book/en/v2/Getting-Started-Installing-Git)
- [Git Downloads](https://git-scm.com/downloads)

[← 04 — Installing Git](./04-installing-git.md) | [Module 00](./README.md) | [Next: 06 — Terminal Basics →](./06-terminal-basics.md)

# 05 — Setting Up Git

## A. Learning Objectives

After completing this lesson, you will be able to:

- Explain Git's three configuration scopes (`--system`, `--global`, `--local`) and their precedence order.
- Set your commit identity (`user.name` and `user.email`), default branch name (`init.defaultBranch`), and default editor.
- Inspect active configuration values and trace *which file* each setting comes from.
- Configure per-project settings safely without altering your global identity.

---

## B. Prerequisites

- [04 — Installing Git](./04-installing-git.md)

---

## C. Conceptual Explanation

Before creating your first commit, Git needs to know **who you are**. Every Git commit embeds the author's name and email address permanently into the commit object so teammates (and future you) know who wrote the change.

On GitHub, **your commit email address is how GitHub links commits to your GitHub profile** (and contribution graph).

### Configuration Scopes

Git stores preferences in plain-text INI-style configuration files at three hierarchical levels:

1. **`--system`**: Applies to every user on the computer.
2. **`--global`**: Applies to your OS user account across all repositories (most common for `user.name` and `user.email`).
3. **`--local`**: Applies **only** to the single repository you are currently inside (`.git/config`).

**Precedence rule:** Narrower scope wins: `--local` overrides `--global`, which overrides `--system`. This is extremely useful when you use a personal email globally (`--global`) and a company email inside a specific work repo (`--local`).

---

## D. Internal Working

When you run `git config --global user.name "Ada Lovelace"`, Git writes a section directly into your user configuration file:

- Linux/macOS/Windows: `~/.gitconfig` (or `~/.config/git/config`)

```ini
[user]
    name = Ada Lovelace
    email = ada@example.com
[init]
    defaultBranch = main
```

When you run `git config --local ...` inside a repository, Git writes to `.git/config` inside that repository instead. Nothing is encrypted or hidden in a binary registry—it is plain text you can read and inspect anytime.

---

## E. Visual Explanation

### Git Configuration Precedence Hierarchy

```mermaid
flowchart TD
    SYS["System Config (--system) - All users on machine"] -->|"Overridden by"| GLB["Global Config (--global) - ~/.gitconfig"]
    GLB -->|"Overridden by"| LOC["Local Config (--local) - .git/config"]
    LOC --> EFF["Effective Setting Used by Git"]
```

---

## F. Command Demonstrations

### Syntax

```bash
git config [--system | --global | --local] <key> [<value>]
git config --list --show-origin
```

- `--global`: Reads or writes your user-wide config (`~/.gitconfig`).
- `--local`: Reads or writes the current repository's `.git/config` (default when inside a repo).
- `--list --show-origin`: Prints every active setting along with the file path defining it.
- `--unset <key>`: Removes a setting from the specified scope.

### Reproducible Example

Set your identity and default initial branch name globally:

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
```

Set a comfortable editor (for example, VS Code with `--wait` so Git waits until you close the commit message tab):

```bash
git config --global core.editor "code --wait"
```

*(Other common editors: `"nano"`, `"vim"`, or `"notepad"` on Windows.)*

Inspect your active configuration and where each value comes from:

```bash
git config --list --show-origin
```

**Representative Output:**

```text
file:C:/Program Files/Git/etc/gitconfig	core.autocrlf=true
file:C:/Users/Learner/.gitconfig	user.name=Your Name
file:C:/Users/Learner/.gitconfig	user.email=you@example.com
file:C:/Users/Learner/.gitconfig	init.defaultbranch=main
file:C:/Users/Learner/.gitconfig	core.editor=code --wait
```

### What Changed

Git created or updated `~/.gitconfig` on your user account. Future commits you make on this machine will automatically use this name and email unless overridden in a specific repository's `--local` config.

### Related Commands

- `git config --get user.email`: Prints only the effective value of `user.email`.
- `git config --global --edit`: Opens `~/.gitconfig` directly in your configured editor.

### Common Mistakes

- **Forgetting `--global` or `--local` context:** Running `git config user.name` outside a repository fails with `error: could not lock config file .git/config: No such file or directory`. Add `--global` when setting machine-wide preferences.
- **Mismatched GitHub email:** If your `user.email` does not match an email verified on your GitHub account, your commits still push fine, but GitHub will not link them to your avatar or contribution chart. (GitHub also provides a private `noreply` email address in account settings if you want to keep your personal email private.)
- **Forgetting `--wait` for GUI editors:** Setting `core.editor "code"` without `--wait` causes Git to think you closed the editor immediately and abort the commit with an empty message.

---

## G. Practical Exercise

Complete **Exercise 00.5: Configure Safe Per-Repo Overrides** in the [Module 00 Exercises](./exercises/README.md#exercise-005-configure-safe-per-repo-overrides).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `Author identity unknown` when committing | `user.name` and/or `user.email` not set | Set both with `git config --global` (or `--local` inside a test repo) |
| Wrong email used on a work project | Global personal email used instead of work email | Inside the work repo run `git config --local user.email "you@company.com"` |
| `hint: Waiting for your editor to close the file...` hangs | GUI editor opened behind terminal or without `--wait` | Save and close the editor tab, or reconfigure `core.editor` |

---

## I. Knowledge Check

Verify your answers in the [Module 00 Answer Key](./exercises/answers.md#lesson-05--setting-up-git).

1. **Conceptual:** Why does Git have three separate configuration levels (`system`, `global`, `local`) instead of a single config file?
2. **Multiple Choice:** If `user.email` is set to `personal@example.com` in `--global` and `work@corp.com` in `--local`, which email will Git embed in a commit inside that repository?
   - A) `personal@example.com`
   - B) `work@corp.com`
   - C) Both emails separated by a comma
   - D) Git throws an error until one is deleted
3. **Multiple Choice:** Which command shows every active Git configuration setting **and** the exact file path where it is defined?
   - A) `git status --config`
   - B) `git config --list --show-origin`
   - C) `git init --show-config`
   - D) `git log --config`
4. **Practical Task:** Check your effective `init.defaultBranch` setting using `git config --get init.defaultBranch`.

---

## References

- [Git Documentation — `git-config`](https://git-scm.com/docs/git-config)
- [Pro Git Book — Chapter 1.6: First-Time Git Setup](https://git-scm.com/book/en/v2/Getting-Started-First-Time-Git-Setup)

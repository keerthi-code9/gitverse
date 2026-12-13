[← Module 00](../README.md) | **Exercises** | [Solutions →](./solutions.md) | [Answer Key](./answers.md)

# Module 00 — Exercises

Complete each exercise in an **isolated temporary directory** (never inside an active personal or work project). Try solving every task yourself before checking [solutions.md](./solutions.md).

---

## Exercise 00.1: Audit a Versionless Project

- **Difficulty:** Beginner
- **Scenario:** You are helping a classmate organize a folder containing `report_v1.txt`, `report_v2.txt`, `report_final.txt`, and `report_final_FIXED.txt`.
- **Starting Conditions:** An empty temporary folder.
- **Tasks:**
  1. Create a temporary directory and create the four files above inside it with slight differences in each file.
  2. Try to answer without opening all four files simultaneously: *Which file actually has the latest fix, who changed line 2, and why?*
  3. Write down three concrete pain points this workflow causes when two people collaborate, then clean up the temporary directory.
- **Expected Result:** You can articulate why filename-based versioning fails for traceability, collaboration, and rollback.
- **Hints:**
  - Use `mktemp -d` (Bash) or `Join-Path ([System.IO.Path]::GetTempPath()) "gv-ex01"` (PowerShell).
  - See [solutions.md](./solutions.md#solution-001) only after completing your reflection.

---

## Exercise 00.2: Verify Content-Addressable Hashing

- **Difficulty:** Beginner
- **Scenario:** You want to see firsthand how Git turns arbitrary text into deterministic cryptographic identifiers without creating a repository.
- **Starting Conditions:** Git installed on your machine; any terminal.
- **Tasks:**
  1. Pipe the exact string `GitVerse` (with a trailing newline `\n`) into `git hash-object --stdin`.
  2. Run the exact same command a second time and compare hashes.
  3. Change a single character (`Gitverse` with lowercase `v`) and compare the new hash.
- **Expected Result:** Identical input bytes yield the exact same 40-character SHA-1 hash; changing one letter changes the entire hash unpredictably.
- **Hints:**
  - In Bash/Git Bash: `printf 'GitVerse\n' | git hash-object --stdin`.
  - In PowerShell, use `[System.IO.MemoryStream]` or `git hash-object` on a file if `echo` appends `\r\n`, or compare two identical PowerShell strings.

---

## Exercise 00.3: Classify Git vs. GitHub Features

- **Difficulty:** Beginner
- **Scenario:** During an internship interview, you are asked which tasks happen locally via Git and which require GitHub.
- **Starting Conditions:** None.
- **Tasks:** Classify each of the following 8 items as **Git (Local)**, **GitHub (Platform)**, or **Sync Between Both**:
  1. Staging `index.html` for the next snapshot
  2. Opening an Issue to report a UI bug
  3. Viewing `git log` while on an airplane with no Wi-Fi
  4. Requesting two teammates to approve a Pull Request
  5. Uploading local commits to `origin`
  6. Creating a new branch locally
  7. Configuring a branch protection rule blocking direct pushes to `main`
  8. Forking someone else's public repository into your account
- **Expected Result:** All 8 items accurately categorized with a 1-sentence reason for each.
- **Hints:** Ask: *"Would this still work if GitHub.com didn't exist and my Wi-Fi was off?"*

---

## Exercise 00.4: Verify Installation & Binary Location

- **Difficulty:** Beginner
- **Scenario:** Confirm your environment is healthy before learning repository commands.
- **Starting Conditions:** Terminal open.
- **Tasks:**
  1. Print your Git version.
  2. Print the filesystem path to the `git` executable (`which git` in Bash or `where.exe git` in PowerShell).
  3. Open `git help config` (press `q` to quit the pager) and confirm you can exit cleanly.
- **Expected Result:** Git version >= 2.23 printed, valid binary path displayed, and pager navigated cleanly.
- **Hints:** If `git` is not found, review [04 — Installing Git](../04-installing-git.md).

---

## Exercise 00.5: Configure Safe Per-Repo Overrides

- **Difficulty:** Beginner
- **Scenario:** Your global identity uses your personal email, but you want a specific project repository to commit using a school/work email without overwriting your global config.
- **Starting Conditions:** An empty temporary directory.
- **Tasks:**
  1. Create an isolated temporary directory and initialize a disposable repository inside it (`git init`).
  2. Check your current global `user.email` (`git config --global --get user.email`).
  3. Set a **local** `user.email` inside the temporary repository (`"student-project@example.edu"`).
  4. Verify that inside the temporary directory `git config --get user.email` returns the local email, while outside the directory `git config --global --get user.email` is untouched.
  5. Delete the temporary directory afterward.
- **Expected Result:** Local config overrides global config only inside that repository; your global configuration remains unchanged.
- **Hints:** Use `--local` inside the disposable repository and `--list --show-origin` to inspect which file supplies each value.

---

## Exercise 00.6: Build and Inspect a Safe Sandbox Directory

- **Difficulty:** Beginner
- **Scenario:** Practice terminal navigation and hidden-file visibility inside a disposable directory.
- **Starting Conditions:** Terminal open.
- **Tasks:**
  1. Create a temporary directory and move into it.
  2. Create a nested structure: `app/src/` and `app/docs/`.
  3. Inside `app/src/`, create `main.py` containing `print("ok")`.
  4. Create a hidden file `.env.example` inside `app/` (`APP_MODE=development`).
  5. From `app/src/`, navigate back up one level (`..`) and list all files including hidden ones.
  6. Remove the temporary directory completely when finished.
- **Expected Result:** You can move between parent/child folders and verify hidden files appear in directory listings.
- **Hints:** Use `ls -la` in Bash or `Get-ChildItem -Force` in PowerShell.

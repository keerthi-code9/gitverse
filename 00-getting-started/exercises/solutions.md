[← Exercises](./README.md) | [Module 00](../README.md) | [Answer Key](./answers.md)

# Module 00 — Exercise Solutions

> Try completing each challenge in [exercises/README.md](./README.md) before reading the solutions below.

---

## Solution 00.1

**Bash:**

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
printf 'line 1\nline 2 initial\n' > report_v1.txt
printf 'line 1\nline 2 revised\n' > report_v2.txt
printf 'line 1\nline 2 final\n' > report_final.txt
printf 'line 1\nline 2 fixed\n' > report_final_FIXED.txt
ls -la
cd ~ && rm -rf "$WORK_DIR"
```

**Key Takeaways:**
1. Filenames carry no author, timestamp, or rationale metadata.
2. Comparing across four duplicated files requires manual diffs.
3. Two collaborators copying files back and forth can silently overwrite each other's fixes.

---

## Solution 00.2

**Bash / Git Bash:**

```bash
printf 'GitVerse\n' | git hash-object --stdin
printf 'GitVerse\n' | git hash-object --stdin
printf 'Gitverse\n' | git hash-object --stdin
```

**Representative Output:**

```text
3b8e... (identical on runs 1 and 2)
3b8e...
91c4... (completely different hash for 1-bit lowercase 'v' change)
```

---

## Solution 00.3

| Item | Classification | Why |
| :--- | :--- | :--- |
| 1. Staging `index.html` | **Git (Local)** | Updates `.git/index` on your disk; works offline |
| 2. Opening an Issue | **GitHub (Platform)** | Issues are a GitHub collaboration feature, not part of Git |
| 3. Viewing `git log` offline | **Git (Local)** | Reads commit history directly from local `.git/objects/` |
| 4. Requesting PR approvals | **GitHub (Platform)** | Pull Requests and review workflows live on GitHub |
| 5. Uploading commits to `origin` | **Sync Between Both** | `git push` transfers objects from local Git to GitHub |
| 6. Creating a branch locally | **Git (Local)** | Creates a small ref file in `.git/refs/heads/` |
| 7. Branch protection rule | **GitHub (Platform)** | Server-side policy enforced by GitHub |
| 8. Forking a public repo | **GitHub (Platform)** | Server-side repository copy in your GitHub account |

---

## Solution 00.4

**Bash:**

```bash
git --version
which git
git help config
```

**PowerShell:**

```powershell
git --version
where.exe git
git help config
```

Press `q` inside the pager to exit cleanly.

---

## Solution 00.5

**Bash:**

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init
git config --global --get user.email
git config --local user.email "student-project@example.edu"
git config --get user.email
git config --list --show-origin
cd ~ && rm -rf "$WORK_DIR"
```

**PowerShell:**

```powershell
$workDir = Join-Path ([System.IO.Path]::GetTempPath()) "gv-ex05-$(Get-Random)"
New-Item -ItemType Directory -Path $workDir | Out-Null
Push-Location $workDir
git init
git config --global --get user.email
git config --local user.email "student-project@example.edu"
git config --get user.email
Pop-Location
Remove-Item -Recurse -Force $workDir
```

Because `--local` writes to `.git/config`, it overrides `~/.gitconfig` only while inside `$workDir`.

---

## Solution 00.6

**Bash:**

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
mkdir -p app/src app/docs
printf 'print("ok")\n' > app/src/main.py
printf 'APP_MODE=development\n' > app/.env.example
cd app/src
cd ..
pwd
ls -la
cd ~ && rm -rf "$WORK_DIR"
```

**PowerShell:**

```powershell
$workDir = Join-Path ([System.IO.Path]::GetTempPath()) "gv-ex06-$(Get-Random)"
New-Item -ItemType Directory -Path "$workDir\app\src", "$workDir\app\docs" -Force | Out-Null
'print("ok")' | Out-File -Encoding utf8 "$workDir\app\src\main.py"
'APP_MODE=development' | Out-File -Encoding utf8 "$workDir\app\.env.example"
Set-Location "$workDir\app\src"
Set-Location ..
pwd
Get-ChildItem -Force
Set-Location $env:USERPROFILE
Remove-Item -Recurse -Force $workDir
```

[← Module 07](../README.md) | **Setup Scripts** | [Lab Exercises →](../exercises/README.md)

# Disaster Recovery Lab — Setup Scripts

These scripts create **completely isolated, disposable practice repositories** inside a temporary directory so you can intentionally trigger and recover from Git disasters without risking any real project.

---

## Safety Guarantees

1. **Isolated temporary directories only:** Both scripts create a fresh directory under your OS temp folder (or a custom `--work-dir` / `-WorkDir` path you explicitly choose) and never touch the GitVerse repo itself or your other repositories.
2. **No global Git config changes:** Any needed author identity is configured locally (`git config --local`) inside the disposable repo only.
3. **Pre-flight checks:** Scripts verify `git` is available and verify they are operating inside the freshly created temp directory before running commands.
4. **Easy cleanup:** Every run prints the exact cleanup command (`rm -rf ...` or `Remove-Item -Recurse -Force ...`).

---

## Supported Environments

| Script | Supported OS & Shell |
| :--- | :--- |
| [setup-lab.sh](./setup-lab.sh) | Linux, macOS, and Windows **Git Bash** / WSL (`bash` + `git`) |
| [setup-lab.ps1](./setup-lab.ps1) | Windows **PowerShell 5.1+** / PowerShell 7+ (`pwsh`) + `git` |

---

## Supported Scenarios

1. `wrong-commit` — Premature commit with typo, accidental `debug.tmp`, and missing test file
2. `deleted-files` — Both uncommitted deletion (`app.py`) and historically committed deletion (`config.json`)
3. `lost-commit` — Unmerged feature branch force-deleted (`git branch -D`) and orphaned from `git log`
4. `wrong-branch` — Two local feature commits recorded directly onto `main`
5. `merge-conflict` — Content conflict (`settings.py`) + modify/delete conflict (`legacy.py`) paused mid-merge
6. `unwanted-changes` — Mixed dirty Working Directory + Index state for practicing `restore` vs. `stash`
7. `pushed-changes` — Bare `origin.git` + `dev1` + `dev2` where a buggy commit was already pushed to `main`
8. `exposed-secrets` — Bare `origin.git` + `app` where a **synthetic dummy token** in `.env` was committed and pushed

---

## Usage Examples

### Bash (Linux / macOS / Git Bash)

```bash
bash 07-disaster-recovery-lab/scripts/setup-lab.sh lost-commit
```

Optional custom parent directory:

```bash
bash 07-disaster-recovery-lab/scripts/setup-lab.sh merge-conflict --base-dir /path/to/temp
```

### PowerShell (Windows)

```powershell
.\07-disaster-recovery-lab\scripts\setup-lab.ps1 -Scenario lost-commit
```

*(If Windows PowerShell reports `running scripts is disabled on this system`, invoke with `-ExecutionPolicy Bypass`:)*

```powershell
powershell -ExecutionPolicy Bypass -File .\07-disaster-recovery-lab\scripts\setup-lab.ps1 -Scenario lost-commit
```

Optional custom parent directory:

```powershell
.\07-disaster-recovery-lab\scripts\setup-lab.ps1 -Scenario merge-conflict -BaseDir C:\temp
```

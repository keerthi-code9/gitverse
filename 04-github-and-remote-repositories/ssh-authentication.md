[← git pull](./git-pull.md) | [Module 04](./README.md) | [Next: Forks and Clones →](./forks-and-clones.md)

# SSH Authentication

## A. Learning Objectives

After completing this lesson, you will be able to:

- Explain how asymmetric **SSH public/private key pairs** authenticate you to GitHub without sending passwords.
- Generate a modern **Ed25519** SSH key pair (`ssh-keygen`), protect it with a passphrase, and load it into `ssh-agent`.
- Register your **public** key (`.pub`) on GitHub and test connectivity with `ssh -T git@github.com`.
- Know the absolute rule: **never share, commit, or upload your private key**.

---

## B. Prerequisites

- [git remote](./git-remote.md)

---

## C. Conceptual Explanation

GitHub no longer accepts account passwords for Git HTTPS operations; you must authenticate using either:
1. **HTTPS + Credential Helper / Personal Access Token (PAT)** (or GitHub CLI `gh auth login`), or
2. **SSH Keys** (`git@github.com:user/repo.git`).

SSH uses **asymmetric cryptography** with two mathematically linked files:
- **Private key** (e.g., `~/.ssh/id_ed25519`): Stays **strictly on your computer** (never emailed, never pushed, never pasted anywhere!). Protected by a passphrase.
- **Public key** (e.g., `~/.ssh/id_ed25519.pub`): Safe to share openly. You paste this into **GitHub → Settings → SSH and GPG keys**.

Think of the public key as a padlock you hang on GitHub's door, and the private key as the physical key that never leaves your pocket.

---

## D. Internal Working

When you run `git push` to `git@github.com:user/repo.git`:
1. Your `ssh` client connects to `github.com` on port `22`, verifies GitHub's host fingerprint (stored in `~/.ssh/known_hosts`), and announces your public key fingerprint.
2. GitHub looks up which GitHub account owns that `.pub` key and sends a cryptographic challenge.
3. Your local `ssh-agent` (holding your decrypted private key in memory for the session) signs the challenge—without ever transmitting the private key over the network.
4. GitHub verifies the signature against your public key and opens the Git transport stream!

---

## E. Visual Explanation

```mermaid
sequenceDiagram
    participant L as Your Machine (ssh + Private Key)
    participant G as GitHub Server (Stores Public Key)
    L->>G: Connect as git@github.com + offer Public Key ID
    G->>L: Send cryptographic challenge
    L->>L: Sign challenge locally using Private Key (ssh-agent)
    L->>G: Return signed challenge (Private Key NEVER leaves machine)
    G->>L: Signature valid -> Authorize git push / fetch
```

---

## F. Command Demonstrations

> **Note:** Generating an SSH key writes to `~/.ssh/`. Only run key generation when setting up your actual developer machine, or pass `-f <temp-path>` when practicing in a disposable folder!

### Syntax

```bash
ssh-keygen -t ed25519 -C "your_email@example.com"
eval "$(ssh-agent -s)"          # Bash (macOS / Linux / Git Bash)
ssh-add ~/.ssh/id_ed25519       # Add private key to ssh-agent
ssh -T git@github.com           # Test authentication against GitHub
```

*(On Windows PowerShell with OpenSSH installed, start the agent service with `Start-Service ssh-agent` and run `ssh-add $HOME\.ssh\id_ed25519`.)*

### Safe Practice Example (Disposable Key Pair in Temp Directory)

You can safely practice `ssh-keygen` inside a temporary directory with `-f` so you do not touch your real `~/.ssh/`:

```bash
WORK_DIR=$(mktemp -d)
ssh-keygen -t ed25519 -C "practice@example.com" -f "$WORK_DIR/test_ed25519" -N ""
ls -la "$WORK_DIR"
cat "$WORK_DIR/test_ed25519.pub"
rm -rf "$WORK_DIR"
```

**Representative Output (`test_ed25519.pub`):**

```text
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI... practice@example.com
```

Notice there are **two** files: `test_ed25519` (private—keep secret!) and `test_ed25519.pub` (public—safe to paste into GitHub).

When testing a real GitHub setup with `ssh -T git@github.com`, **Representative Output** on success looks like:

```text
Hi octocat! You've successfully authenticated, but GitHub does not provide shell access.
```

### What Changed

In the safe practice snippet, a disposable Ed25519 key pair was created inside `$WORK_DIR`, inspected, and removed without touching `~/.ssh/`.

### Common Mistakes

- **Copying the private key instead of `.pub` into GitHub:** Always upload the `.pub` file! GitHub will reject a private key—and if you accidentally paste a private key anywhere public, delete and regenerate a brand-new key pair immediately.
- **Using an HTTPS remote URL after setting up SSH:** Cloning `https://github.com/...` still uses HTTPS! Update an existing repo with `git remote set-url origin git@github.com:<user>/<repo>.git`.
- **Corporate/university firewall blocking port `22`:** GitHub supports SSH over HTTPS port `443` via `ssh.github.com` (configured in `~/.ssh/config`).

---

## G. Practical Exercise

Complete **Exercise 04.7: Practice Key-Pair Generation Safely in a Temp Folder** in [Module 04 Exercises](./exercises/README.md#exercise-047-practice-key-pair-generation-safely-in-a-temp-folder).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| `git@github.com: Permission denied (publickey)` | Public key not added to GitHub, wrong key offered, or `ssh-agent` not loaded | Run `ssh-add -l` to check loaded keys, verify `.pub` matches GitHub Settings, or run `ssh -vT git@github.com` to debug |
| `Bad permissions` on private key (`id_ed25519`) | Private key file permissions are too open | On Unix/Git Bash run `chmod 600 ~/.ssh/id_ed25519` |

---

## I. Knowledge Check

Verify your answers in [Module 04 Answer Key](./exercises/answers.md#ssh-authentication).

1. **Conceptual:** Which file of an SSH key pair (`id_ed25519` vs. `id_ed25519.pub`) do you upload to GitHub, and why must the other file never leave your machine?
2. **Multiple Choice:** Which command tests whether GitHub recognizes your SSH key without cloning or pushing a repo?
   - A) `git test --ssh`
   - B) `ssh -T git@github.com`
   - C) `git remote verify`
   - D) `ssh-keygen --test`
3. **Practical Task:** Generate a disposable Ed25519 key pair inside a temp directory using `-f`, inspect the `.pub` line, and delete the temp directory.

---

## References

- [GitHub Docs — Connecting to GitHub with SSH](https://docs.github.com/en/authentication/connecting-to-github-with-ssh)

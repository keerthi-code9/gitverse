[← Module 03](../03-branching-and-merging/README.md) | **Module 04: GitHub and Remote Repositories** | [Next: Module 05 →](../05-collaboration-and-open-source/README.md)

# Module 04 — GitHub and Remote Repositories

Up to this point, all your commits and branches have lived exclusively on your single machine. This module teaches how Git synchronizes repositories across machines and teams—covering remote-tracking branches, `clone`, `remote`, `push`, `fetch` vs. `pull`, SSH authentication, and the difference between cloning and forking on GitHub.

> **Practice Offline Safely:** Every command demo and exercise in this module can be practiced 100% offline using a local **bare repository** (`git init --bare`) as a simulated GitHub server inside a disposable temporary directory!

---

## Module Learning Objectives

By the end of this module, you will be able to:

- Explain the difference between **local branches** (`refs/heads/*`) and **remote-tracking branches** (`refs/remotes/origin/*`).
- Clone repositories (`git clone`) and manage multiple remotes (`origin`, `upstream`) using `git remote`.
- Upload commits safely with `git push`, and explain why `--force-with-lease` is safer than `--force`.
- Contrast **`git fetch`** vs. **`git pull`**, and **`git push`** vs. **`git fetch`**.
- Configure Ed25519 **SSH authentication** for passwordless, secure communication with GitHub.
- Contrast **`git clone`** vs. **GitHub Fork**, and sync a forked repository with its upstream source.

---

## Lessons

| Lesson | Topic | Core Concepts |
| :--- | :--- | :--- |
| [Local vs. Remote](./local-vs-remote.md) | Distributed Sync Model | Remote-tracking refs (`origin/main`), upstream tracking, sync architecture |
| [git clone](./git-clone.md) | Copying Repositories | Cloning via HTTPS/SSH/local bare repo, `--depth`, `--branch` |
| [git remote](./git-remote.md) | Managing Remotes | `origin`, `upstream`, `add`, `rename`, `set-url`, `show` |
| [git push](./git-push.md) | Uploading History | `-u` upstream setup, non-fast-forward rejection, `--force` vs. `--force-with-lease` |
| [git fetch](./git-fetch.md) | Safe Downloading | Downloading without altering working files, `--prune` |
| [git pull](./git-pull.md) | Fetch + Integrate | `fetch` vs. `pull`, `--ff-only`, `--rebase` |
| [SSH Authentication](./ssh-authentication.md) | Secure Keys | Ed25519 `ssh-keygen`, `ssh-agent`, GitHub SSH setup & testing |
| [Forks and Clones](./forks-and-clones.md) | Multi-Remote Sync | `clone` vs. `fork`, `origin` + `upstream` workflow |

---

## Exercises & Knowledge Checks

- **[Exercises Index](./exercises/README.md)** — Hands-on local bare-remote sync, push, fetch, pull, and fork simulations
- **[Exercise Solutions](./exercises/solutions.md)** — Verified solutions (open after attempting)
- **[Knowledge Check Answer Key](./exercises/answers.md)** — Answers and explanations for Module 04 quizzes

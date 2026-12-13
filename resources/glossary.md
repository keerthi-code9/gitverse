[← Recommended Reading](./recommended-reading.md) | [Resources](./README.md)

# Git & GitHub Glossary

**Annotated Tag**
: A full Git object stored in `.git/objects/` (referenced by `.git/refs/tags/<name>`) containing the tagger's name, email, timestamp, message, optional cryptographic signature, and pointer to the tagged commit. Recommended for software releases.

**Bare Repository**
: A Git repository without a Working Directory (`git init --bare`). Contains only the `.git` database internals; used on servers and shared remote simulations.

**Blob (Binary Large Object)**
: A Git object storing raw file byte contents without filename, permissions, or timestamps.

**Branch**
: A lightweight, movable pointer (`.git/refs/heads/<name>`) referencing a single commit hash in the DAG.

**Cherry-Pick**
: Applying the diff of a single commit from another branch onto current `HEAD` as a brand-new commit (`git cherry-pick`).

**Clone**
: Creating a full local copy of an existing remote repository, including its `.git/` history, branches, and `origin` remote configuration (`git clone`).

**Commit**
: An immutable Git object recording a root tree snapshot, zero or more parent commit hashes, author/committer metadata, and a commit message.

**Content-Addressable Storage**
: A storage model where every object's key (address) is derived from the cryptographic hash (SHA-1 or SHA-256) of its contents.

**DAG (Directed Acyclic Graph)**
: The mathematical graph formed by Git commits pointing backward to parent commits without cycles.

**Detached `HEAD`**
: State in which `.git/HEAD` holds a raw commit hash rather than a symbolic reference (`ref: refs/heads/...`) to a branch.

**Fast-Forward Merge**
: A merge where the target branch has no new commits since the source branch split off, allowing Git to slide the target branch pointer forward without creating a merge commit.

**Fork**
: A server-side copy of another user's or organization's repository created under your own GitHub account.

**`HEAD`**
: Special pointer (`.git/HEAD`) indicating your currently checked-out branch (or commit in detached `HEAD` state).

**Index (Staging Area)**
: Binary file (`.git/index`) between the Working Directory and `HEAD` holding the curated tree entries for the next commit.

**Lightweight Tag**
: A simple ref pointer in `.git/refs/tags/<name>` pointing directly to a commit hash with no extra tag object metadata.

**Merge Base**
: The most recent common ancestor commit shared by two diverged branches.

**Merge Conflict**
: A pause during merging, rebasing, or cherry-picking when two branches modify overlapping lines (or delete/modify the same path), requiring human resolution.

**`origin`**
: Conventional default name for the primary remote repository from which you cloned.

**Pull Request (PR)**
: A GitHub collaboration proposal requesting maintainers to review, validate via CI, and merge changes from one branch (or fork) into a target branch.

**Rebase**
: Replaying commits from one branch sequentially onto a new base commit (`git rebase`), producing new commit hashes and linear history.

**Reflog**
: Local journal (`.git/logs/`) recording every movement of `HEAD` and branch refs on your computer, enabling recovery of reset or deleted commits.

**Remote-Tracking Branch**
: Read-only local bookmark (e.g., `origin/main` in `.git/refs/remotes/origin/main`) recording where a remote branch pointed during your last `fetch` or `push`.

**Reset (`--soft`, `--mixed`, `--hard`)**
: Moving the current branch pointer to a specified commit, optionally resetting `.git/index` (`--mixed`, `--hard`) and overwriting the Working Directory (`--hard`).

**Revert**
: Creating a new forward commit whose diff is the exact inverse of an earlier commit (`git revert`), safely undoing shared history without rewriting hashes.

**SHA-1 / SHA-256**
: Cryptographic hash algorithms used by Git to identify objects (40 hex characters for SHA-1 default; 64 hex characters for SHA-256 repositories).

**Stash**
: Temporarily shelving uncommitted tracked (and with `-u`, untracked) changes onto a local stack (`refs/stash`) to clean the Working Directory.

**Three-Way Merge**
: Combining two diverged branches using three snapshots—their common merge base plus both branch tips—producing a new merge commit with two parents.

**Tree Object**
: A Git object representing a directory, mapping filenames and file modes to blob hashes or nested tree hashes.

**`upstream`**
: Conventional remote name pointing to the original upstream repository when working from a personal fork.

**Working Directory (Working Tree)**
: The checked-out project files and subdirectories on disk where you edit and run code.

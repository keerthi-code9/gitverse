[← Module 04](../README.md) | **Exercises** | [Solutions →](./solutions.md) | [Answer Key](./answers.md)

# Module 04 — Exercises

All remote exercises use a local **bare repository** (`git init --bare`) inside an isolated temporary directory so you can practice safely offline. Clean up the temporary directory when done.

---

## Exercise 04.1: Observe Ahead/Behind Tracking with a Local Bare Remote

- **Difficulty:** Intermediate
- **Scenario:** Watch how `origin/main` and `main` report ahead/behind counts cleanly.
- **Starting Conditions:** Empty temporary directory.
- **Tasks:**
  1. Create `server.git` (`git init --bare -b main server.git`), clone into `dev-a`, make commit `C1`, and `git push -u origin main`.
  2. Make commit `C2` in `dev-a` without pushing yet. Run `git status -sb` and `git branch -vv`.
  3. Push `C2` (`git push`) and verify `git branch -vv` no longer shows `[ahead 1]`.
- **Expected Result:** `dev-a` shows `[ahead 1]` before pushing and matches `origin/main` after pushing.
- **Hints:** `git status -sb` reads tracking info from `.git/refs/remotes/origin/main`.

---

## Exercise 04.2: Clone into Custom Directories and Test Shallow Clone

- **Difficulty:** Intermediate
- **Scenario:** Compare a full clone against a `--depth 1` shallow clone.
- **Starting Conditions:** Bare repo `repo.git` seeded with 3 commits (`C1`, `C2`, `C3`).
- **Tasks:**
  1. Clone `repo.git` normally into `full-copy` and count commits (`git rev-list --count HEAD`).
  2. Clone `file://$WORK_DIR/repo.git` with `--depth 1` into `shallow-copy` and count commits.
- **Expected Result:** `full-copy` reports `3` commits; `shallow-copy` reports `1` commit.
- **Hints:** Note that `--depth` requires `file://` URL syntax for local filesystem paths (otherwise Git ignores `--depth` for local hardlink clones).

---

## Exercise 04.3: Configure and Update `origin` and `upstream` Remotes

- **Difficulty:** Intermediate
- **Scenario:** Practice managing multiple remote URLs without modifying external servers.
- **Starting Conditions:** Disposable local repo `app`.
- **Tasks:**
  1. Create two bare repos `fork.git` and `mainline.git`.
  2. Inside `app`, add `origin` pointing to `fork.git` and `upstream` pointing to `mainline.git`.
  3. Verify with `git remote -v`.
  4. Rename `upstream` to `canonical` (`git remote rename`), then remove `canonical` (`git remote remove`).
- **Expected Result:** `git remote -v` ends showing only `origin`.
- **Hints:** `git remote rename <old> <new>`.

---

## Exercise 04.4: Simulate a Non-Fast-Forward Push Rejection

- **Difficulty:** Intermediate
- **Scenario:** Trigger `[rejected] ... (fetch first)` safely between two clones and resolve it cleanly.
- **Starting Conditions:** `server.git` cloned into `alice` and `bob`, both starting at `C1`.
- **Tasks:**
  1. In `alice`, add `alice.txt`, commit, and `git push origin main`.
  2. In `bob` (without fetching), add `bob.txt`, commit, and run `git push origin main`. Observe rejection.
  3. In `bob`, run `git pull --rebase`, inspect `git log --oneline`, and `git push origin main`.
- **Expected Result:** `bob` integrates `alice`'s commit cleanly and pushes without force.
- **Hints:** Never use `--force` on shared `main`!

---

## Exercise 04.5: Fetch, Inspect, and Prune Stale Branches

- **Difficulty:** Intermediate
- **Scenario:** Download a teammate's new commit and branch deletion without altering your Working Directory.
- **Starting Conditions:** `server.git` cloned into `alice` and `bob`, starting at `C1`.
- **Tasks:**
  1. `alice` creates and pushes `feat/temp`, then deletes it on remote (`git push origin --delete feat/temp`), and pushes `C2` to `main`.
  2. `bob` runs `git fetch origin --prune`.
  3. Verify `bob`'s `git log --oneline main..origin/main` shows `C2` while `bob`'s Working Directory files remain untouched, and `origin/feat/temp` was pruned.
- **Expected Result:** Safe inspection before merging.
- **Hints:** Use `git branch -r` to inspect remote-tracking branches.

---

## Exercise 04.6: Compare `git pull` Merge vs. `git pull --rebase`

- **Difficulty:** Intermediate
- **Scenario:** Reconcile diverged local unpushed work cleanly using `--rebase`.
- **Starting Conditions:** `server.git` cloned into `alice` and `bob` at `C1`.
- **Tasks:**
  1. `alice` pushes `C2` (`alice.txt`).
  2. `bob` commits `C3` (`bob.txt`) locally on `main`.
  3. `bob` runs `git pull --rebase` and inspects `git log --oneline --graph`.
- **Expected Result:** `bob` ends with a straight linear history `C1 <- C2 <- C3'` with zero merge commits.
- **Hints:** Pass `--rebase` explicitly to `git pull`.

---

## Exercise 04.7: Practice Key-Pair Generation Safely in a Temp Folder

- **Difficulty:** Beginner
- **Scenario:** Inspect SSH public/private key output without modifying `~/.ssh/`.
- **Starting Conditions:** Empty temporary directory.
- **Tasks:**
  1. Generate a disposable Ed25519 key pair inside the temp folder (`ssh-keygen -t ed25519 -C "test@example.com" -f "$WORK_DIR/demo_key" -N ""`).
  2. List both generated files and read the `.pub` file.
  3. Identify which file stays secret and which goes into GitHub Settings, then delete the temp directory.
- **Expected Result:** Two files (`demo_key` and `demo_key.pub`) created and cleaned up safely.
- **Hints:** Always pass `-f` into your temp directory so `~/.ssh/` is untouched.

---

## Exercise 04.8: Full Fork + `upstream` Sync Simulation

- **Difficulty:** Intermediate
- **Scenario:** Simulate a contributor keeping a forked `main` in sync with an active upstream project.
- **Starting Conditions:** Empty temporary directory.
- **Tasks:**
  1. Create `upstream.git` with `C1` via a `maintainer` clone.
  2. Bare-clone `upstream.git` into `my-fork.git`.
  3. Clone `my-fork.git` into `local-dev` and add `upstream` pointing to `upstream.git`.
  4. Have `maintainer` push `C2` to `upstream.git`.
  5. From `local-dev`, `git fetch upstream`, fast-forward `main` (`git merge --ff-only upstream/main`), and push to `origin`.
- **Expected Result:** `local-dev`, `my-fork.git`, and `upstream.git` all point to `C2`.
- **Hints:** Check `git remote -v` before fetching.

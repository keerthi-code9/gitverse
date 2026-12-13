[← Module 01](../README.md) | **Exercises** | [Solutions →](./solutions.md) | [Answer Key](./answers.md)

# Module 01 — Exercises

Perform every exercise inside an **isolated temporary directory** (`mktemp -d` in Bash or a unique directory under `[System.IO.Path]::GetTempPath()` in PowerShell) and remove it afterward.

---

## Exercise 01.1: Inspect Blobs, Trees, and Commits

- **Difficulty:** Beginner
- **Scenario:** Prove to yourself that Git stores blobs without filenames and maps filenames inside trees, deduplicating identical file content.
- **Starting Conditions:** An empty temporary directory.
- **Tasks:**
  1. Initialize a Git repo with default branch `main`.
  2. Create two files `a.txt` and `b.txt` with the **exact same** content (`Same content\n`).
  3. Stage and commit both files.
  4. Run `git cat-file -p HEAD^{tree}` and compare the blob hashes listed for `a.txt` and `b.txt`.
  5. Inspect the commit object using `git cat-file -p HEAD`.
- **Expected Result:** Both `a.txt` and `b.txt` point to the **exact same** blob hash in the tree object.
- **Hints:** Use `git cat-file -t <hash>` to verify object types.

---

## Exercise 01.2: Explore `.git/` and Compare Standard vs. Bare Repos

- **Difficulty:** Beginner
- **Scenario:** Compare the directory structure of a standard working repository against a bare repository.
- **Starting Conditions:** An empty temporary directory.
- **Tasks:**
  1. Inside your temp folder, create `work-repo` (`git init -b main work-repo`) and `server-repo.git` (`git init --bare -b main server-repo.git`).
  2. List the contents of `work-repo/.git/` and `server-repo.git/`.
  3. Try running `git status` inside `server-repo.git` and observe Git's message.
- **Expected Result:** `server-repo.git` holds the database files directly at its root without a working tree, so `git status` refuses to run inside it.
- **Hints:** `git status` requires a working tree.

---

## Exercise 01.3: Observe All Four File States

- **Difficulty:** Beginner
- **Scenario:** Observe how `git status -s` encodes Untracked, Unmodified, Modified, and Staged states simultaneously.
- **Starting Conditions:** A fresh disposable repo with one committed file `tracked.txt`.
- **Tasks:**
  1. Create a second committed file `clean.txt`.
  2. Modify `tracked.txt` without running `git add`.
  3. Create `new_staged.txt` and run `git add new_staged.txt`.
  4. Create `untracked.txt` and do **not** run `git add`.
  5. Run `git status -s` and record what each symbol means.
- **Expected Result:** `git status -s` displays `A  new_staged.txt`, ` M tracked.txt`, and `?? untracked.txt` (and hides `clean.txt` because it is unmodified).
- **Hints:** Compare column 1 (index vs. `HEAD`) and column 2 (working tree vs. index).

---

## Exercise 01.4: Inspect `.git/index` and Stage Selectively

- **Difficulty:** Beginner
- **Scenario:** Verify that `git add` updates `.git/index` and writes a blob before any commit happens.
- **Starting Conditions:** Fresh disposable repo with an initial commit containing `README.md`.
- **Tasks:**
  1. Create `stage_me.txt` (`staged text`) and `keep_local.txt` (`local draft`).
  2. Stage only `stage_me.txt`.
  3. Run `git ls-files --stage` and locate `stage_me.txt`'s blob hash.
  4. Run `git cat-file -p <blob-hash>` to prove the blob already exists in `.git/objects/` before committing.
- **Expected Result:** `stage_me.txt` appears in `git ls-files --stage` and its content is readable via `git cat-file -p`.
- **Hints:** Copy the 40-character hash from the second column of `git ls-files --stage`.

---

## Exercise 01.5: Trace `HEAD` and `.git/refs/heads/main` Across Commits

- **Difficulty:** Beginner
- **Scenario:** Watch how `.git/HEAD` and `.git/refs/heads/main` change across two commits.
- **Starting Conditions:** Empty temporary directory.
- **Tasks:**
  1. Initialize a repo on `main`. Check if `.git/refs/heads/main` exists yet.
  2. Create commit 1 (`first.txt`) and read `.git/HEAD` and `.git/refs/heads/main`.
  3. Create commit 2 (`second.txt`) and read `.git/HEAD` and `.git/refs/heads/main` again.
  4. Verify via `git cat-file -p HEAD` that commit 2's `parent` equals commit 1's hash.
- **Expected Result:** `.git/HEAD` stays `ref: refs/heads/main`, while `.git/refs/heads/main` updates from commit 1's hash to commit 2's hash.
- **Hints:** Before the first commit, `refs/heads/main` does not exist yet ("unborn branch").

---

## Exercise 01.6: Two-Commit Separation Challenge

- **Difficulty:** Beginner
- **Scenario:** You edited both `config.json` and `notes.md` during one coding session, but they belong to two separate logical changes.
- **Starting Conditions:** Disposable repo with an initial commit containing `config.json` (`{"port": 3000}`) and `notes.md` (`# Notes`).
- **Tasks:**
  1. Modify both `config.json` (change port to `8080`) and `notes.md` (add `Meeting at 3pm`).
  2. Inspect `git status -s` and `git diff`.
  3. Stage and commit **only** `config.json` (`Update server port to 8080`).
  4. Confirm `notes.md` is still modified in Working Directory, then stage and commit `notes.md` (`Add team meeting reminder`).
  5. Verify `git status` is clean and `git log --oneline` shows 3 commits.
- **Expected Result:** Clean working tree with two distinct, focused commits.
- **Hints:** Stage a single file with `git add config.json` instead of `git add .`.

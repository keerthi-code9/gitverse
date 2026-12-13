[← Exercises](./README.md) | [Module 01](../README.md) | [Solutions](./solutions.md)

# Module 01 — Knowledge Check Answer Key

---

## Lesson 01 — How Git Works

1. **Conceptual:** Git stores **one** blob object. Blobs store raw file bytes only (not filenames or paths), so identical contents produce the exact same hash and are deduplicated automatically.
2. **Multiple Choice:** **B** — Tree objects store filenames, file modes, and pointers to blobs or subtrees.
3. **Multiple Choice:** **B** — Commits point backward to parent commit hashes (directed) and cannot point in loops (acyclic).
4. **Practical Task:** Verified when `git cat-file -p HEAD` shows `tree ...` and `git cat-file -p HEAD^{tree}` lists `100644 blob ... <filename>`.

---

## Lesson 02 — Repositories

1. **Conceptual:** Remote hosts do not edit checked-out working files on the server; bare repositories omit the working tree to save space and prevent working-directory conflicts during pushes.
2. **Multiple Choice:** **B** — `.git/HEAD` points to the current branch reference (or a detached commit hash).
3. **Multiple Choice:** **B** — Working files remain on disk, but `.git/` holds the entire commit history, branches, tags, and config.
4. **Practical Task:** `.git/HEAD` contains `ref: refs/heads/main`.

---

## Lesson 03 — Working Directory

1. **Conceptual:** There are no untracked, modified, or staged changes; the Working Directory, Staging Area, and `HEAD` all match.
2. **Multiple Choice:** **C** — `??` denotes an untracked file.
3. **Multiple Choice:** **A** — Saving in an editor changes only the Working Directory on disk.
4. **Practical Task:** `git status -s` shows ` M <modified-file>` and `A  <staged-file>`.

---

## Lesson 04 — Staging Area

1. **Conceptual:** Git writes a compressed blob object for the file's current contents into `.git/objects/` and updates `.git/index` with the file path, mode, stat cache, and new blob hash.
2. **Multiple Choice:** **B** — `git diff --staged` (synonym `--cached`) compares `.git/index` against `HEAD`.
3. **Multiple Choice:** **B** — Selective staging keeps unrelated or unfinished work out of the commit.
4. **Practical Task:** `git ls-files --stage` prints `<mode> <hash> <stage>\t<path>`.

---

## Lesson 05 — Commits

1. **Conceptual:** `.git/HEAD` continues pointing to `ref: refs/heads/main`, while `.git/refs/heads/main` updates to contain the new commit's hash.
2. **Multiple Choice:** **B** — A root commit has no parent pointer.
3. **Multiple Choice:** **C** — Specific, imperative subject line explaining what the change does.
4. **Practical Task:** Verified when `.git/refs/heads/main` changes to the second commit's hash.

---

## Lesson 06 — Git Workflow

1. **Conceptual:** `git diff` compares the Working Directory against the Staging Area; once all edits are staged, those two areas are identical.
2. **Multiple Choice:** **C** — `git diff HEAD` compares the Working Directory directly against `HEAD`.
3. **Multiple Choice:** **B** — Inspect (`git status`), stage (`git add`), verify (`git diff --staged`), then commit (`git commit`).
4. **Practical Task:** Verified when `git log --oneline` shows the two focused commits and `git status` reports a clean working tree.

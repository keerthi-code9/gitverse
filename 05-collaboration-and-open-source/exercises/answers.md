[← Exercises](./README.md) | [Module 05](../README.md) | [Solutions](./solutions.md)

# Module 05 — Knowledge Check Answer Key

---

## Team Workflows

1. **Conceptual:** Continuous web deployments happen directly from `main` without maintaining parallel `develop` and `release/*` branches, reducing merge friction while keeping `main` deployable via short-lived PRs and CI.
2. **Multiple Choice:** **B** — Trunk-Based Development.
3. **Practical Task:** Completed cleanly with `git merge --no-ff` followed by local `-d` and remote `--delete`.

---

## GitHub Issues

1. **Conceptual:** Checking and discussing in an Issue avoids duplicate effort, confirms maintainers want the change, and agrees on design before writing code.
2. **Multiple Choice:** **B** — `Fixes #18`.
3. **Practical Task:** Templates request target file/section, description of current vs. expected behavior, and reproduction/verification details.

---

## Pull Requests

1. **Conceptual:** Closing and reopening destroys inline review threads, approval history, and discussion context; pushing to the same branch updates the existing PR automatically.
2. **Multiple Choice:** **B** — Squash and merge.
3. **Practical Task:** Template requires a summary, type of change, link checks, Mermaid validation, separate solutions, and script safety verification.

---

## Code Reviews

1. **Conceptual:** `main...feat` diffs `feat` against the **merge base** of `main` and `feat`, showing only the PR's actual changes without noise from newer commits on `main`.
2. **Multiple Choice:** **B** — Signals the suggestion is minor/optional and non-blocking.
3. **Practical Task:** Verified when `git diff main...feat` excludes `C2` on `main`.

---

## Branch Protection

1. **Conceptual:** A single accidental `git push --force origin main` can overwrite shared commits for the entire team; protection rules stop human errors at the server boundary.
2. **Multiple Choice:** **B** — Automatically requests PR reviews from designated owners for matching file paths.
3. **Practical Task:** Verified with valid path-to-team mappings in `CODEOWNERS` syntax.

---

## Conventional Commits

1. **Conceptual:** Deterministic prefixes map commit types directly to version increments (`fix:` → PATCH, `feat:` → MINOR, `!` / `BREAKING CHANGE:` → MAJOR) and generate release notes automatically.
2. **Multiple Choice:** **B** — `feat(api)!: remove deprecated XML response format`.
3. **Practical Task:** Example: `fix(auth): prevent crash on empty login input`.

---

## Contributing to Open Source

1. **Conceptual:** `CONTRIBUTING.md` specifies setup, testing, formatting, and PR rules so your contribution aligns with project standards and passes review smoothly.
2. **Multiple Choice:** **B** — Mixing PR commits onto fork `main` causes divergence and clutter across future PRs.
3. **Practical Task:** Examples from GitVerse's `CONTRIBUTING.md`: follow the 9-part lesson template, label `Representative Output`, keep solutions separate, keep scripts sandboxed in temp dirs.

[← Branch Protection](./branch-protection.md) | [Module 05](./README.md) | [Next: Contributing to Open Source →](./contributing-to-open-source.md)

# Conventional Commits

## A. Learning Objectives

After completing this lesson, you will be able to:

- Write commit messages following the **Conventional Commits** specification (`<type>[optional scope]: <description>`).
- Choose accurate commit types (`feat`, `fix`, `docs`, `refactor`, `test`, `chore`, `ci`, `build`, `perf`).
- Indicate breaking changes properly (`!` or `BREAKING CHANGE:` footer) and explain how Conventional Commits map directly to **Semantic Versioning (SemVer)**.

---

## B. Prerequisites

- [Module 01 — Commits](../01-git-fundamentals/05-commits.md)

---

## C. Conceptual Explanation

### What Are Conventional Commits?

**Conventional Commits** is a lightweight, human- and machine-readable convention layered on top of standard Git commit messages:

```text
<type>[optional scope]: <description>

[optional body]

[optional footer(s)]
```

Examples:
- `feat(auth): add OAuth2 PKCE login flow`
- `fix(parser): handle trailing commas in JSON input`
- `docs(readme): add Windows PowerShell setup instructions`
- `feat(api)!: rename /v1/users endpoint to /v2/accounts`

### Why Teams Use It

1. **Instant scanability:** Reading `git log --oneline` immediately distinguishes bug fixes from new features and documentation updates.
2. **Automated CHANGELOG generation:** Release tools parse `feat:` and `fix:` commits directly into structured release notes.
3. **Automated Semantic Versioning (`MAJOR.MINOR.PATCH`):**
   - `fix:` → bumps **PATCH** (`1.2.0` → `1.2.1`)
   - `feat:` → bumps **MINOR** (`1.2.0` → `1.3.0`)
   - `BREAKING CHANGE:` (or `!` after type/scope) → bumps **MAJOR** (`1.2.0` → `2.0.0`)

---

## D. Internal Working

Git itself treats commit messages as plain UTF-8 text inside the commit object—it does not validate Conventional Commits syntax natively. Instead, teams enforce or consume it via:
- **Client-side Git hooks** (`commit-msg` hook, e.g., `commitlint`),
- **CI checks** validating PR titles/commits, and
- **Release automation** (such as `release-please` or `semantic-release`) reading `git log` between tags.

---

## E. Visual Explanation

```mermaid
flowchart LR
    C1["fix(cart): prevent negative quantity"] -->|"Automates"| P["PATCH bump (+0.0.1) + Bug Fixes section"]
    C2["feat(search): add fuzzy filter"] -->|"Automates"| M["MINOR bump (+0.1.0) + Features section"]
    C3["feat(api)!: drop legacy v1 auth"] -->|"Automates"| J["MAJOR bump (+1.0.0) + Breaking Changes section"]
```

---

## F. Command Demonstrations

### Common Types Reference

| Type | Meaning | SemVer Impact |
| :--- | :--- | :--- |
| `feat` | A new feature for users | **MINOR** |
| `fix` | A bug fix | **PATCH** |
| `docs` | Documentation changes only | None |
| `style` | Formatting/whitespace (no logic change) | None |
| `refactor` | Code restructuring without bug fix or feature | None |
| `perf` | Performance improvement | Usually PATCH |
| `test` | Adding or updating tests | None |
| `build` / `ci` | Build system, dependencies, or CI workflows | None |
| `chore` | Maintenance tasks not modifying src/test | None |

### Reproducible Example (Disposable Directory)

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init -b main
printf 'v1\n' > app.py && git add app.py && git commit -m "feat(core): initialize app skeleton"
printf 'v1.1\n' > app.py && git add app.py && git commit -m "fix(core): guard empty input"
printf '# Docs\n' > README.md && git add README.md && git commit -m "docs: document CLI usage"
git log --oneline
cd ~ && rm -rf "$WORK_DIR"
```

**Representative Output:**

```text
9a1b2c3 (HEAD -> main) docs: document CLI usage
4d5e6f7 fix(core): guard empty input
1c2d3e4 feat(core): initialize app skeleton
```

### Common Mistakes

- **Using `feat:` for internal refactoring or docs:** Artificially inflates MINOR version numbers and pollutes user-facing release notes.
- **Capitalizing or ending description with a period inconsistently:** Conventional Commits descriptions typically use lowercase imperative phrasing without a trailing period (e.g., `fix: trim trailing whitespace`).

---

## G. Practical Exercise

Complete **Exercise 05.6: Rewrite Vague Messages into Conventional Commits** in [Module 05 Exercises](./exercises/README.md#exercise-056-rewrite-vague-messages-into-conventional-commits).

---

## H. Troubleshooting

| Symptom | Cause | Safe Resolution |
| :--- | :--- | :--- |
| CI `commitlint` fails on your PR | Commit message or PR title doesn't match `<type>: <subject>` | If PR uses **Squash and merge**, ensure the PR title follows Conventional Commits; or reword local unpushed commits with `git commit --amend` / `git rebase -i` |

---

## I. Knowledge Check

Verify your answers in [Module 05 Answer Key](./exercises/answers.md#conventional-commits).

1. **Conceptual:** How do Conventional Commits help automate Semantic Versioning (`MAJOR.MINOR.PATCH`)?
2. **Multiple Choice:** Which commit header signals a **MAJOR** breaking change?
   - A) `fix(ui): align button padding`
   - B) `feat(api)!: remove deprecated XML response format`
   - C) `docs(api): update changelog`
   - D) `chore: upgrade dev linter`
3. **Practical Task:** Convert `"fixed the bug where login crashed"` into a properly scoped Conventional Commit message.

---

## References

- [Conventional Commits Specification v1.0.0](https://www.conventionalcommits.org/en/v1.0.0/)
- [Semantic Versioning 2.0.0](https://semver.org/)

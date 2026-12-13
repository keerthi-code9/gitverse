# Contributing to GitVerse

Thank you for helping make **GitVerse** a clearer, more accurate, and more practical resource for learners everywhere!

Please review our [Code of Conduct](./CODE_OF_CONDUCT.md) before participating.

---

## Ways to Contribute

1. **Fix technical inaccuracies** — Flag outdated Git syntax, incorrect internals explanations, or unclear warnings.
2. **Improve clarity & beginner accessibility** — Simplify confusing phrasing or add helpful analogies without sacrificing technical accuracy.
3. **Add or refine exercises** — Contribute new hands-on challenges, hints, and verified solutions.
4. **Enhance visual diagrams** — Improve Mermaid diagrams so they render cleanly on GitHub and accurately reflect Git's behavior.
5. **Fix broken links or formatting** — Repair relative paths, typos, or Markdown lint issues.

---

## Documentation & Technical Standards

When creating or editing lessons, please follow these rules:

- **Follow the Lesson Template:** Major lessons must include Learning Objectives, Prerequisites, Conceptual Explanation, Internal Working, Visual Explanation, Command Demonstrations, Practical Exercise, Troubleshooting, Knowledge Check, and References.
- **Label Representative Outputs:** Commit hashes, timestamps, and paths differ across systems. Never imply that a generated SHA-1 hash is identical across runs; label example outputs as `Representative Output`.
- **Keep Solutions Separate:** Never place exercise solutions or quiz answers immediately below the challenge in the same section. Put them in the module's `exercises/solutions.md` or `exercises/answers.md` (or `practice-lab/solutions/`).
- **Safe Scripts Only:** Any setup script (Bash `.sh` or PowerShell `.ps1`) MUST:
  - Operate exclusively inside an isolated temporary directory (e.g., `mktemp -d` or `[System.IO.Path]::GetTempPath()`).
  - Never modify the user's global Git config (`git config --global`).
  - Never run destructive commands outside the disposable directory.
  - Clearly document the supported OS/shell and cleanup instructions.
- **Verify Official Sources:** Only cite official Git (`https://git-scm.com/docs/...`) or GitHub (`https://docs.github.com/...`) documentation URLs that you have verified.
- **Valid Mermaid Syntax:** Test diagrams in GitHub Markdown preview or Mermaid Live Editor. Quote labels containing parentheses, brackets, or special characters (e.g., `A["Working Tree (Modified)"]`), and avoid raw HTML tags inside Mermaid node labels.

---

## Pull Request Workflow

1. **Fork** this repository and **clone** your fork locally.
2. Create a descriptive branch from `main` (e.g., `docs/clarify-rebase-onto`, `fix/broken-link-module-04`, `feat/add-bisect-exercise`).
3. Make your changes and verify all relative Markdown links and Mermaid diagrams.
4. If modifying a practice script, run it inside an isolated temporary directory and clean up afterward.
5. Commit using [Conventional Commits](./05-collaboration-and-open-source/conventional-commits.md) style (e.g., `docs(03): clarify three-way merge diagram`).
6. Push to your fork and open a Pull Request using the repository's [Pull Request Template](./.github/pull_request_template.md).

---

## Need Help?

Open an issue using the appropriate template in `.github/ISSUE_TEMPLATE/` and describe what you'd like to improve or clarify.

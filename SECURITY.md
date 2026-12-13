# Security Policy

## Scope of Security Concerns in GitVerse

GitVerse is an educational repository containing Markdown documentation and disposable practice setup scripts (Bash and PowerShell). While GitVerse does not run a production web service, security still matters—especially for learners running scripts locally.

Relevant security issues include:

- **Unsafe practice scripts** that could modify files outside an isolated temporary directory, alter global Git settings, or behave destructively on a learner's real repository.
- **Command-injection or path-traversal flaws** in helper or validation scripts.
- **Dangerous or misleading advice** in documentation (for example, failing to warn about secret rotation or shared-history rewrites).
- **Accidentally committed secrets or tokens** in the repository history.

---

## Reporting a Vulnerability

**Please do not open a public GitHub issue for sensitive security vulnerabilities** (such as a script bug that could cause data loss on a user's machine or an exposed credential).

Instead:

1. If GitHub Private Vulnerability Reporting is enabled on the repository, use **Security → Advisories → Report a vulnerability**.
2. Otherwise, contact the repository maintainers privately through the maintainer contact listed in the repository profile.

Please include:

- File path(s) affected.
- Operating system, shell, and Git version (`git --version`).
- Minimal steps to reproduce the issue inside a disposable environment.
- Suggested remediation if you have one.

---

## Educational Security Principles Enforced in GitVerse

1. **Never commit real credentials.** Practice scenarios involving exposed secrets use clearly synthetic dummy tokens (e.g., `EXAMPLE_DUMMY_TOKEN_DO_NOT_USE`) that cannot authenticate anywhere.
2. **History rewriting is never enough for leaked secrets.** Any lesson covering leaked credentials emphasizes immediate **revocation and rotation** first, before history cleanup.
3. **Practice scripts are sandboxed.** Scripts create isolated temporary directories and verify they are inside the temporary workspace before running Git operations.

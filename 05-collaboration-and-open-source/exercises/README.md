[← Module 05](../README.md) | **Exercises** | [Solutions →](./solutions.md) | [Answer Key](./answers.md)

# Module 05 — Exercises

---

## Exercise 05.1: Choose the Right Team Workflow

- **Difficulty:** Intermediate
- **Scenario:** Advise three engineering teams on selecting a Git workflow.
- **Starting Conditions:** Review [Team Workflows](../team-workflows.md).
- **Tasks:** Recommend the best workflow (and explain 1 trade-off) for each team:
  1. **Team A:** 4-person web startup deploying to production 5 times a day.
  2. **Team B:** Public open-source CLI library maintained by 3 core maintainers and 200 external contributors.
  3. **Team C:** Mobile/desktop enterprise software shipping scheduled quarterly versions (`v2.0`, `v2.1`) requiring hotfixes on older releases.
- **Expected Result:** Clear workflow selection + rationale for all three scenarios.
- **Hints:** Match release cadence and trust boundaries to workflow overhead.

---

## Exercise 05.2: Draft a Reproducible Issue & Linked Commit Message

- **Difficulty:** Beginner
- **Scenario:** A user reports a crash when running `parse.py` on an empty file.
- **Starting Conditions:** None.
- **Tasks:**
  1. Draft a concise GitHub Issue body containing Title, Environment, Steps to Reproduce, Expected Behavior, and Actual Behavior.
  2. Write a Conventional Commit message (`fix(...)`) that references and closes Issue `#15` upon merge.
- **Expected Result:** Complete bug report + properly formatted closing commit message (`Fixes #15`).
- **Hints:** See `.github/ISSUE_TEMPLATE/technical-correction.md` for inspiration.

---

## Exercise 05.3: Simulate a PR Update & Compare Squash vs. Merge Commit

- **Difficulty:** Intermediate
- **Scenario:** Practice pushing review fixes to an open PR branch and comparing `--no-ff` vs. `--squash` merges locally.
- **Starting Conditions:** Bare `origin.git` cloned into `dev` with `C1` on `main`.
- **Tasks:**
  1. Create `feat/greeting`, make 2 commits (`WIP add greet`, `fix typo`), and push to `origin`.
  2. Simulate reviewer feedback by adding commit 3 (`docs: add docstring`) and pushing to `feat/greeting`.
  3. On `main`, test `git merge --squash feat/greeting` followed by `git commit -m "feat: add greeting (#1)"`, and view `git log --oneline`.
- **Expected Result:** `main` displays a single clean squashed commit instead of WIP noise.
- **Hints:** `git merge --squash` stages the combined diff without creating a commit automatically—you run `git commit` afterward.

---

## Exercise 05.4: Perform a Structured Self-Review and Draft Constructive Review Comments

- **Difficulty:** Intermediate
- **Scenario:** Review a simulated teammate branch `feat/discount` against `main` using `git diff main...feat/discount`.
- **Starting Conditions:** Disposable repo where `main` has `C1` (`price = 100`) and `C2` (`README.md`), while `feat/discount` adds `def discount(p, pct): return p - pct` (bug: subtracts flat `pct` instead of percentage `p * pct / 100`) plus missing tests.
- **Tasks:**
  1. Run `git diff main...feat/discount` (three dots) so `C2` doesn't clutter the diff.
  2. Write two constructive review comments: one blocking bug comment and one optional `nit:` comment.
- **Expected Result:** Clear diff inspection and respectful, actionable review feedback.
- **Hints:** Critique the logic, explain *why*, and suggest a test case.

---

## Exercise 05.5: Design a Branch Protection Policy & `CODEOWNERS` File

- **Difficulty:** Intermediate
- **Scenario:** Secure a 6-person team repository against accidental broken merges to `main`.
- **Starting Conditions:** Review [Branch Protection](../branch-protection.md).
- **Tasks:**
  1. List 5 branch protection settings you would enable on `main`.
  2. Write a 4-line `.github/CODEOWNERS` file assigning `@org/frontend` to `/web/`, `@org/backend` to `/api/`, and `@org/security` to `SECURITY.md`.
- **Expected Result:** Complete protection checklist and valid `CODEOWNERS` snippet.
- **Hints:** Don't forget blocking force pushes and requiring CI checks.

---

## Exercise 05.6: Rewrite Vague Messages into Conventional Commits

- **Difficulty:** Beginner
- **Scenario:** Clean up sloppy commit messages before adopting automated changelog generation.
- **Starting Conditions:** None.
- **Tasks:** Rewrite each message into valid Conventional Commits format (`<type>[scope]: <description>`):
  1. `"fixed login crash when email is blank"`
  2. `"added dark mode toggle to settings page"`
  3. `"updated installation steps in README"`
  4. `"changed API response field name from userId to accountId (breaks v1 clients)"`
- **Expected Result:** Four valid Conventional Commit messages including proper `!` / `BREAKING CHANGE:` notation on #4.
- **Hints:** Use `fix`, `feat`, `docs`, and `!`.

---

## Exercise 05.7: Full Offline Open-Source Contribution Simulation

- **Difficulty:** Intermediate
- **Scenario:** Simulate contributing to an unfamiliar repo using `upstream.git`, `fork.git`, and a local clone.
- **Starting Conditions:** Empty temporary directory.
- **Tasks:**
  1. Set up `upstream.git` (`C1` on `main`), bare-clone to `fork.git`, and clone `fork.git` locally with `upstream` added.
  2. Sync `main` with `upstream/main`, create branch `docs/fix-example`, add a commit fixing `README.md`, and push to `origin`.
  3. Simulate the maintainer merging `docs/fix-example` into `upstream.git`, then sync your local `main` and delete `docs/fix-example`.
- **Expected Result:** Clean cycle from branch creation to post-merge cleanup.
- **Hints:** `git push -u origin docs/fix-example`.

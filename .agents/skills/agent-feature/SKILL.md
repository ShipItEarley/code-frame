---
name: agent-feature
description: Run one prepared local issue autonomously inside a supervised boundary. Creates an isolated worktree, performs research, delegates specialist agents, implements with evidence-first TDD, verifies, reviews, and stops for human shipping approval.
argument-hint: run <issue-slug-or-path>
---

# Agent Feature Workflow

Executes ONE prepared local issue autonomously, with durable evidence and a hard stop before shipping.

Primary interface:

```text
/agent-feature run <issue-slug-or-path>
```

This is the autonomous counterpart to `/feature`. Keep `/feature` as the manual workflow.

## Working Files

- Pointer/status file: `@context/current-agent-run.md`
- Durable run folder: `@context/agent-runs/{timestamp}-{issue-slug}/`

Each run folder must contain:

- `run.md` — issue, worktree path, branch, status, risk, shipping target
- `research.md` — official-docs-first research, broad scan notes, citations
- `plan.md` — slices, agent assignments, scope decisions
- `verification.md` — commands, results, QA observations, screenshots for UI work
- `review.md` — independent reviewer verdict and blocking/non-blocking findings

Interrupted runs are not resumed. A new `/agent-feature run` starts fresh and preserves the previous run folder.

## Task

Execute the requested action: `$ARGUMENTS`

If no action is provided, show:

```text
Usage: /agent-feature run <issue-slug-or-path>
```

## Hard Rules

- Accept only prepared local issues from `context/issues/`; refuse ad-hoc descriptions.
- No commits happen before explicit chat approval.
- Never include AI attribution in commits, PR bodies, or artifacts.
- Read commands from `AGENTS.md`'s `## Project Commands` section. Never hardcode test, build, lint, typecheck, or dev commands.
- Dependency changes require explicit permission in the issue's `Allowed Side Effects`.
- Migrations or schema changes require issue permission, rollback notes, and high-risk final approval.
- Secrets, `.env` files, credentials, tokens, or sensitive generated files must be removed from the diff and escalated before approval.
- Use bounded retries: allow 2 focused fix attempts per failure class, then stop with diagnosis, evidence, and a recommendation.

## Run Action

### 1. Resolve and validate the issue

For `/agent-feature run <issue-slug-or-path>`:

1. Resolve the argument to a file under `context/issues/`.
   - Accept an exact path under `context/issues/`.
   - Accept a filename or slug only if it uniquely resolves to one issue file.
   - Refuse text that does not resolve to a prepared local issue.
2. Validate the issue is agent-ready:
   - `## Goal` is populated.
   - `## Non-Goals` is populated or explicitly `N/A`.
   - `## Acceptance Criteria` has 1-7 individually testable checkbox criteria.
   - `## Test Plan` is populated or marks entries `N/A` with reasons.
   - `## Agent Readiness` is present with:
     - `Risk Class`: `low`, `medium`, or `high`
     - `Allowed Side Effects`: dependencies, migrations, network calls, external services
     - `Autonomous QA Expectations`: browser/API/manual evidence requirements
     - `Partial Completion Policy`: criteria that may ship separately if the issue is too large
   - Dependencies listed in `Blocked by` are complete.
3. Inspect repo state with `git status --short`.
   - Continue automatically only when the repo is clean or dirty files are clearly unrelated generated/local noise.
   - Ask case-by-case if dirty repo state could affect the run.
4. Determine default shipping target:
   - Default: PR mode.
   - Direct-to-main is allowed only after explicit final approval.

If validation fails, stop before creating a worktree and explain the missing fields.

### 2. Create the run ledger

Create `context/agent-runs/{timestamp}-{issue-slug}/` and initialize all required files.

Update `context/current-agent-run.md` with:

- Run folder
- Issue file
- Worktree path
- Branch
- Status
- Started timestamp
- Latest gate reached

Use status values:

```text
validating | researching | planning | implementing | verifying | reviewing | awaiting_approval | partial | failed | shipped
```

### 3. Create an isolated worktree

Create one branch and one worktree per issue. Prefer:

```text
agent/{type}/{issue-slug}
```

If the issue has no clear type, use `agent/feat/{issue-slug}`.

Place the worktree outside the main checkout in a predictable sibling directory, such as:

```text
../{repo-name}-worktrees/{timestamp}-{issue-slug}
```

Record the exact branch and worktree path in `run.md` and `current-agent-run.md`.

### 4. Always run research first

Always run a short research pass first, before implementation.

Research order:

1. Official docs, changelogs, standards, source repos, and local project docs.
2. Source code and existing tests in the target project.
3. Broader web/community sources only for practical gotchas.

Write `research.md` with:

- Questions investigated
- Relevant local files inspected
- External citations for any fact that affects implementation
- Security, dependency, migration, or compatibility notes
- Unknowns and assumptions

If internet is unavailable, document the attempted research and proceed only when local docs/source are enough for the issue risk class.

### 5. Plan slices and agent assignments

Write `plan.md` before code changes.

Include:

- 1-5 vertical slices, each independently testable
- Files or modules likely to change
- Test evidence expected per slice
- Specialist agent assignments
- Scope decisions and rejected work
- Partial completion fallback, if needed

Use conservative parallelism:

- Research, exploration, QA, and review may run in parallel when independent.
- Implementation writes stay owned by one dev agent unless scopes are clearly disjoint.
- If multiple dev agents write code, assign disjoint file/module ownership and warn them they are not alone in the codebase.

Specialist roles:

- Research agent: current docs, APIs, dependency/security context.
- Dev agent: implementation and tests.
- QA agent: command, browser, screenshot, or API verification.
- Reviewer agent: adversarial code review.

### 6. Evidence-first TDD

Disposable exploration is allowed, but tracked behavior changes require TDD.

For each slice:

1. RED: write a focused failing test or verification harness for the intended behavior.
2. Verify RED: run the narrow command from `AGENTS.md` and record the expected failure in `verification.md`.
3. GREEN: implement the smallest change that passes.
4. Verify GREEN: rerun the narrow command and record the passing result.
5. Refactor only while tests stay green.

If a behavior cannot be tested automatically, document why in `verification.md` and replace the RED step with the smallest repeatable manual/API/browser evidence that proves the pre-change failure.

### 7. Verify and QA

Run every applicable command declared in `AGENTS.md`:

- Test single-file/narrow commands for changed behavior
- Test full suite
- Build
- Lint
- Typecheck

Mark commands as `N/A` only with a concrete reason.

QA agent must verify the issue against acceptance criteria and return one of:

```text
PASS | FAIL
```

For UI changes, include desktop and mobile screenshots in the run folder and link them from `verification.md`. If screenshots are unavailable, document the reason.

### 8. Independent review

Reviewer agent must review the final diff against:

- Issue goal, non-goals, acceptance criteria
- Test quality and evidence
- Scope creep
- Security and secret exposure
- Dependency/migration permissions
- Rollback notes

Reviewer returns one of:

```text
READY | BLOCKED
```

Write the verdict, blocking findings, and non-blocking findings to `review.md`.

### 9. Handle failures and oversized scope

On QA failure, reviewer BLOCKED, command failure, or implementation failure:

1. Try up to 2 focused fixes for that failure class.
2. Record each attempt and result in `verification.md` or `review.md`.
3. If still failing, stop with status `failed`.
4. Preserve the worktree and run folder.

If the issue is too large:

1. Finish the smallest useful vertical subset when possible.
2. Mark the run status `partial`.
3. Draft follow-up local issue files for unsatisfied criteria.
4. Do not claim the original issue is complete.

### 10. Approval gate

Before asking for approval, all blocking gates must pass:

- Issue validates.
- Research is recorded.
- Plan is recorded.
- Tests/build/lint/typecheck declared by project commands pass or are explicitly `N/A`.
- QA agent returns PASS.
- Reviewer agent returns READY.
- UI changes include desktop and mobile screenshots or a documented reason they were unavailable.
- Secret/sensitive-file scan is clean or escalated.
- Dependency and migration changes are explicitly permitted by the issue.

Then stop in chat with an evidence packet:

- Issue and branch
- Worktree path
- Risk class
- Shipping target
- Summary of changes
- Verification results
- QA verdict
- Review verdict
- Screenshots, if relevant
- Any residual risks

Ask for explicit approval before committing, pushing, merging, opening a PR, or cleaning up the worktree.

### 11. Shipping after approval

Only after explicit chat approval:

1. Commit using Conventional Commits mapped from the issue type.
2. Default shipping target is PR mode.
3. Direct-to-main requires explicit direct-to-main approval.
4. Push once.
5. If PR mode, create a PR with the evidence packet. Do not include AI attribution.
6. If shipped successfully, clean up the worktree and mark `run.md` and `current-agent-run.md` as `shipped`.

Failed or unapproved runs preserve their worktree and run artifacts.

## Optional Guardrails

Where a target project supports hooks or check scripts, prefer deterministic enforcement for:

- Blocking AI attribution in commits and PR bodies
- Detecting secrets or `.env` files
- Preventing unapproved commits
- Verifying required evidence files exist before shipping

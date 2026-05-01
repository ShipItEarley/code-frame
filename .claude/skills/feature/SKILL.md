---
name: feature
description: Manage the lifecycle of a single feature/issue from local spec to merge. Sub-actions load, validate, start, test, review, explain, complete, sync-github, retro. Working file is @context/current-feature.md.
argument-hint: load|validate|start|test|review|explain|complete|sync-github|retro [args]
---

# Feature Workflow

Executes ONE issue at a time, end-to-end, from a local issue spec to a merged feature.

## Working File

`@context/current-feature.md`

This file is **transient** — reset by `/feature complete`. Durable history goes to `@context/history/history.md`.

## Pipeline

`load` → (`validate`) → `start` → `test` → `review` → `explain` → `complete` → `sync-github` → `retro`

- `validate` runs automatically inside `start` (and is independently callable to check readiness without committing).
- `start` enters the TDD slice loop and writes checkpoints between slices. `/clear` and re-run `/feature start` to resume.
- `sync-github` runs after merge to mirror status to GitHub (no-op if no remote).
- `retro` is opt-in — invoke when something surprised you, hurt, or revealed a gap in the framework.

## Action Table

| Action | Description |
|--------|-------------|
| `load`        | Load a local issue spec into `current-feature.md` |
| `validate`    | Check readiness — returns READY / NEEDS_CLARIFICATION / TOO_LARGE / BLOCKED_BY_DEPENDENCY |
| `start`       | Auto-run validate, create branch, plan slices, run TDD loop with checkpoints |
| `test`        | Wide pass: full suite + build + lint + typecheck + prompted manual QA |
| `review`      | Diff vs goals; check architecture, scope, security, test quality |
| `explain`     | Document what changed; append entry to `@context/history/history.md` |
| `complete`    | Gated merge to main (or `--pr` for PR mode); reset working file |
| `sync-github` | Mirror status to GitHub after merge (close issue, post status comment) |
| `retro`       | Propose framework edits with diffs; user approves each |

## Task

Execute the requested action: `$ARGUMENTS`

See [actions/](actions/) for detailed instructions.

If no action provided, list the actions and ask which one to run.

## Hard Rules

- Never include AI attribution (`Co-Authored-By: Claude`, `Generated with Claude Code`, etc.) in commits, PR bodies, or any artifact.
- Never push mid-feature. Single push at `complete`.
- Refuse `complete` unless validate passed, tests pass, build passes, review passed, explain run.
- Read commands (test, build, lint, typecheck, dev) from `CLAUDE.md`'s `## Project Commands` section. Never hardcode `npm`, `pytest`, etc.

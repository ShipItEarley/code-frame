# CLAUDE.md

This project uses the **code-frame** workflow. Skills live in `.claude/skills/`. Working file: `@context/current-feature.md`. Agent run pointer: `@context/current-agent-run.md`. History: `@context/history/history.md`.

## Project Commands

Edit these per project. Skills read from this section — never hardcode commands.

- **Test (single file)**: `npm test -- {file}`
- **Test (full suite)**: `npm test`
- **Build**: `npm run build`
- **Lint**: `npm run lint`
- **Typecheck**: `npm run typecheck`
- **Dev server**: `npm run dev`

> If a command does not apply to this project, delete the line. If a command differs (e.g. `pytest -xvs`, `cargo test`, `bun test`), replace it.

## Workflow

Manual pipeline: `/grill-me` → `/to-prd` → `/to-issues` → `/feature load` → `/feature start` → `/feature test` → `/feature review` → `/feature explain` → `/feature complete` → `/feature sync-github` → `/feature retro` (opt-in).

Autonomous supervised pipeline: `/grill-me` → `/to-prd` → `/to-issues` → `/agent-feature run <issue-slug-or-path>` → explicit chat approval to ship.

- Local-first: PRDs/epics/issues live under `/context/`. GitHub is mirrored from local during the workflow, never the source of truth.
- `/agent-feature` only accepts prepared local issues from `/context/issues/`, writes durable evidence under `/context/agent-runs/`, and stops before commits or shipping until explicit chat approval.
- Manual `/clear` between phases (after PRD, after epic decomposition, between features).
- `/feature start` enters the TDD slice loop and writes checkpoints between slices — `/clear` and re-run `/feature start` to resume.

## Commit Rules

- **Conventional Commits**: `feat:` / `fix:` / `refactor:` / `chore:` / `docs:` / `test:`. Map to feature `Type` in `current-feature.md`.
- **Never include AI attribution** of any kind in commits, PR bodies, or any other artifact. No `Co-Authored-By: Claude`, no `🤖 Generated with Claude Code`, no robot emojis.
- **Single push at `/feature complete`** — do not push mid-feature.
- **Direct-to-main solo flow** is the default. Use `/feature complete --pr` for PR-based features.
- Ask before committing. Do not auto-commit.

## Branch Naming

`{type}/{slug}` where `type ∈ {feat, fix, refactor, chore, docs, test}`. Slug derived from the feature title in `current-feature.md`.

Examples: `feat/alert-list`, `fix/ip-spoofing-bypass`, `refactor/auth-middleware`.

## Code Change Defaults

- Make minimal changes to accomplish the task.
- Don't refactor unrelated code unless asked.
- Don't add features not in the loaded issue.
- Preserve existing patterns in the codebase.
- Ask before large refactors or architectural changes.

## When Stuck

- If something isn't working after 2-3 attempts, stop and explain the issue.
- Don't keep trying random fixes.
- Ask for clarification if requirements are unclear.

## Coding Standards

> Fill this section in per project. If it grows past ~100 lines, extract to `context/coding-standards.md` and replace this section with `See @context/coding-standards.md`.

(Add language/framework/test conventions, naming, file organization, error handling patterns, etc.)

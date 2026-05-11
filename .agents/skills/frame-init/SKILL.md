---
name: frame-init
description: Auto-fill the per-project sections of AGENTS.md (Project Commands and Coding Standards) by detecting the stack from manifests, reading any local PRDs, and invoking /grill-me only for genuinely ambiguous decisions. Use after cloning code-frame into a new project, or to refresh AGENTS.md when the stack changes.
---

# Frame Init

Detect the project's stack and conventions, then surgically fill in the placeholder sections of `AGENTS.md`. Never touches the framework rule sections.

## Scope

Modifies **only**:
- `## Project Commands`
- `## Coding Standards`

**Never** touches: `## Workflow`, `## Commit Rules`, `## Branch Naming`, `## Code Change Defaults`, `## When Stuck`. If the user has edited those, leave them as-is.

## Steps

### 1. Read current AGENTS.md

If `## Project Commands` has been edited (commands differ from the placeholder defaults like `npm test`/`npm run build`), ask:

```
AGENTS.md → Project Commands looks already filled in:
{current values}

Re-detect from the codebase and propose changes, or keep current? [redetect/keep]
```

Same prompt for `## Coding Standards` if it's been edited (i.e., not just the placeholder text).

If both are still placeholder, proceed without prompting.

### 2. Detect stack from manifests

Glob the project root for stack manifests. Use this priority order:

| Manifest                       | Stack          | Package manager signal               |
|--------------------------------|----------------|--------------------------------------|
| `package.json` + `bun.lock`/`bun.lockb` | Node       | bun                                  |
| `package.json` + `pnpm-lock.yaml` | Node           | pnpm                                 |
| `package.json` + `yarn.lock`   | Node           | yarn                                 |
| `package.json` + `package-lock.json` | Node     | npm                                  |
| `package.json` (no lockfile)   | Node           | npm (default)                        |
| `pyproject.toml` + `uv.lock`   | Python         | uv                                   |
| `pyproject.toml` + `poetry.lock` | Python       | poetry                               |
| `pyproject.toml`               | Python         | pip / hatch (read `[tool.*]` to decide) |
| `requirements.txt`             | Python         | pip                                  |
| `Cargo.toml`                   | Rust           | cargo                                |
| `go.mod`                       | Go             | go                                   |
| `Gemfile`                      | Ruby           | bundle                               |
| `mix.exs`                      | Elixir         | mix                                  |
| `Makefile` (no above)          | Generic        | scan targets                         |

If multiple stacks exist (monorepo): detect each top-level subdirectory's stack and either pick the dominant one or invoke `/grill-me` to ask the user which to prioritize.

### 3. Infer Project Commands

For Node (`package.json`):
- Read `scripts` field. Map common script names:
  - `test` → Test (full suite). If a `test:unit` exists, it might be narrower.
  - Test (single file) → if test runner is Vitest/Jest, append `-- {file}` form. For Bun, `bun test {file}`.
  - `build` → Build
  - `lint` → Lint (or `eslint`/`biome` if no script)
  - `typecheck` / `tsc` → Typecheck
  - `dev` / `start` → Dev server
- If no script for a category, omit that line entirely (do not write `N/A`).

For Python:
- Test: detect framework via dependencies — pytest → `uv run pytest` (or `poetry run pytest`/`pytest` based on package manager). Single file: `uv run pytest {file} -xvs`.
- Build: `uv build` / `poetry build` if a library; otherwise omit.
- Lint: ruff if `ruff` in deps → `uv run ruff check`; flake8/pylint similar.
- Typecheck: mypy → `uv run mypy {paths}`; pyright → `uv run pyright`.
- Dev: detect via `__main__.py`, `manage.py` (Django), `app.py` (Flask), `main.py` (FastAPI uvicorn) — propose accordingly, ask if uncertain.

For Rust: `cargo test` / `cargo build` / `cargo clippy` / `cargo check`. Single test: `cargo test {name}`. Dev: usually `cargo run`.

For Go: `go test ./...` / `go build ./...` / `golangci-lint run` (if config present) / `go vet ./...`. Single: `go test ./path/to/pkg -run TestName`. Dev: `go run .` or detect from `main.go`.

For Makefile-driven projects: parse target names and propose a mapping. Often non-standard — ask user to confirm.

### 4. Read PRDs for context

```bash
ls context/prds/*.md 2>/dev/null
```

If any exist, read them. PRDs may reveal:
- Architectural decisions (microservices vs monolith, framework choices)
- Library choices not yet in the manifest (planned, not installed)
- Testing strategy (e2e tools, integration patterns)
- Domain language (capture into `Coding Standards` if appropriate, but defer accruing terms to `ubiquitous-language.md`)

### 5. Infer Coding Standards

Look for these signals and translate into concise standards:

**TypeScript / Node**:
- `tsconfig.json` → strict mode setting, `paths`, `target`
- `package.json` → React/Next.js/Vue/Svelte/Express detection from deps
- `eslintrc.*` / `biome.json` / `prettier` config → linting / formatting tone
- File layout: `src/components/**`, `app/**`, `pages/**`, `lib/**`, `actions/**`, `tests/**`
- Test framework: Vitest / Jest / Mocha / Playwright / Cypress
- ORM: Prisma / Drizzle / TypeORM / Mongoose

**Python**:
- `ruff.toml` / `pyproject.toml [tool.ruff]` → style rules
- `mypy.ini` / `pyrightconfig.json` → type strictness
- Framework detection: Django / FastAPI / Flask / Pyramid (from deps + structure)
- Test framework: pytest / unittest

**Rust**:
- `rustfmt.toml` → formatting
- `clippy.toml` → lint policy
- Edition from `Cargo.toml`
- Library / binary / workspace structure

**Go**:
- Module path from `go.mod`
- Linter config (`.golangci.yml`)
- Std layout (`cmd/`, `pkg/`, `internal/`)

Build a `## Coding Standards` block with concise, observed conventions. Keep it under ~60 lines. Examples of the right shape:

```
## Coding Standards

### TypeScript
- Strict mode (tsconfig). No `any` — use `unknown` or proper types.
- Functional React components only.

### Next.js
- Server components by default. `'use client'` only when necessary.
- Server Actions for form / mutation; route handlers for webhooks and integrations.

### Tailwind v4
- CSS-based config in `app/globals.css` via `@theme`. Do NOT create `tailwind.config.*`.

### Database
- Prisma ORM. Schema migrations via `prisma migrate dev`.

### File organization
- Components: `src/components/{feature}/Name.tsx`
- Pages: `app/{route}/page.tsx`
- Server actions: `src/actions/{feature}.ts`
- Tests: colocated `*.test.ts`

### Testing
- Vitest. Unit tests for server actions and utils only — no component tests.
- Mock external deps (Prisma, Resend) with `vi.mock()`.
```

If signals are sparse (greenfield, only `package.json` with no scripts, no configs), produce a minimal block with whatever was detected and note `<!-- fill in as conventions emerge -->` markers.

### 6. Identify gaps that need /grill-me

Invoke `/grill-me` (or ask inline as a focused question) only for:
- Multiple test commands present and unclear which is the default (`test` vs `test:unit` vs `test:integration`)
- Monorepo: which sub-stack should the framework prioritize?
- PRD references a library/framework not yet in the manifest — is that the target stack?
- No coding-standards signals at all — ask 2-3 focused questions ("preferred test framework? formatting tool? component layout convention?")
- Stack detected but ambiguous variant (e.g., `pyproject.toml` with no `[build-system]` and multiple tool configs)

For everything else, propose and confirm. Don't grill if the answer is plain from the files.

### 7. Show the proposed diff

Build the new AGENTS.md content by:
1. Reading the current AGENTS.md
2. Replacing **only** the body of `## Project Commands` and `## Coding Standards` sections
3. Leaving every other section byte-for-byte identical

Show the user exactly the two sections, before/after:

```
## Diff: AGENTS.md

### `## Project Commands` — proposed:
{new content}

### `## Coding Standards` — proposed:
{new content}

Apply? [y/n]
```

### 8. Apply

On `y`: use the Edit tool to replace each section's body. Verify by reading the file back.

On `n`: ask what to change, regenerate, re-show diff.

### 9. Confirm and suggest next

```
AGENTS.md filled in.
- Project Commands: {brief — e.g., "pnpm + Vitest + Next.js"}
- Coding Standards: {brief — e.g., "TypeScript strict, Tailwind v4, Prisma"}

Next: /grill-me a new feature idea, or /to-prd if you already have one in mind.
```

## Hard rules

- Never edit framework rule sections (Workflow, Commit Rules, Branch Naming, Code Change Defaults, When Stuck).
- Never invent commands not present in scripts/targets/configs. If `lint` script doesn't exist, omit the Lint line — do not fabricate `npm run lint` and hope it works.
- Never include AI attribution anywhere in AGENTS.md content.
- Show the diff before writing. No silent edits to AGENTS.md.
- Keep `## Coding Standards` under ~60 lines. If it would grow larger, recommend extracting to `context/coding-standards.md` and referencing from AGENTS.md.

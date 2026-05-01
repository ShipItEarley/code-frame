# code-frame

A reusable, local-first workflow framework for AI-assisted software engineering. Clone into a new project, edit `CLAUDE.md`, and you have:

- A skills-driven pipeline from rough idea → PRD → epic + issues → branch → TDD → review → merge → history
- Local Markdown files as durable memory (no GitHub round-trips for planning)
- Token-disciplined feature execution with checkpoints
- Test-first implementation discipline
- A retrospective loop that evolves the framework as you use it

## How to use it for a new project

1. **Clone**:
   ```bash
   git clone <code-frame-repo> my-new-project
   cd my-new-project
   rm -rf .git && git init
   ```
2. **Edit `CLAUDE.md`**:
   - Fill in `## Project Commands` with your real test/build/lint/typecheck/dev commands
   - Fill in `## Coding Standards` with your stack-specific conventions
3. **Start working**:
   ```
   /grill-me     ← stress-test a rough idea
   /to-prd       ← write a PRD locally
   /to-issues    ← decompose into epic + tracer-bullet issues
   /feature load <issue>
   /feature start
   ...
   ```

## The skill stack

| Skill         | Purpose                                                                |
|---------------|------------------------------------------------------------------------|
| `/grill-me`   | Interview relentlessly to clarify a plan or design                     |
| `/to-prd`     | Synthesize conversation context into a local PRD file                  |
| `/to-issues`  | Decompose a PRD into a local epic + tracer-bullet issue files          |
| `/feature`    | Run one issue end-to-end (load · validate · start · test · review · explain · complete · sync-github · retro) |
| `/tdd`        | Test-first discipline (auto-referenced inside `/feature start`)        |

## The folder layout

```
CLAUDE.md                              auto-loaded entry point — commands, rules, standards
.claude/skills/                        the framework
context/
├── current-feature.md                 transient working file (rich schema)
├── ubiquitous-language.md             domain glossary
├── prds/{slug}.md                     PRDs (written by /to-prd)
├── epics/{name}.md                    epic spec (written by /to-issues)
├── issues/{epic}-{nnn}-{slug}.md      tracer-bullet issue specs (written by /to-issues)
└── history/
    ├── history.md                     append-only timeline (written by /feature explain)
    └── lessons.md                     rejected retro proposals
```

## Core philosophy

- **Local-first**: PRDs and issues live as Markdown under `/context/`. GitHub gets pushed, but Claude reads from local.
- **One issue at a time**: `/feature` executes a single tracer-bullet issue end-to-end, gated at every transition.
- **Test-first**: `/feature start` enters a TDD slice loop; no production code without a failing test first.
- **Manual context discipline**: `/clear` between major phases. Each skill is self-contained so a fresh context can resume from files.
- **Direct-to-main solo flow**: `--pr` flag available when needed; default is fast-forward merge with single push at `complete`.
- **No AI attribution**: Commits, PRs, and artifacts never carry "Co-Authored-By: Claude" or generated-with footers.

## When to clone vs adopt skills only

The whole repo is the template. The `.claude/skills/` directory alone is portable, but the framework assumes the `/context/` folder structure exists — clone the whole thing for the smoothest path.

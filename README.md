# code-frame

A reusable, local-first workflow framework for AI-assisted software engineering. Clone into a new project, edit `CLAUDE.md` or `AGENTS.md`, and you have:

- A skills-driven pipeline from rough idea → PRD → epic + issues → branch → TDD → review → merge → history
- An optional supervised autonomous issue runner for prepared local issues
- Local Markdown files as durable memory (no GitHub round-trips for planning)
- Token-disciplined feature execution with checkpoints
- Test-first implementation discipline
- A retrospective loop that evolves the framework as you use it

## How to use it

Copy `context/` plus the runtime bundle you use into your target repo:

- Claude: `.claude/` and `CLAUDE.md`
- Codex: `.agents/` and `AGENTS.md`

Then:

1. **Initialize the runtime entry file** — run `/frame-init` to auto-detect your stack and fill in `## Project Commands` and `## Coding Standards`, or edit those two sections by hand.
2. **Start working**:
   ```
   /grill-me     ← stress-test a rough idea
   /to-prd       ← write a PRD locally
   /to-issues    ← decompose into epic + tracer-bullet issues
   /feature load <issue>
   /feature start
   ...
   ```

   Or, for a prepared issue with the agent-ready fields filled in:

   ```
   /agent-feature run <issue-slug-or-path>
   ```

## The skill stack

| Skill          | Purpose                                                                |
|----------------|------------------------------------------------------------------------|
| `/frame-init`  | Auto-fill the runtime entry file (Project Commands + Coding Standards) from the detected stack |
| `/grill-me`    | Interview relentlessly to clarify a plan or design                     |
| `/to-prd`      | Synthesize conversation context into a local PRD file                  |
| `/to-issues`   | Decompose a PRD into a local epic + tracer-bullet issue files          |
| `/feature`     | Run one issue end-to-end (load · validate · start · test · review · explain · complete · sync-github · retro) |
| `/agent-feature` | Run one prepared local issue autonomously in an isolated worktree, then stop for shipping approval |
| `/tdd`         | Test-first discipline (auto-referenced inside `/feature start`)        |

## The folder layout

```
CLAUDE.md or AGENTS.md                 auto-loaded entry point — commands, rules, standards
.claude/skills/ or .agents/skills/     the framework
context/
├── current-feature.md                 transient working file (rich schema)
├── current-agent-run.md               pointer to the active autonomous run
├── ubiquitous-language.md             domain glossary
├── agent-runs/{timestamp}-{slug}/     durable autonomous run evidence
├── prds/{slug}.md                     PRDs (written by /to-prd)
├── epics/{name}.md                    epic spec (written by /to-issues)
├── issues/{epic}-{nnn}-{slug}.md      tracer-bullet issue specs (written by /to-issues)
└── history/
    ├── history.md                     append-only timeline (written by /feature explain)
    └── lessons.md                     rejected retro proposals
```

## Core philosophy

- **Local-first**: PRDs and issues live as Markdown under `/context/`. GitHub gets pushed, but the runtime reads from local.
- **One issue at a time**: `/feature` executes a single tracer-bullet issue end-to-end, gated at every transition.
- **Supervised autonomy**: `/agent-feature` may research, worktree, implement, QA, and review on its own, but it stops before commits or shipping until chat approval.
- **Test-first**: `/feature start` enters a TDD slice loop; no production code without a failing test first.
- **Manual context discipline**: `/clear` between major phases. Each skill is self-contained so a fresh context can resume from files.
- **Direct-to-main solo flow**: `--pr` flag available when needed; default is fast-forward merge with single push at `complete`.
- **No AI attribution**: Commits, PRs, and artifacts never carry generated-with footers or co-author attribution.

## When to clone vs adopt skills only

The whole repo is the template. A runtime skill directory alone is portable, but the framework assumes the `/context/` folder structure exists — clone the whole thing for the smoothest path.

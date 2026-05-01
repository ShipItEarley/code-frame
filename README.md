# code-frame

A reusable, local-first workflow framework for AI-assisted software engineering. Clone into a new project, edit `CLAUDE.md`, and you have:

- A skills-driven pipeline from rough idea → PRD → epic + issues → branch → TDD → review → merge → history
- Local Markdown files as durable memory (no GitHub round-trips for planning)
- Token-disciplined feature execution with checkpoints
- Test-first implementation discipline
- A retrospective loop that evolves the framework as you use it

## How to use it

### Drop into an existing repo

From the root of your target repo:

```bash
# Pull just the framework files — no git history, no README
curl -L https://github.com/ShipItEarley/code-frame/archive/refs/heads/main.tar.gz \
  | tar -xz --strip-components=1 \
      code-frame-main/.claude \
      code-frame-main/context \
      code-frame-main/CLAUDE.md
```

That gives you `.claude/`, `context/`, and `CLAUDE.md` alongside your existing code. Commit them as part of your repo.

### Start a new project from the template

```bash
git clone https://github.com/ShipItEarley/code-frame.git my-new-project
cd my-new-project
rm -rf .git && git init
```

### Then, in either case

1. **Initialize `CLAUDE.md`** — run `/frame-init` to auto-detect your stack and fill in `## Project Commands` and `## Coding Standards`, or edit those two sections by hand.
2. **Start working**:
   ```
   /grill-me     ← stress-test a rough idea
   /to-prd       ← write a PRD locally
   /to-issues    ← decompose into epic + tracer-bullet issues
   /feature load <issue>
   /feature start
   ...
   ```

## The skill stack

| Skill          | Purpose                                                                |
|----------------|------------------------------------------------------------------------|
| `/frame-init`  | Auto-fill `CLAUDE.md` (Project Commands + Coding Standards) from the detected stack |
| `/grill-me`    | Interview relentlessly to clarify a plan or design                     |
| `/to-prd`      | Synthesize conversation context into a local PRD file                  |
| `/to-issues`   | Decompose a PRD into a local epic + tracer-bullet issue files          |
| `/feature`     | Run one issue end-to-end (load · validate · start · test · review · explain · complete · sync-github · retro) |
| `/tdd`         | Test-first discipline (auto-referenced inside `/feature start`)        |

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

---
name: to-issues
description: Decompose a PRD into a local epic file plus tracer-bullet issue files under context/. Local-first; mirror to GitHub after user approval. Use when the user wants to break a PRD/spec/plan into independently-grabbable issues.
---

# To Issues

Decompose a PRD (or in-conversation plan) into one **epic** file plus N tracer-bullet **issue** files. Local-first: write `context/epics/{name}.md` and `context/issues/{epic}-{nnn}-{slug}.md`. After user approval, mirror to GitHub.

## Process

### 1. Gather context

- If invoked with a PRD slug as argument, read `context/prds/{slug}.md`.
- If invoked with a GitHub issue number/URL, fetch with `gh issue view <number>` (with comments).
- Otherwise, work from conversation context.

If you have not yet explored the codebase, do so to ground the breakdown in real code state.

### 2. Choose epic name

Short kebab-case identifier — typically the same as the PRD slug. Becomes:
- Epic file: `context/epics/{name}.md`
- Issue filename prefix: `{name}-001-...`, `{name}-002-...`, etc.

### 3. Draft tracer-bullet vertical slices

Each issue is a **thin vertical slice that cuts through ALL layers end-to-end** (schema → API → UI → tests), NOT a horizontal slice of one layer. A completed slice is demoable or verifiable on its own. Prefer many thin slices over few thick ones.

<vertical-slice-rules>
- Each slice delivers a narrow but COMPLETE path through every relevant layer.
- A completed slice produces something the user can interact with, observe, or verify.
- Independently buildable, testable, reviewable, mergeable.
</vertical-slice-rules>

### 4. Quiz the user

Present the proposed breakdown as a numbered list. For each slice show:

- **Title**: short descriptive name
- **Blocked by**: which sibling issues (if any) must complete first
- **User stories covered**: which PRD user stories this addresses

Ask:
- Does the granularity feel right? (too coarse / too fine)
- Are dependencies correct?
- Should any slices merge or split further?

Iterate until the user approves the breakdown.

### 5. Write epic + issue files locally

Use the templates colocated with this skill:
- `templates/epic.md` — for the epic file
- `templates/issue.md` — for each issue file

Per-epic, three-digit numbering: `{epic}-001-{slug}.md`, `{epic}-002-{slug}.md`, etc.

Fill in **every applicable section** of the issue template at decomposition time — implementation notes, architecture notes, test plan, affected areas, risks, rollback. The issue template IS the spec; do not punt these sections to "later." If a section is genuinely N/A, write `N/A` with a one-line reason.

In the epic file, populate:
- Child Issues checklist (with relative links to issue files)
- Build Order (numbered sequence — the recommended path)
- Shared Architecture / UX / Testing Notes (anything cross-cutting)
- Risks, Integration Notes, Definition of Done

Each issue's `Dependencies → Blocked by` field references sibling issues by filename.

### 6. Mirror to GitHub (optional, after user approval)

Ask: "Mirror these issues to GitHub?" If yes, for each issue file, in dependency order (so issue numbers can reference each other):

```bash
gh issue create --title "{type}: {title}" --body-file context/issues/{epic}-{nnn}-{slug}.md
```

Record the resulting GitHub issue number at the bottom of each local issue file under a `## GitHub` section. Do not modify or close any parent PRD issue.

### 7. Suggest next step

End with: `Epic + N issues written. Ready to start work? Run /feature load {epic}-001-{slug}.`

Do NOT auto-invoke `/feature load`.

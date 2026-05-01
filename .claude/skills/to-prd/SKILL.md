---
name: to-prd
description: Synthesize the current conversation context into a Product Requirements Document and write it to context/prds/{slug}.md (local-first, then optionally mirror to GitHub). Use when the user wants to turn clarified thinking into a PRD.
---

# To PRD

Synthesize the conversation context into a PRD file. **Do NOT interview the user** — that's `/grill-me`'s job. If conversation context is thin, synthesize what's there and surface gaps in the `## Open Questions` section rather than refusing.

## Process

### 1. Explore the codebase (if not already)

Skim relevant areas to ground the PRD in actual code state. Look for opportunities to extract deep modules (lots of functionality behind a simple, testable interface). Check with the user that proposed modules match expectations and ask which they want tests for.

### 2. Pick a slug

Short kebab-case identifier (e.g. `alert-management`, `password-reset`, `dark-mode-toggle`). This becomes the filename and the GitHub issue title prefix.

### 3. Write the PRD locally

Write to `context/prds/{slug}.md` using the template below.

If conversation context is thin (no `/grill-me` was run, or critical decisions are missing), still write the file — but populate `## Open Questions` with the gaps and recommend the user run `/grill-me` before decomposing into issues.

<prd-template>

# PRD: {Title}

## Problem Statement

The problem the user is facing, from the user's perspective.

## Solution

The solution to the problem, from the user's perspective.

## User Stories

A long, numbered list. Format: `As a <actor>, I want <feature>, so that <benefit>.`

1. As a ..., I want ..., so that ...
2. ...

Cover all aspects of the feature.

## Non-Goals

What this feature explicitly will NOT do. Prevents scope creep at decomposition time.

- ...

## Implementation Decisions

- Modules to build/modify
- Module interfaces
- Architectural decisions
- Schema changes
- API contracts
- Specific interactions

Do NOT include file paths or code snippets — they go stale fast.

## Testing Decisions

- What makes a good test for this feature (test external behavior, not implementation details)
- Which modules will be tested
- Prior art for the tests (similar tests in the codebase)

## Success Criteria

How do we know the solution actually solved the problem? Concrete, observable outcomes.

- ...

## Open Questions

Things that must be answered before decomposition. If empty, leave the section header.

- ...

## Out of Scope

Adjacent things this PRD does not cover. Sets boundaries for future PRDs.

## Further Notes

Anything else worth recording.

</prd-template>

### 4. Mirror to GitHub (optional)

After writing the local file, ask the user whether to also create a GitHub issue mirror. If yes:

```bash
gh issue create --title "PRD: {Title}" --body-file context/prds/{slug}.md
```

Record the resulting issue number/URL at the bottom of the local PRD file.

### 5. Suggest next step

End with: `PRD written to context/prds/{slug}.md. Ready to decompose into epic + issues? Run /to-issues {slug}.`

Do NOT auto-invoke `/to-issues`. Let the user review the PRD first.

# Load Action

Load one local issue spec into `@context/current-feature.md`.

## Steps

1. **Resolve the argument** (`$ARGUMENTS` after `load`):
   - If it looks like a filename or slug: look for `context/issues/{arg}.md`. If exact match fails, try `context/issues/*{arg}*.md`.
   - If multiple words / inline description: treat as ad-hoc feature description (no parent issue file). Generate goals/criteria from the description.
   - If empty: error — `load` requires an issue filename, slug, or inline description.

2. **Read source files**:
   - The matched issue file at `context/issues/{name}.md` (if found)
   - The parent epic referenced by that issue, if present (`context/epics/{epic}.md`)
   - The PRD if referenced (`context/prds/{slug}.md`)

3. **Populate `@context/current-feature.md`**:
   - **Source**: parent epic, local issue path, PRD path, today's date
   - **Status**: `Loaded`
   - **Type**: derive from issue (or ask if ambiguous: Feature/Bugfix/Refactor/Spike/Chore/Docs/Test)
   - **Why / Goals / Non-Goals / Acceptance Criteria**: copy from issue file
   - **Affected Areas / Architecture Notes / Test Plan**: copy from issue file
   - **Implementation Slices**: leave empty (filled by `start`)
   - **TDD Log**: empty
   - All other sections: leave templated

4. **Update the H1**: `# Current Feature: {Issue Title}`

5. **Confirm and suggest next**:
   - Show a 3-bullet summary of what was loaded.
   - End with: `Loaded. Next: /feature validate (or /feature start to validate + begin coding).`

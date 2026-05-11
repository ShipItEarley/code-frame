# Explain Action

Document what changed, why, and how it maps to acceptance criteria. **Append a permanent entry to `@context/history/history.md`.**

Run after `/feature review` returns READY TO COMPLETE, before `/feature complete`.

## Steps

1. **Read** `@context/current-feature.md` to understand goals, slices, and verification evidence.

2. **Get the file list**:
   ```bash
   git diff main --name-only
   git diff main --stat
   ```

3. **Per-file explanation** (for the user, in chat):

   ```
   ## Files Changed

   **{path}** (new | modified | deleted)
   1-2 sentences on what this file does / what changed. Highlight key functions, components, or patterns introduced.

   **{path}** (...)
   ...

   ## How It All Connects

   Brief paragraph on data/control flow between the changed files.
   ```

4. **Append a history entry** to `@context/history/history.md`:

   ```
   ## YYYY-MM-DD — {Issue Title}
   - Parent epic: {epic} (or N/A)
   - Local issue: `context/issues/{name}.md`
   - Branch: {type}/{slug}
   - Commit / PR: (filled by /feature complete; leave placeholder for now)
   - **What changed**: 2-3 sentences, plain English
   - **Why**: 1-2 sentences linking back to the issue's Why
   - **Acceptance criteria mapping**:
     - AC #1 → satisfied by {file/function}
     - AC #2 → satisfied by {...}
   - **Files touched**: list
   - **Tests added / updated**: list
   - **Manual QA outcome**: from Verification Evidence
   - **Known risks / limitations**: any non-blocking findings from review

   ---
   ```

   Use today's date (the actual date — derive from system, don't make one up).

5. **Update `current-feature.md → ## Implementation Notes`** with any decisions made during implementation that future readers should know about (key architectural calls, things that were considered and rejected, surprising constraints).

6. **End with**: `History entry written. Run /feature complete to merge.`

## Hard rules

- Do not commit during `explain`. That's `complete`'s job.
- The history entry is **append-only** — never modify or delete prior entries.
- Date format: ISO YYYY-MM-DD.
- Don't fabricate details. If verification evidence is missing, note it as "manual QA not run" rather than inventing results.

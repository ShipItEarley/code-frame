# Sync-GitHub Action

Mirror feature status to GitHub after merge. No-op if there's no GitHub remote or the issue wasn't mirrored.

Run after `/feature complete` for direct-flow merges, or after PR merge for `--pr` flow.

## Steps

1. **Detect GitHub remote**:
   ```bash
   gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null
   ```
   If empty/error: report `No GitHub remote configured. Skipping sync.` and stop.

2. **Find the linked GitHub issue**:
   - Read the just-completed issue file at `context/issues/{name}.md`.
   - Look for `## GitHub → Issue: #N` or a `Closes #N` reference.
   - If none: report `No linked GitHub issue. Skipping sync.` and stop.

3. **Read recent history entry** from `@context/history/history.md` (the entry written by `/feature explain`) for the status comment body.

4. **Post a status comment** on the linked issue:
   ```bash
   gh issue comment {N} --body "$(cat <<'EOF'
   Shipped in {commit-sha-or-pr-url}.

   **What changed**: {from history entry}
   **Acceptance criteria mapping**:
   - AC #1 → ...
   - AC #2 → ...

   Branch: `{type}/{slug}` (deleted)
   EOF
   )"
   ```
   **Never** include AI attribution.

5. **Close the issue**:
   ```bash
   gh issue close {N}
   ```

6. **If parent epic was also mirrored as a GitHub issue and is now complete**: post a status comment on the parent epic issue noting the child's completion. Do NOT close the parent unless all child issues are closed.

7. Report:
   ```
   GitHub sync complete:
   - Closed issue #{N} ({title})
   - Posted status comment with commit/PR link
   ```

## Hard rules

- Never include AI attribution in any comment body.
- Never close an issue you didn't verify is the right one (cross-check title against the local issue file's title).
- Never close the parent epic unless all child issues are confirmed closed.
- This action is post-merge only. If main hasn't been pushed yet, abort with an error.

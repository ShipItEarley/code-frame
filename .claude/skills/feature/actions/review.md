# Review Action

Diff the branch against the loaded issue. Surface scope creep, architecture violations, security issues, weak tests, overengineering. Record findings in `## Review Notes`.

## Steps

1. **Read** `@context/current-feature.md`. Status should be `Review` (or `Testing` with all checks passed). Read the loaded issue file at `Source → Local Issue` to compare against the original spec, not the (potentially drifting) `current-feature.md`.

2. **Get the diff**:
   ```bash
   git diff main --stat
   git diff main
   ```

3. **Apply the review checklist**. For each, mark ✅ / ⚠️ / 🚫 with one-sentence justification:

   - **Acceptance criteria met** — every box in `## Acceptance Criteria` is satisfied by the diff
   - **No scope creep** — diff doesn't add features outside the issue's Goal / Acceptance Criteria
   - **No future work pulled in** — sibling issues' work isn't in this branch
   - **Architecture respected** — modules in `Architecture Notes → NOT to change` are untouched
   - **Project patterns followed** — naming, file organization, error handling match existing code
   - **Tests cover behavior** — tests test what the code DOES, not how (no mock-only tests, no testing implementation details)
   - **No obvious security issues** — input validation, auth checks, no secrets in code, no SQL injection, no XSS
   - **No fragile hacks** — no `// TODO`, no commented-out code, no `any` (in TS), no swallowed errors
   - **No overengineering** — no abstractions for hypothetical future use, no unused options, no dead code
   - **No unnecessary dependencies** — new packages are justified
   - **Verification evidence recorded** — `## Verification Evidence` is populated; manual QA done if Affected Areas had UI

4. **Write findings** into `current-feature.md → ## Review Notes`:

   ```
   - **Correctness**: ...
   - **Architecture**: ...
   - **Security**: ...
   - **Performance**: ...
   - **UX**: ...
   - **Risks**: ...
   ```

   Be specific. Cite filenames and line numbers when raising issues.

5. **Verdict** — one of:
   - **READY TO COMPLETE** — all critical checks pass; non-critical findings are noted but not blocking
   - **NEEDS CHANGES** — list specific blocking findings; user fixes and re-runs `/feature review`

6. **Output format**:

   ```
   ## Review: {issue-name}

   ### Checklist
   - ✅ / ⚠️ / 🚫 item — justification

   ### Findings
   **Blocking**:
   - finding 1 (file:line)
   - finding 2

   **Non-blocking** (worth noting):
   - finding 3

   ### Verdict: READY TO COMPLETE | NEEDS CHANGES
   ```

7. End with: `Run /feature explain to write the history entry, then /feature complete to merge.` (only if READY TO COMPLETE).

## Hard rules

- Compare the diff to the **issue file**, not just `current-feature.md`. The issue is the spec; `current-feature.md` may have drifted during implementation.
- Don't rubber-stamp. If you can't find anything to push back on, look harder for one full minute. There's almost always something.
- Don't perform fixes during review — just identify them. The user decides what to address.

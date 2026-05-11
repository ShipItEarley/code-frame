# Test Action

Wide verification pass. Run after `start` finishes the TDD slice loop. Records evidence in `## Verification Evidence` section of `current-feature.md`.

## Steps

1. **Read** `@context/current-feature.md` and `CLAUDE.md → ## Project Commands`. Status should be `Testing` (or `In Progress` with all slices Green).

2. **Run automated checks** in this order. Stop and fix on first failure (or report and ask the user). Commands come from `CLAUDE.md`:

   - **Test (full suite)** — entire automated test suite, not just the new slices' tests.
   - **Build** — confirms the project actually compiles/bundles.
   - **Lint** — if present in CLAUDE.md.
   - **Typecheck** — if present in CLAUDE.md.

   Skip any command not declared in CLAUDE.md (don't fabricate commands).

3. **Record automated results** in `current-feature.md → ## Verification Evidence`:

   ```
   ### Commands Run
   ```bash
   {actual command 1}
   {actual command 2}
   ```

   ### Results
   - Test (full suite): PASS / FAIL ({N} tests, {M} ms)
   - Build: PASS / FAIL ({size} or note)
   - Lint: PASS / FAIL ({N} warnings) / N/A
   - Typecheck: PASS / FAIL / N/A
   ```

4. **Generate Manual QA checklist** — only if `Affected Areas` has any UI / frontend / route / API surface marked. Otherwise skip step 4 entirely and note "No UI surface, manual QA skipped" in Verification Evidence.

   Build the checklist from acceptance criteria + Affected Areas. Cover the relevant subset of:
   - **Happy path** for each acceptance criterion
   - **Loading state** (if data fetching)
   - **Empty state** (if list/collection)
   - **Error state** (form validation, network errors, 4xx/5xx)
   - **Auth / permission boundary** (if auth marked in Affected Areas)
   - **Data persistence** (if DB writes)

   Present the checklist to the user with the dev server command from CLAUDE.md:

   ```
   ## Manual QA

   Run the dev server: `{dev command from CLAUDE.md}`

   Verify each:
   - [ ] {generated item 1}
   - [ ] {generated item 2}
   ...

   Reply with results (e.g. "all good", or "AC #2 fails on empty input"). I'll record them.
   ```

5. **Wait for the user** before proceeding. Do not assume manual QA passed.

6. **Record manual QA results** in `## Verification Evidence → Browser / Manual QA`:

   ```
   - [x] Happy path: {brief observation}
   - [x] Loading state: ...
   - [ ] Error state: FAILED — {what happened}
   ```

7. **Set Status**:
   - All checks pass → `## Status: Review`. Suggest: `Ready for review. Run /feature review.`
   - Any failure → `## Status: In Progress` (back to fixing). Note the failure in Implementation Notes; user decides whether to fix and re-test or change scope.

## Hard rules

- Read commands from CLAUDE.md. Never run `npm test`, `pytest`, etc. unless that's exactly what CLAUDE.md declares.
- Don't claim PASS without actually running the command and observing output.
- Don't fabricate manual QA results — wait for the user.

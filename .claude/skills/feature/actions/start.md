# Start Action

Validate the loaded issue, create a branch, plan implementation slices, then run the TDD slice loop with checkpoints.

## Pre-flight

1. Read `@context/current-feature.md`. Error if `Source → Local Issue` is empty: `Run /feature load first`.

2. **Auto-run validate** (`actions/validate.md`). If verdict is not READY, abort with the To-unblock list. Do NOT create a branch. Do NOT write code.

3. **Read project context**:
   - `CLAUDE.md` (especially `## Project Commands` for the test/build/etc. commands)
   - The parent epic file if referenced
   - Relevant source files implied by Affected Areas
   - Existing tests near the touched modules
   - Package scripts / build config

## Plan

4. **Derive branch name**: `{type}/{slug}` where `type` comes from `## Type` (feat/fix/refactor/chore/docs/test) and `slug` from the H1 / issue filename.

5. **Create and checkout the branch**:
   ```bash
   git checkout -b {type}/{slug}
   ```

6. **Plan implementation slices** (1–5 tracer-bullet steps, each independently testable). Write into `## Implementation Slices` table in `current-feature.md`. Update `## Status` → `In Progress`.

7. **Show the plan and pause**: present the slice list to the user. Ask: "Plan looks right? Reply yes / no / edits before I start coding."

   Do NOT proceed past this point without user confirmation. The validate gate is not a substitute for a human plan review.

## TDD Slice Loop

Reference `.claude/skills/tdd/SKILL.md` for the discipline. Apply per slice:

For each slice in order:

1. **RED** — write one failing test that demonstrates the desired behavior for this slice.
2. **Verify RED** — run the narrow test command from `CLAUDE.md` (e.g. `npm test -- {file}`). Confirm it fails for the expected reason. If it passes immediately, the test is wrong — fix the test, not the code.
3. **GREEN** — write the minimum code to pass the test. No speculative additions.
4. **Verify GREEN** — re-run the narrow test. All tests pass, output pristine. If other tests broke, fix immediately before moving on.
5. **REFACTOR** — only after green. Remove duplication, improve names. Keep tests green.
6. **Update `current-feature.md`**:
   - Mark this slice's row in `## Implementation Slices` as Green / Refactored.
   - Append a row to `## TDD Log`: failing test name, failure verified ✓, green verified ✓, notes.
7. **Checkpoint message** — print exactly:

   ```
   Slice {N} complete: {slice title}.
   - Test: {test name}
   - Status: green
   You can /clear and re-run /feature start to resume from slice {N+1}, or I'll continue.
   ```

   Then continue to the next slice unless the user interrupts.

## On resume after `/clear`

If `start` is invoked and `current-feature.md` shows `## Status: In Progress` with one or more slices already Green, **resume from the first non-Green slice**. Do not re-do completed slices. Do not re-create the branch (`git checkout` it instead).

## After all slices Green

8. Update `## Status` → `Testing`.
9. End with: `All slices green. Next: /feature test (full suite + build + manual QA).`

## Hard rules

- No production code without a failing test first.
- Never push a branch during `start`. Push only at `complete`.
- If you find yourself rationalizing skipping a test, stop — see `.claude/skills/tdd/SKILL.md` § Red Flags.
- Read commands from `CLAUDE.md`. Never hardcode `npm`, `pytest`, etc.

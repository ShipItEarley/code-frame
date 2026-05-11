# Complete Action

Gated merge to main (or PR). Refuses unless all phases passed and `/feature explain` ran. Resets the working file. Updates parent epic. Suggests `sync-github` and `retro`.

## Mode

- `/feature complete` — direct-to-main, fast-forward, single push (default)
- `/feature complete --pr` — push branch + open PR via `gh pr create`, do NOT merge

## Gates (all must pass)

Read `@context/current-feature.md`. Refuse with a list of failed gates if any of these are not satisfied:

- [ ] Status is `Review` (or `Testing` with all checks passed)
- [ ] All Acceptance Criteria boxes checked
- [ ] All Implementation Slices marked Green or Refactored
- [ ] `## Verification Evidence` populated (at minimum: test full suite + build, plus manual QA if Affected Areas had UI)
- [ ] `## Review Notes` populated and verdict is READY TO COMPLETE
- [ ] A history entry for this feature exists in `@context/history/history.md` (i.e., `/feature explain` was run)

If any gate fails, do not commit. List the gates and what to do.

## Direct-to-main flow (default)

1. Stage all relevant changes:
   ```bash
   git add -A
   ```
   (Skip secrets / .env files. Confirm with user if anything sensitive appears.)

2. **Compose the commit message** — Conventional Commit style:
   ```
   {type}({scope}): {short title}

   {body — 1-3 bullet points: what/why}
   ```
   - `type` from `## Type` (feat / fix / refactor / chore / docs / test)
   - `scope` from epic or affected area (optional, e.g. `feat(auth): ...`)
   - **Never** include `Co-Authored-By: Claude`, `🤖 Generated with Claude Code`, or any AI attribution.

3. Commit:
   ```bash
   git commit -m "$(cat <<'EOF'
   {type}({scope}): {short title}

   {body}
   EOF
   )"
   ```

4. Switch to main, fast-forward merge, delete local branch:
   ```bash
   git checkout main
   git merge --ff-only {type}/{slug}
   git branch -d {type}/{slug}
   ```

5. **Reset `current-feature.md`** to the empty rich-schema template (use the same template the framework ships — read it from a fresh checkout if you've forgotten the shape, or from a known-good prior state).

6. Commit the reset:
   ```bash
   git add context/current-feature.md
   git commit -m "chore: reset current-feature.md after {issue-name}"
   ```

7. **Update the issue file** at `context/issues/{name}.md`:
   - `## Status` → `Complete`
   - `## Completion Notes` → branch, commit SHA, merged date

8. **Update the parent epic** at `context/epics/{epic}.md`:
   - Tick the Child Issues checkbox for this issue
   - If all child issues now complete: set epic Status to `Complete` (else leave In Progress)

9. Commit the metadata updates:
   ```bash
   git add context/issues/ context/epics/
   git commit -m "chore: mark {issue-name} complete"
   ```

10. **Push** — single push, all changes:
    ```bash
    git push origin main
    ```
    If the feature branch was previously pushed to origin, delete it remotely:
    ```bash
    git push origin --delete {type}/{slug}
    ```

11. Report success and suggest:
    `Merged. Run /feature sync-github (if using GitHub mirror) and /feature retro (if anything surprised you).`

## PR flow (`--pr`)

1. Same gates as direct flow.
2. Stage and commit on the feature branch (steps 1-3 above).
3. **Push the branch**:
   ```bash
   git push -u origin {type}/{slug}
   ```
4. **Open a PR**:
   ```bash
   gh pr create --title "{type}({scope}): {short title}" --body "$(cat <<'EOF'
   ## Summary
   {body bullets}

   ## Test plan
   - [x] Tests pass: {evidence}
   - [x] Build passes
   - [x] Manual QA: {summary}

   Closes #{github-issue-number-if-mirrored}
   EOF
   )"
   ```
   **Never** include AI attribution in the PR body.

5. Do NOT merge. Do NOT reset `current-feature.md` yet (PR may need updates). Tell the user the PR URL and:
   `PR opened: {url}. After merge, run /feature complete (no flag) on the merged main to do the local cleanup, then /feature sync-github and /feature retro.`

## Hard rules

- Refuse if any gate fails. Do not partially complete.
- Never push mid-feature. Single push at the end of direct flow.
- Never include AI attribution in commits, PR bodies, or any artifact.
- Use `git merge --ff-only` for direct flow — fail loud if a fast-forward isn't possible (means main moved forward; user needs to rebase).
- Do not skip hooks (no `--no-verify`).

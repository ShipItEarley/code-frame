# Validate Action

Check whether the loaded issue is implementation-ready. Returns one of: **READY** / **NEEDS_CLARIFICATION** / **TOO_LARGE** / **BLOCKED_BY_DEPENDENCY**.

Validate runs in two passes (mechanical checklist + adversarial scrutiny) and outputs a structured verdict.

## Steps

1. **Read the loaded issue** from `@context/current-feature.md`. If `Source → Local Issue` is empty, error: `Run /feature load first`.

2. **Pass 1 — Mechanical Checklist**:
   - [ ] Goal is stated clearly
   - [ ] Non-Goals are listed (or explicitly empty)
   - [ ] 3–7 Acceptance Criteria, each individually testable
   - [ ] Test Plan present (Automated + Manual sections, both populated or marked N/A with reason)
   - [ ] Affected Areas identified (table populated, including N/A rows)
   - [ ] Architecture Notes present (or explicitly N/A)
   - [ ] Dependencies → Blocked by satisfied (each referenced issue has Status: Complete)
   - [ ] Scope: ≤7 acceptance criteria AND ≤5 implementation slices anticipated

3. **Pass 2 — Adversarial Scrutiny**: read the issue critically and surface specific concerns. Don't rubber-stamp. Look for:
   - Vague acceptance criteria ("works correctly", "user can do X" without specifics)
   - Missing edge cases (empty state, error state, auth boundaries, concurrent writes)
   - Implicit assumptions (a referenced module/component that may not exist)
   - Affected Areas marked but no concrete change described in Implementation Notes
   - Test Plan that wouldn't actually catch a regression in this slice
   - Dependency listed as Blocked-by where the dependency itself isn't Complete

4. **Pass 3 — Scope Check** (only if Pass 1/2 hint at size):
   - **Hard counts**: >7 criteria OR >5 slices anticipated → TOO_LARGE
   - **Soft judgment**: even within counts, if the diff would touch >5 files across >3 layers (UI + DB + auth + external + ...) and review wouldn't fit in ~30 minutes → TOO_LARGE
   - If TOO_LARGE, propose a SPLIT: 2–3 candidate sub-issues with criteria assigned to each.

5. **Determine verdict**:
   - **READY** — checklist all green, no blocking adversarial concerns, scope OK
   - **NEEDS_CLARIFICATION** — checklist has misses OR adversarial pass found concrete gaps
   - **TOO_LARGE** — scope check failed; produces SPLIT proposal
   - **BLOCKED_BY_DEPENDENCY** — Blocked-by issue exists and is not Complete

6. **Output** — structured, in this exact shape:

```
## Validate: {issue-name}

### Checklist
- [x] / [ ] item — note if missing

### Adversarial Concerns
- Concern 1 (cite section/criterion)
- Concern 2

### Scope
- Acceptance criteria: N
- Anticipated slices: N
- Layers touched: list
- Verdict: SMALL | MEDIUM | TOO_LARGE

### Verdict: {READY | NEEDS_CLARIFICATION | TOO_LARGE | BLOCKED_BY_DEPENDENCY}

### To unblock:
1. Specific action 1
2. Specific action 2
```

7. **If invoked standalone**: print the verdict and stop. Do not modify `current-feature.md` Status.

8. **If invoked from `start`**: same output. `start` reads the verdict; if not READY, `start` aborts with the To-unblock list and does not create a branch.

# Plan Critique — Sprint 2

## Concerns

### C-001: T-211 Notes quoted smoke-test command lacks the literal `lean --version` needle asserted by `test_ci_workflow_lean_steps`
- **Where:** `build-plan.md` T-211 Notes step 4 / `test-plan.md` T-211 `test_ci_workflow_lean_steps`
- **Quote:** "`\"$TC_DIR/bin/lean\" --version`" vs "`lean --version` present"
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Closing quote sits between `lean` and ` --version` in quoted path command so substring `lean --version` absent if copied literally. (Round 1, 2, 3 items verified resolved.)
- **Suggested response:** fix-in-plan — `export PATH="$TC_DIR/bin:$PATH"` then bare `lean --version` and `lake --version` lines.

### C-002: Checkpoint-push CI flow leaves INT-0004 `realized` timing and publishing of post-checkpoint evidence commits unspecified
- **Where:** `test-plan.md` `e2e_hosted_ci_matrices` / `build-plan.md` `## Intents` INT-0004
- **Failure mode:** e2e-drift
- **Why it matters:** `open-pr` is refused until after `close-sprint.sh`; push happens after close and after pre-close Loop reconciliation, and `sprint-2: record checkpoint` plus CI addendum commits are local-only unless pushed again.
- **Suggested response:** fix-in-plan — (1) hold INT-0004 `active` pre-close and apply `active → realized` + `test-report.md`/`integration-tests.md` CI addendum together in a post-checkpoint Loop commit once hosted CI is green (keeping `active` and fix-forwarding on CI failure); (2) push checkpoint/confirmation/fix-forward commits to `origin/dev` before ending turn so open PR contains them and CI runs green on final PR head, never merging PR.

### C-003: T-208 Notes mapping recipe omits `GLN-011` from the `GLN-001`…`GLN-019` enumeration
- **Where:** `build-plan.md` T-208 Notes mapping recipe
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Notes enumerated 18 of 19 GLN IDs without mentioning `GLN-011`.
- **Suggested response:** fix-in-plan — add explicit `GLN-011` `MODEL+OPEN` entry citing `validateV01`.

## Confidence
proceed-with-caveats

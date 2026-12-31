# Test Critique — Sprint 0

## Concerns

### Round 1 — initial adversarial review (verdict: proceed-with-caveats)

#### C-001: Hosted-CI-pending caveat absent from result artifacts
- **Where:** unit-tests.md header / e2e-tests.md CI-workflow section / INT-0001 AC5
- **Quote:** "**Canonical runner:** cargo test --all (same command set as .github/workflows/sprint-loops-ci.yml)" … no result doc anywhere states that GitHub-hosted CI has never executed (dev branch never pushed; checkpoint PR opens in the Loop phase).
- **Failure mode:** evidence-drift
- **Why it matters:** The recording is independently corroborated as honest (head SHA matches; command sets byte-identical to the workflow; category counts consistent with code on disk), but a reader of the artifacts alone could infer hosted CI is live when its very first execution has not happened.
- **Suggested response:** defer-with-rationale — accept local confirmations under the schema's "local confirmations only" provision; require test-report.md to state explicitly that hosted CI has not yet run and what triggers the first hosted run.

#### C-002: CI-workflow guard test asserts by bare substring containment
- **Where:** tests/ci_workflow.rs test_ci_workflow_runs_cargo_test / build-plan T-009 EARS-1
- **Quote:** for cmd in ["cargo fmt --check", "cargo clippy", "cargo test"] { assert!(wf.contains(cmd), ...) } and assert!(wf.contains("dev"), ...)
- **Failure mode:** weak-assertion
- **Why it matters:** contains cannot distinguish a run: step from a comment or prose; a workflow merely mentioning the commands (or containing "dev" inside any word) would pass while executing nothing — defeating the green-by-nothing guard the test exists for. Current workflow genuinely satisfies the checks; this is regression-resilience hardening.
- **Suggested response:** tighten-assertion — require commands on actual `- run:` lines and `dev` within a real `branches:` list entry, std-only.

### Primary-agent responses to Round 1

- **C-001: defer-with-rationale applied.** Explicit hosted-CI caveat added to the e2e-tests.md header ("GitHub-hosted CI has not executed yet — the dev branch exists only locally; its first hosted run is triggered by the Loop-phase checkpoint PR (work → main, human-approve profile)"); test-report.md carries the full statement in its CI Confirmation section. Local canonical confirmations remain the recorded evidence under the schema provision; AC5's conditional wording ("once host CI configuration exists") is satisfied by the committed, content-tested workflow definition.
- **C-002: tighten-assertion applied (commit 7fada32).** test_ci_workflow_runs_cargo_test now collects trimmed lines starting with "- run:" and requires each mandated command on one of them (non-empty step list asserted), and requires `dev` inside a line starting with "branches:" instead of bare containment. Re-verified green; hardened scan errs toward failing loudly on exotic YAML rather than passing falsely.

### Round 2 — verification re-review: both concerns RESOLVED

- C-001 RESOLVED — e2e-tests.md carries the exact missing disclosure ("the workflow *content* tests verify the definition that will run, not a past run"); report requirement fulfilled in test-report.md CI Confirmation.
- C-002 RESOLVED — hardened `- run:` scan and `branches:` prefix check verified against the unchanged workflow file; comment-only mentions would now fail. Corroboration: single-commit diff 2f777e1..7fada32 touching only tests/ci_workflow.rs (+27/-5); head SHAs match all three result docs; category counts internally consistent (30 unit-category / 7 integration / 4 e2e).
- New concerns: none — the amendment introduces no timing, shared-state, randomness, or external-dependency exposure; the branches: prefix check cannot match commented prose (trimmed comment lines begin with '#').

## Confidence
clean

# Copy-and-paste prompts

## Phase 1 — Sol High / Opus Medium
Read DEVELOPMENT_ROADMAP.md and PHASE_1_EMULATOR.md. Implement Phase 1 only, starting with the compatibility probe. Follow repository rules. Build and verify each milestone, commit verified changes, update the roadmap and stop at the phase boundary. Keep output concise.

## Phase 2 — Sol High / Opus Medium
Read DEVELOPMENT_ROADMAP.md, TESTING.md and PHASE_2_TESTS.md. Confirm Phase 1 acceptance and implement the initial regression batch only. Verify expected behaviour, run tests, commit and update the roadmap. Stop after the batch.

## Expand tests — Luna High / Sonnet Medium
; +==================================================================+
; |You can reuse this prompt whenever you want more automated tests. |
; +==================================================================+
Read TESTING.md and the Phase 2 backlog. Add the next small batch of relevant regression tests using existing helpers. Run and commit verified tests, update coverage and roadmap. Do not redesign the harness unless blocked.

## Phase 3 — Sol Medium / Opus Medium
Read DEVELOPMENT_ROADMAP.md, TESTING.md and PHASE_3_BENCHMARKS.md. Implement reproducible performance benchmarks only. Record actual baseline results, commit verified changes and update the roadmap.

## Phase 4 — Luna High / Sonnet Medium
Read DEVELOPMENT_ROADMAP.md and PHASE_4_TOOLS.md. Implement the initial offline content tools only. Reuse existing scripts, verify on fixtures, document, commit and update the roadmap.

## Phase 5 — Sol High / Opus Medium
; +==========================================================================================================+
; | This phase is optional. You may find that the offline development scripts alone meet many of your needs. |
; +==========================================================================================================+
Read DEVELOPMENT_ROADMAP.md and PHASE_5_LOCAL_AI.md. Evaluate local AI compatibility and propose a minimal pilot. Ask before large downloads or new runtime installation. Verify offline operation and report limitations.

## Resume with either agent
Read DEVELOPMENT_ROADMAP.md and the specification for the active phase. Inspect Git status and recent relevant commits. Resume the next unfinished milestone without repeating verified work. Run relevant tests, commit verified changes and update the roadmap. Stop at the requested phase boundary.

## Before switching agents
Update DEVELOPMENT_ROADMAP.md with actual progress, verified commands/results, commits, blockers and the next concrete action. Preserve unrelated edits. Keep the handoff concise; do not start another milestone.

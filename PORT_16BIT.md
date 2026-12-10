
# Johto Frontier — 16-bit Migration

## Objective

Port 16-bit Pokémon and move indexes from the supplied
pokecrystal16 reference repository: C:\cygwin64\home\RaJah239\aaron into Johto Frontier.

Johto Frontier remains the base project.

Preserve all existing content, graphics, animations,
mechanics, optimisations and custom features.

## Constraints

- Adapt the reference implementation; do not blindly copy.
- Never modify the reference repository.
- Do not add permanent Pokémon or moves during migration.
- Preserve existing species and move ordering.
- Do not convert items unless an unavoidable dependency exists.
- Save-file compatibility is not required.
- Preserve existing RGBDS compatibility where practical.
- Avoid unrelated refactoring and optimisation.
- Preserve custom mechanics throughout the migration.
- Distinguish global indexes from runtime IDs, effects
  and animation IDs.
- Preserve reserved values and index lifetimes.
- Account for all custom garbage collection roots.
- Never truncate a 16-bit index into an 8-bit value.

## Migration Phases

### M0 — Analysis

Read and compare both repositories.

Identify reference commits, index architecture,
dependencies, memory requirements, affected subsystems
and conflicts with custom mechanics.

Determine whether Pokémon and moves can be converted
independently.

Record findings and implementation order in
PORT_ANALYSIS.md.

Do not modify the game engine.
Stop for user review after analysis.

### M1 — Baseline

Create a dedicated migration branch.
Verify build, tests, benchmarks and memory usage.
Record baseline commit and results.
Preserve documented expected failures.

### M2 — Index Infrastructure

Port the required conversion, allocation, lookup,
garbage collection and memory infrastructure.

Preserve existing behaviour.
Respect dependencies identified during M0.

### M3 — Pokémon Conversion

Convert all relevant Pokémon-related subsystems:

- Constants and global indexes
- Storage, party, enemy party and Day Care
- Base data, names, graphics, cries and animations
- Encounters, fishing, gifts and scripts
- Trainers and battle facilities
- Pokédex, seen and caught flags
- Evolution, breeding and eggs
- Abilities and species-specific mechanics
- Custom systems and hardcoded comparisons

Integrate and test each coherent subsystem.

### M4 — Pokémon Validation

Test valid indexes below and above 255.
Test reserved and invalid indexes separately.

Verify encounters, capture, storage, retrieval,
evolution, battles, graphics and new-format saves.

Test index allocation, reuse and garbage collection
where applicable.

Do not permanently expand the Pokémon roster.

### M5 — Move Conversion

Convert all relevant move-related subsystems:

- Constants and global indexes
- Move data, names and descriptions
- Movesets and learnsets
- TMs, HMs, tutors and Move Reminder (the Reminder streams up to 250 offered moves from ROM and refuses a longer source whole; see PORT_PROGRESS.md M6b)
- Battle move selection and PP handling
- Move effects and animations
- Battle AI and switching AI
- Enemy move information
- Custom moves and hardcoded comparisons

Integrate and test each coherent subsystem.

### M6 — Move Validation

Test valid move indexes below and above 255.

Verify learning, forgetting, PP, damage, effects,
animations, AI, move restrictions and save/load.

Test index allocation, reuse and garbage collection
where applicable.

Do not permanently expand the move roster.

### M7 — Integration Audit

Audit all affected custom systems.

Prioritise battle AI, abilities, custom moves,
battle facilities, Grand Gauntlet, scaling,
Pokédex, species-specific items and enemy information.

Identify remaining 8-bit assumptions, invalid
comparisons, structure offsets and table limitations.

### M7 result

Done, awaiting review: tutormove word operand, identity audit fixes (Plaza names, EvolutionMoves, static-move egg lists, AI cp_move), single flag definitions, validator coverage of tutormove. Details in PORT_PROGRESS.md M7. The Battle Plaza tutor list remains a static-ID byte list by design.

### M8 — Performance and Memory

M6c measured (no optimisation): production 27 / 13 / 13 / 199 frames, movedev 27 / 13 / 13 / 198, staticmoves 27 / 11 / 11 / 191; ROM free 455369 bytes on production; M7 production benchmark unchanged and ROM free 60 bytes lower; details in PORT_PROGRESS.md M6c and M7.

Outstanding from M6b-R: the Move Reminder list build costs 4, 13, 45, 98 and 264 frames at 25, 50, 100, 150 and 250 offered moves (quadratic); measure again and reduce.

Compare benchmarks against recorded baselines.

Investigate regressions.
Review ROM, WRAM and SRAM requirements.
Optimise migration-related bottlenecks only.

Do not change the mapper or expand ROM capacity
without documenting the reason and obtaining
approval where necessary.

### M9 — Final Acceptance

Run all relevant automated and manual tests.

Verify indexes above 255, new-format save/load,
existing content and custom features.

Remove temporary testing content from release builds.
Document remaining limitations.
Commit all verified migration work.

## Testing

Available commands:

make
make test
make test-regression
make benchmark
make test-tools

Reported baseline:
- Regression tests: 58 passing, 1 expected failure
- Expected failure: Gauntlet EXP settings
- Movement startup: 27 frames
- Battle turn startup: 8 frames
- AI decision: 8 frames
- Protect execution: 199 frames

Verify these baselines during M1.

Before implementation commits:
- Build successfully.
- Run smoke and regression tests.
- Run relevant feature-specific tests.
- Run tool tests when data formats or tools change.
- Review the diff.

Run the complete test suite and benchmarks at phase
boundaries and after relevant engine changes.

Do not weaken tests to obtain passing results.
Do not hide or introduce expected failures.
Never claim an unexecuted test passed.

## Git

Use a dedicated migration branch.

Make small, coherent, verified commits.
If a subsystem cannot safely be split into buildable
commits, document the atomic migration boundary.

Do not commit broken intermediate implementation.
Do not overwrite unrelated user changes.
Do not squash, push or perform destructive Git
operations without permission.

Update PORT_PROGRESS.md before committing.
Do not attempt to record the hash of the same commit
that contains the progress update.

## Handover

Read PORT_PROGRESS.md before resuming migration work.

Inspect Git status and recent commits.
Verify the recorded state against the repository.
Resume from the exact next task.

Do not repeat completed work without a specific reason.
Do not restart repository-wide analysis each session.

Keep progress concise and current.

## Usage Efficiency

Use targeted searches and relevant source files.
Reuse existing tests, tools and recorded findings.
Avoid repeatedly reading the complete repository.
Keep responses and commit messages concise.

Use stronger models for architectural changes,
memory corruption and difficult integration failures.
Use cheaper models for routine conversions.

Stop at phase boundaries for user review.

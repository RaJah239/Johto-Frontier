# Johto Frontier — 16-bit Pokémon and Move Migration

## Objective

Port the 16-bit Pokémon and move index systems from the supplied CrystalShireEngine via this repo: C:\cygwin64\home\RaJah239\CSE  into Johto Frontier, this repo: C:\cygwin64\home\RaJah239\JTest. Johto Frontier must remain the base project. Do not rebuild it on top of CrystalShireEngine. Remove the existing 8-bit global Pokémon and move index limitations while preserving all existing features, mechanics, content and optimisations. You have permission to edit and read files and make commits.

## Rules

- Follow existing repository coding conventions.
- Use pokecrystal16 as the reference implementation; adapt rather than blindly copy.
- Preserve all custom mechanics, features, Pokémon and move ordering, names, stats and behaviour.
- Do not add new Pokémon or moves during this migration.
- Do not convert items to 16-bit unless strictly required by a dependency; document any such dependency first.
- Backwards save compatibility is not required.
- Preserve graphics, animations, sound engine, maps and interfaces.
- Avoid unnecessary refactoring and unrelated changes.
- Prioritise execution speed and efficient ROM, WRAM and SRAM usage.
- Preserve existing RGBDS compatibility where practical.
- Never modify the reference repository.

## Phase 1 — Analysis

- Identify the reference repository's Pokémon and move index conversion commits.
- Compare the reference implementation against Johto Frontier.
- Identify affected files, routines, macros, data structures and dependencies.
- Identify conflicts with custom implementations and required ROM, WRAM and SRAM changes.
- Establish the migration order and record the plan in PORT_PROGRESS.md.
- Record the baseline build status.

Do not assume that Johto Frontier uses vanilla pokecrystal structures or behaviour.

## Phase 2 — 16-bit Pokémon

Port all applicable changes to:

- Pokémon constants and index conversion tables.
- Index allocation, lookup and garbage collection.
- Pokémon data structures, WRAM and SRAM.
- Party and enemy Pokémon, PC storage and Day Care.
- Base data, names, cries, icons and palettes.
- Front and back pictures, sprite animations and footprints.
- Pokédex entries, ordering and seen/caught flags.
- Evolutions and breeding.
- Wild encounters and fishing.
- Trainer parties and battle facilities.
- Pokémon-related script commands, menus and selection interfaces.
- Custom species-specific mechanics and all other Pokémon index references.

Preserve the reference implementation's distinction between persistent Pokémon indexes and temporary runtime IDs where applicable. Do not indiscriminately replace every 8-bit Pokémon ID with a 16-bit value. Track index lifetimes, reserved values and garbage collection roots, including custom storage locations.

## Phase 3 — 16-bit Moves

Port all applicable changes to:

- Move constants and index conversion tables.
- Index allocation, lookup and garbage collection.
- Move data, attributes, names and descriptions.
- Pokémon movesets and learnsets, including evolution-related move learning.
- TMs, HMs, move tutors, move reminder and move deletion.
- Trainer parties and battle move selection.
- Move effects and animations.
- Move-related script commands and menus.
- Custom move effects and mechanics.
- Battle AI and switching AI.
- All other move index references.

Distinguish between move indexes, runtime move IDs, move effects and animation IDs. Preserve the reference architecture rather than unnecessarily expanding every move-related variable to 16 bits. Account for reserved values, index lifetimes and custom garbage collection roots.

## Phase 4 — Custom Feature Integration

Adapt every affected Johto Frontier feature, paying particular attention to:

- Custom battle AI, damage and knockout calculations.
- Enemy move and item information.
- Custom abilities, species-specific abilities and move effects.
- Trainer level scaling.
- Battle facilities and Grand Gauntlet.
- Pokémon-specific held-item effects.
- Custom encounter and capture mechanics.
- Custom Pokédex and menus.
- Hardcoded Pokémon or move comparisons.

Search the entire repository for assumptions involving 8-bit indexes, one-byte table entries, register widths, structure offsets, terminators and hardcoded index limitations. Ensure no custom feature is silently removed or replaced with its vanilla equivalent.

## Phase 5 — Memory and Build Integration

- Resolve migration-related ROM, WRAM and SRAM layout conflicts.
- Preserve runtime performance wherever possible.
- Update affected macros, assertions, build tools, table lengths and structure offsets.
- Review index table capacity and memory requirements.
- Expand ROM capacity if required, preserving the current mapper unless a change is necessary.
- Resolve compilation and linking errors introduced by the migration.

Build the ROM at logical migration checkpoints. Extensive gameplay testing, regression testing and behavioural bug fixing are outside the scope of this migration and will be performed separately.

## Commits

- Create a dedicated migration branch.
- Make small, logical commits throughout the migration.
- Commit after completing coherent groups of related changes.
- Prefer buildable checkpoints.
- Never describe an unverified change as tested.
- Do not squash migration commits or push changes unless instructed.
- Do not overwrite unrelated user changes.

## Progress and Handover

Maintain PORT_PROGRESS.md throughout the migration. Record:

- Reference repository, branch and commit.
- Current migration phase, completed and remaining tasks.
- Relevant commit hashes, modified systems and architectural decisions.
- Unresolved conflicts, build status and known limitations.
- Exact next task.

Update this file as each logical task is completed, before committing. Refer to previous commit hashes rather than attempting to record the hash of the commit containing the current progress update.

Any AI agent must be able to continue using the repository, Git history and PORT_PROGRESS.md without access to previous conversations.

When resuming:

1. Read PORT_16BIT.md and PORT_PROGRESS.md.
2. Inspect current Git status and recent commits.
3. Verify recorded progress against the repository, including any uncommitted work.
4. Continue from the next incomplete task.
5. Do not repeat completed work without a specific technical reason.

## Completion Criteria

- The 16-bit Pokémon and move index systems are integrated.
- All affected Johto Frontier systems have been adapted.
- Existing custom features remain implemented.
- The code no longer relies on the original 8-bit global species and move index limits.
- The ROM successfully builds.
- All migration changes are committed.
- PORT_PROGRESS.md documents the completed migration and outstanding testing requirements.

Do not claim that the game is bug-free merely because it builds successfully. Work autonomously through the migration. Only request clarification when a major architectural decision cannot reasonably be resolved from the existing repositories.

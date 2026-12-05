# Phase 1 — Emulator integration

Goal: establish a small, reproducible offline harness, not a comprehensive suite.

1. Inspect existing build targets, ROM/symbol outputs, RGBDS version, Python and WSL environment. Record baseline build results. Preserve the existing toolchain.
2. Probe PyBoy compatibility with the actual ROM, mapper and ROM size before investing in helpers. Use a local ignored virtual environment and pinned PyBoy/pytest dependencies. If incompatible, report evidence and evaluate SameBoy's library/headless interface; stop before a major alternate implementation.
3. Implement reusable headless helpers for button press/release, bounded frame advancement, memory reads/writes, symbol resolution (including banked ROM/WRAM), screenshots, save states and routine hooks where supported. Validate bank handling rather than assuming addresses are unique. Use temporary per-test saves and deterministic inputs; do not touch personal saves. Disable throttling where supported. Bound execution and clean up instances.
4. Smoke tests: load the built ROM, reach title screen, start a new game, complete required intro/starter steps, reach controllable overworld, verify movement via actual state changes, verify symbol reads. Assert meaningful outcomes; do not count emulator startup alone as gameplay success. Document any unsupported capability.
5. Provide one documented build-and-test command (prefer make test if no conflict), concise failure diagnostics and optional artifacts. Create TESTING.md with setup, commands, helpers and examples. Ignore virtualenv, caches, generated ROM/test artifacts as appropriate without overriding existing tracked files.

Acceptance: clean build, smoke tests demonstrably pass on current ROM, repeat runs offline after setup, personal saves untouched. Commit verified milestones and update roadmap. Stop before Phase 2. If a blocker prevents acceptance, report it and leave status incomplete.

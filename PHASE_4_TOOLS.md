# Phase 4 — Offline content tools

Build small Python CLI tools incrementally for repetitive tasks. First inspect actual formats and existing tools; reuse them. Start with a read-only validator and a base-stat or trainer-party editor. Later, on request, add encounter editing, species/move data helpers and asset/reference checks. Do not attempt automatic novel assembly mechanics or a 16-bit migration.

Requirements: dry-run by default for edits, explicit apply flag, clear diffs, validate constants/references and bounds against actual engine limits, preserve formatting and unrelated data, refuse ambiguous input, avoid destructive changes, build/test after edits. Use temporary fixtures for tool tests. No network or AI required after setup. Document examples in TOOLS.md. Commit verified batches and update roadmap. Stop after initial tools; expand only when requested.

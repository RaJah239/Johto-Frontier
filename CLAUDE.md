# Repository Rules

- Use `jmp` instead of `jp` for ordinary direct jumps.
- Optimise to `jr` where possible.
- Optimise `farcall` + `ret` to `farjp` where safe.
- Prioritise speed and memory efficiency.
- Preserve existing custom features.
- Avoid unrelated changes.
- Make logical Git commits.
- Keep responses concise.
- Do not include links or AI attribution in commits.

For the 16-bit migration, follow PORT_16BIT.md and maintain PORT_PROGRESS.md. Read these files only when working on the migration. Resume from recorded progress and verify it against Git history.

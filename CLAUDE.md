# Repository Rules

- Use `jmp` instead of `jp` for ordinary direct jumps.
- Optimise to `jr` where possible.
- Optimise `farcall` + `ret` to `farjp` where safe.
- Prioritise speed and memory efficiency.
- Preserve existing custom features.
- Avoid unrelated changes.
- Build and test changes before committing.
- Make logical Git commits.
- Keep responses concise.
- Do not include links or AI attribution in commits.

For 16-bit migration tasks, read PORT_16BIT.md and
PORT_PROGRESS.md.

Consult relevant sections of PORT_ANALYSIS.md.

Maintain PORT_PROGRESS.md and resume from its
recorded next task.

Do not read migration or historical phase documents
for unrelated tasks.

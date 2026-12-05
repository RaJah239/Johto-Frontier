# Start here

Copy AGENTS.md, CLAUDE.md, DEVELOPMENT_ROADMAP.md and the five PHASE files into the root of Johto Frontier. Back up and merge any important existing agent rules rather than blindly replacing them. Keep this guide and PROMPTS.md outside the repo if desired. These are instructions, not installed software or implemented tests. TESTING.md, TOOLS.md and LOCAL_AI.md will be created by the coding agent when applicable.

Use a clean branch or checkpoint commit before starting. Open Codex or Claude Code in the existing WSL repository, with access to its terminal. Submit only the relevant prompt from PROMPTS.md. Initial dependency downloads may need network permission; normal tests should work offline afterwards. Do not copy personal saves into test fixtures.

Suggested settings (not benchmarked): Codex Sol High for phase 1/2 architecture and phase 5; Sol Medium for benchmarks; Luna High for routine tests and content scripts; Astra only for persistent hard blockers. Claude Opus Medium for architecture, Sonnet Medium for routine work. Escalate only if needed. Stop between milestones when usage is low.

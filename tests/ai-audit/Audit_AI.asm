/caveman

Audit my battle engine (engine/battle, engine/abilities, and the move, item, type and ability data they use) for bugs, oddities and rules that don't do what they should. This is about the engine, not the AI's decisions. Find and prove the problems first. Do not fix anything until I approve the list.

Work from a ledger, docs/engine_audit.md. If it exists, read it first and continue from its first unfinished item. Do not start over. Also read docs/battle_audit.md (the earlier AI audit): reuse its Coverage, Rules and Findings, don't re-report what is fixed or listed under "Needs decision", and start with the files it lists as unread or partly read.

WHAT COUNTS AS CORRECT
This is a custom game, so don't assume the official rules apply. Compare the engine with, in this order:
1. my own docs and code comments
2. the in-game move, ability and item descriptions
3. how the same rule works elsewhere in the engine, and for the other side
4. the official games, only as a hint
If these disagree, or the behaviour may be intentional, mark it "needs decision". Don't call it a bug.

1. LEDGER. If it is missing, create it with:
   - Coverage: every file in scope, marked unread / partly read / read, with line ranges.
   - Rules: every move effect, ability, held item, status, weather, hazard, screen, trapping, switching and turn-order rule. For each: where it is, what it should do and which source says so, and correct / wrong / needs decision / untested.
   - Findings: ID, file:line, exact failing case, what happens, what should happen, severity, and status (suspected / confirmed / rejected / intended / needs decision / fixed).

2. LOOK FOR
   - player and enemy treated differently for the same rule
   - values left over from an earlier move, turn, mon or battle
   - effects that should end or reset but don't: on switching, fainting, Baton Pass, Transform, battle end
   - wrong order: priority, Speed ties, end-of-turn effects, entry hazards and abilities, both mons fainting
   - damage: overflow, rounding, minimum 1, caps, critical hits, boosts applied twice or not at all, multi-hit and fixed damage
   - PP, accuracy, evasion, secondary-effect chances, and Struggle
   - 16-bit species and move IDs compared as 8-bit, wrong bank reads, registers or flags lost across calls, stack use
   - text, HUD, HP bars, Battle Info and the damage preview showing something other than what really happened
   - differences between wild, trainer, link and Battle Tower battles
   - descriptions that don't match the effect
   - softlocks and crashes

3. TESTS. Read TESTING.md and reuse tests/emulator/battle_lab.py. Build table-driven tests that run real moves and turns through the engine, for both sides. Cover, in this order:
   a. each move effect: success, failure, and what it changes
   b. damage, with every ability, item, weather and screen that affects it
   c. status, accuracy, priority and turn order
   d. end of turn, hazards, switching, fainting and send-outs
   e. abilities and held items: when they trigger, and when they must not
   f. pairs that can interact: abilities with items, Substitute, Protect, Transform, Baton Pass, Neutralizing Gas, Mold Breaker, Trick Room
   Test every single rule first, then the pairs. List the combinations you skip.

4. CONFIRM. Reproduce every finding with a test that fails before reporting it as a bug. If it can't be reproduced, mark it rejected and say why. Don't report guesses as bugs. Don't commit failing tests: keep them ready for the fix.

5. REPORT, then wait for me. List confirmed bugs, highest impact first, each with one plain-English example from a real battle. Then list the "needs decision" items with your recommendation.

6. FIX, only what I approve, one small local commit per fix, with its regression test. If a rule changes:
   - update the AI's copy of it (simulation, scoring, switching) and its tests
   - check the AI's time savers: a new rule in a simulated turn needs a check in .Special in engine/battle/ai/plain_fight.asm, and anything new that affects damage must be in the key in engine/battle/ai/hits_memo.asm
   - run tools/benchmark_ai.py --compare benchmarks/ai_thinking.json: the worst turn is 91 frames now and must not get noticeably slower
   - update the descriptions, docs/battle_audit.md and "files/BATTLE AI.md" if they are now wrong

RULES
- Never weaken a test. Never call something verified unless a test ran and passed.
- Run relevant tests before each commit, and the full suite after significant engine changes, in two halves at the same time (about 20 minutes).
- Preserve unrelated behaviour. Breaking saves is fine. ROM0 and WRAM0 are nearly full, so check the .map file before adding to them.
- Update the ledger after every batch, so another session can continue.
- No AI attribution in commits. Do not push.
- Do not stop after the first few finds. Continue until every file is read and every rule has a result, or you run out of room.

End each run with: confirmed bugs, test results, what is still unread or untested, decisions you need from me, and the next ledger item.
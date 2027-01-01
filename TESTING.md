# Emulator tests

Run these commands in this repository under WSL. The existing RGBDS 0.7.0
toolchain and Python 3.12 are used; no emulator binary or system packages are
installed by the test target.

## One-time setup

```sh
python3 -m venv .venv
.venv/bin/pip install -r tests/emulator/requirements.txt
```

If WSL Python lacks `ensurepip`, create the same ignored environment with a
local `virtualenv` bootstrap instead:

```sh
python3 -m pip install --target /tmp/ja-virtualenv-bootstrap virtualenv==20.35.4
PYTHONPATH=/tmp/ja-virtualenv-bootstrap python3 -m virtualenv .venv
.venv/bin/pip install -r tests/emulator/requirements.txt
```

## Build and test

```sh
make test
```

This command builds `johtofrontier.gbc` and its matching `.sym` file,
checks the actual 4 MiB MBC30 ROM with `tests/emulator/probe.py`, then runs every
`test_*.py` in `tests/emulator` (the full suite; new test files need no
registration). pytest-xdist runs it on every core, each test file on one worker
(about 29 minutes on 4 cores, 5416 tests); `make test TEST_JOBS=0` runs it
serially, `TEST_JOBS=2` on two workers. A test must not depend on another
file's tests having run first. After setup, it needs no network access. The probe
checks the top ROM bank, symbol lookup, a title hook, and save-state support. The tests exercise
banked ROM and WRAM reads, WRAM writes, state restore, a PNG screenshot, the
opening, all three starters, and outdoor movement.

```sh
make test-battle
```

After battle engine edits, run this instead of the full suite. It builds
`johtofrontier.gbc`, runs the probe, then runs only the battle engine's tests
in parallel, the same way as `make test` (`TEST_JOBS` works the same):
`test_engine_audit.py` (the engine's rules), `test_battle_fixes.py` (a regression
test for each battle fix), `test_battle.py` (real battles and whole turns),
`test_battle_audit.py` (the engine's rules against the AI's copies),
`test_hit_cues.py`, `test_ultimate.py` and `test_ai_budget.py` (the AI's thinking-time budget, about 25
seconds). The list is `BATTLE_TESTS` in the Makefile.
About 12 minutes on 4 cores (2252 tests). It runs with `--dist loadgroup`: each file
stays on one worker, except `test_battle.py`, whose tests are spread over all of them
(about 21 minutes on one worker). `SPLIT` in `tests/emulator/conftest.py` lists the
files spread this way; their tests must not depend on each other.

`make test` also runs `test_16bit_tables.py`, which covers the 16-bit species and move
index tables (`docs/16bit_upgrade_plan.md`). It checks the identity-mode home routines,
and calls the real table routines directly to check round trips, reserved IDs, locks, and
garbage collection that keeps party, locked and recent IDs. `Game.call(name, **regs)`
runs any routine from the next `DelayFrame` and returns its registers. During the call
WRAM bank 1 is mapped. Pass `writes={symbol: bytes}` to set inputs at entry and
`reads=[(symbol, length)]` to capture outputs at return; the intro reuses that RAM, so
plain `write`/`read` around a call can race. `rom_bank=` maps a data bank for ROM0
routines.

Garbage-collection roots: `test_16bit_gc_roots.py` reads the release ROM's `.sym` and
`engine/16/table_functions.asm` (no emulation). It lists the RAM labels whose names say
they hold a species or move ID (`...Species`, `...Move`, `...Moves`, struct fields
included; names with "Index" or "Name", and SRAM, are left out). Each must be a byte the
collection scans, or be in `ALLOWED` / `ALLOWED_PATTERNS` with its reason (a 16-bit index,
a slot or count, a copy of a root, or an ID that never lives across an allocation). A new
ID field fails it until it is added to the collection or allowed. Allow-list entries that
became roots, or whose label is gone, fail too. Debug-only labels pass if `ram/*.asm`
still defines them. Only names are checked: an ID field named otherwise (such as
`wBillsPC_BoxList`) is not caught, so name new ID fields as species or moves. Conditional
roots (Bill's PC lists, the Battle Tower records under `BT_RECORDS_F`) count as roots, and
`test_16bit_id_gc.py` checks what each flag keeps.

ID table room: `test_16bit_id_room.py` fills a deliberately impossible peak of distinct
species and moves (Bill's PC box view, a full party, a 6-mon trainer party, the Day-Care,
roamers, dex grid and stale buffers). It allocates 400 fresh indexes per table, about
four collections each, and checks that no held ID lost its index. Run it with `-s` to
print the live counts and headroom, recorded in `docs/16bit_upgrade_plan.md`.

`test_16bit_wild.py`, `test_16bit_wild_misc.py` and `test_16bit_wild_radio.py` (also in `make test`) check the wild
tables that store 16-bit species: grass/water, fishing, trees/rocks, the Bug Contest and
the flee and asleep lists, Oak's radio talk and the Pokegear swarm lookup. They call each encounter picker and Pokedex reader and compare
the result with the tables parsed from ROM. `test_16bit_trainers.py` (also in `make test`)
loads every trainer through `ReadTrainerParty`, `GetTrainerName` and
`SetTrainerBattleLevel` and checks species, items, moves, names and levels; that covers the
field-by-field trainer skip, random parties and scaled parties. `test_16bit_battle_tower.py`
expands every Battle Tower pool record and checks that random picks land on a record.
`test_16bit_learnsets.py` parses every mon's evolutions and learnset (16-bit species and
moves) and calls `SkipEvolutions`, `CheckHowToEvolve`, `GetPreEvolution`, `FillMoves`, both
level-up move checks and `GetRemindableMoves` against it, and the egg move lists through
`GetEggMove` and `GetRemindableEggMoves`. `test_16bit_tmhm.py` checks the TM/HM/tutor list through
`GetTMHMMove`, `FindTMHMMove`, `CanLearnTMHMMove` (against `wBaseTMHM`) and egg TM inheritance. `test_16bit_battle_anims.py` calls
`GetBattleAnimEntry` for every move and special animation ID (-1 down) and checks the script it points at. `test_battle_anim_tiles.py`
walks every battle animation script (no emulation), tracking the sprite tiles each gfx load fills, and checks each `anim_obj` finds its gfx loaded and
draws only loaded tiles of its base frameset, plus the `anim_obj_gfx` counts against the built `.2bpp` files and `BATTLE_BALL_TILES` against every ball. `test_16bit_dex_order.py` runs
`Pokedex_OrderMonsByMode` in each mode against the dex order tables, with all and some mons seen. `test_16bit_script_species.py` calls the script command handlers that take a
16-bit species or move (`setmonval`, `setmoveval`, `loadwildmon`, `checkpoke`, `checkpokelevel`, `getmonname`). `test_16bit_npc_trades.py` checks `GetTradeAttr`, `GetTradeMonNames`, `DoNPCTrade`
and the Pokedex trade check and page against the parsed NPC trade table. `test_16bit_event_mons.py` checks the Pokedex casino, event and gift
mon lists through their area checks and pages. `test_16bit_bug_contest.py` runs `ComputeAIContestantScores`
and checks each placed mon and score against the parsed contestant table. `test_bug_contest_score.py` runs
the player's `ContestScore` (stats, DV, shiny and item bonuses; HP not counted). `test_16bit_party_keeper.py` draws
Grand Gauntlet Party Keeper teams and runs the fallback sweep against the parsed species list. `test_16bit_base_data.py`
checks `GetIndexedTableEntry` with indexes above 255 and reserved indexes, and `GetBaseData` for every mon against `BaseData`.
`test_16bit_names.py` checks `GetPokemonName`, `GetMoveName`, `GetNthString16` and `PrintMoveDescription` (with EGG, `$ff` and 0).
`test_16bit_decorations.py` checks `GetDecorationName` for every poster and doll, whose
16-bit species indexes in `DecorationAttributes` reach past 255.
`test_16bit_move_data.py` checks every `MoveData_Get*` field for every move against `Moves`, and `FillPP`.
`test_16bit_evos_pointers.py` checks `GetEvosAttacksPointer` (bank and address of each species' `dba` entry, and `hEvosAttacksBank`) and `GetEggMovesPointer` for every species, that the evos/attacks data spans more than one section bank, and `GetPreEvolution` against the evolutions parsed from the ROM. `test_16bit_learnsets.py` starts its readers with a stale `hEvosAttacksBank`, so each must find the data's own bank.
`test_16bit_cries.py` checks `GetCryIndex` (with 0, EGG and `$ff` rejected) and `LoadCry` for every species.
`test_16bit_dex_entries.py` checks `GetDexEntryPointer` for every species.
`test_16bit_pics_palettes.py` checks `GetMonROMPalettePointer` (0 to `NUM_POKEMON`, EGG, `$ff`) and `GetFrontpicPointer`.
`test_16bit_icons.py` checks the overworld icon pointer and bank, the mini and mask entries, and the menu icon palette.
`test_16bit_pic_anims.py` checks the animation, idle, frames (with the Kanto/Johto bank) and bitmask pointers, Unown included.
`test_16bit_menu_lists.py` checks Buena's password options, `MonMenuOptions` field move names, `SpriteMons`, the pager icons and the Battle Plaza tutor list.
`test_16bit_dex_order.py` now reads `wPokedexOrder` from WRAM bank 3 as 16-bit words.
`Game.call` takes `wram_bank=` to map another WRAMX bank (default 1).
`test_16bit_species_checks.py` checks `IsInSpeciesList` against each battle, AI and item species list (source and ROM), `IsAegislash`, and that no `cp`/`db`/`lb` of a species constant is left in battle, ability or item code. `Game.call` also returns `zero` (the Z flag).
`test_16bit_ability_lists.py` checks every ability species list (each label in `data/abilities` and the Spikes immunity list) in ROM against its source, `IsInAbilityList` for listed and nearby species, `IsInFarSpeciesList`, and that no byte search (`IsInByteArray`, `IsInArray`, `IsInFarByteList`) follows loading a species list.
`test_16bit_move_checks.py` checks every move list (source and ROM) with `IsInMoveList`, the trap-text (move, data) word table, `CompareMoveIndex` (`cpmove`), `SpeciesHasSureHitAbility` (each type ability over every move, True Horn, Combatant, Drowsy Aura), `AIHasMoveInArray`, the drain healing entries, `MSim_NoUsableMove`'s Struggle and the Dratini gift movesets. Static checks: no `cp` of a move constant, no `ld` of one as an ID (battle animation loads aside), no `db`/`dbw`/`lb` of one in code or battle/move/wild data, and no byte search of a move list.
`test_16bit_battle_move_data.py` checks the battle, AI and ability reads of `Moves` by 16-bit index: `GetMoveDataEntry`, `AILoadMoveStruct` and the `AIGet*Move*` loaders (Hidden Power and Flail aside), `GetMoveData`, `GetMoveDataEffCmd2`, `GetMoveEffect`, `GetMovePower`, the last-turn effect reader and the Gale Wings and Prankster checks, for every move. Static checks: no code but the lookups names `Moves` (only `BANK(Moves)`), and no `dec a` before `GetMoveData`/`GetMoveDataEffCmd2`.
`test_16bit_anim_ids.py` stops at `PlayBattleAnim` and checks the 16-bit `wFXAnimID` for the Bind release (`HandleWrap`, the trapping move's index), `BattleCommand_RaiseSub` and the four weather item animations, with the high byte preset to `$aa`. Static checks: every `LoadAnim`/`BattleItemAnimCommon` call follows an `ldanim`, and every write of the low byte has a high-byte write next to it.
`test_16bit_species_loads.py` checks `Script_loadpikachudata` and the `ldspecies` macro (through `GetPokemonIDFromIndex`, keeping bc, de, hl). Static check: no 8-bit `ld` or `lb` of a species constant is left in engine, home or map code (EGG, a reserved ID, and 16-bit index loads into bc, de or hl aside).
`test_16bit_storage.py` checks stored mons with indexes above 255. `fake_indexes.py` hooks the identity-mode home routines so species index 300 and move index 301 have stand-in IDs ($F0, $F1); the ID-to-index direction answers only for callers in the "Stored Mon Indexes" section, so elsewhere the stand-ins stay real mons and moves. It covers `PackMonIndexes`/`UnpackMonIndexes` (a reserved $fffe species too), a quick-save of the party (with an Egg) and a Day-Care mon checked in both SRAM copies and reloaded from the main and the backup copy, box deposit and withdraw through `SwapStorageBoxSlots` (the newbox entry, `GetStorageIconMon`, `GetStorageBoxMon`'s checksum, an Egg's AltSpecies bit), the Hall of Fame list, its SRAM copy and `HOF_ReadSpecies`, and the Battle Factory team and offer copies. Static checks: every copy of the saved party packs or unpacks, and only the storage files name the stored copies, `SAVEMON_ALTSPECIES` or `wPartyMonIndexHigh`.
`test_16bit_dex_flags.py` checks the Pokedex flags: both arrays hold 512 flags (`MAX_DEX_ORDER_LENGTH`) inside the saved data in WRAM bank 1, `PokedexFlagAction` sets, checks and resets the flag for index bc (300 and 512 included; 0, 513 and reserved indexes write nothing and read as unset), and `SetSeenAndCaughtMon`, `SetSeenMon`, `CheckCaughtMon` and `CheckSeenMon` take the species ID. Static checks: no `dec a` before those calls, and the arrays are only counted or reached through the home routines.
`test_16bit_storage.py` also gives an odd egg (`GiveOddEgg`) and opens a box mon with a damaged checksum (the Bad Egg), each from the real image and from a ROM image patched to the stored form of indexes 300/301.

`test_16bit_breeding.py` breeds an Eevee standing in for species index 300 with a Ditto through `DayCare_InitBreeding` and `DayCare_GiveEgg`, then checks the Egg and the Day-Care mons in the saved party copy (index low byte and high bit), reloads them, and deposits and withdraws the Egg (AltSpecies `0x81`). It also checks `IsDitto`, and statically that no species constant is compared or loaded as a byte in `breeding.asm`, `daycare.asm` or `odd_egg.asm`.

Every `Game` also guards the window stack. It hooks `_PushWindow.done` and fails the test
if a push writes below `wWindowStack`. That boundary is the 16-bit tables in WRAM bank 7.
To log the lowest address each `Game` reached, set `JA_WINDOW_STACK_LOG=<file>`.

## Text compression

Dialogue is Huffman-compressed (	ools/huffman.py, engine/text/huffman.asm). After large text changes, retrain with `python3 tools/huffman.py` (needs `rgbasm` on the PATH or `RGBDS=<dir>/`), rebuild, then check every segment with `python3 tools/huffman.py verify johtofrontier.gbc`. `tests/emulator/test_huffman_text.py` (part of `make test`) checks that compressed ROM text prints what the tables decode, and that a `<CTXT>`/`<HFCONT>` byte in a RAM string is a plain tile. Inline script text (`writethistext`) continuing after a compressed segment is covered by the opening in `test_smoke.py`.

## Initial Phase 2 regressions

```sh
make test-regression
```

This longer command builds the current ROM if needed, reruns the compatibility
probe, then tests save/reload,
one genuine Route 1 wild battle, frostbite, Tyranitar's Sand Stream, Trick Room,
Mystic Dance, Protect, capture, No Guard, Spikes, EXP options, and trainer AI. The
opening and Route 1 setup are shared in `tests/emulator/opening.py` and
`tests/emulator/battle_setup.py`. There are no random step encounters, so the
fixture walks into Route 1 grass and touches a wandering spawn there (its
`WildSpawnScript` battle, as when the player walks into it); with none on the
map, it first adds one (`AddWildSpawn`). For Sand Stream, the enemy species is replaced at
`StartBattle` before BattleIntro initializes it. Frostbite is set on the party
mon before battle initialization. The assertions inspect the battle engine's
resulting stats, HP, weather, and Trick Room counter. The Sand Stream case also
completes a turn and checks that sand remains active while its 255-turn entry
timer decrements. Trick Room, Mystic Dance, and Protect are given to the lead
mon in fixtures and selected through the battle menu; tests verify the
five-turn counter, Special Attack/Speed stage increases, and Protect's first
use block and consecutive-use failure against a controlled damaging move. The
Resilience case verifies that frostbite remains inflicted and deals residual
damage while its Special Attack drop is suppressed. The
Intimidate case replaces the wild opponent with Salamence and verifies the
player Attack stage falls by one on entry. The
capture case throws a fixture-provided Master Ball in a real wild battle and
checks party and Pokédex registration. It waits through the nickname prompt
and battle exit, then verifies a two-ball stack becomes one and the last ball
is removed. A full-party capture case checks the
stored box entry while the party remains full. A boundary case loads Mewtwo and
executes Zen Headbutt, the highest valid species and move IDs. The held-item
case gives the lead mon
Leftovers at partial HP, protects while the opponent uses Growl, and checks the
1/16 max-HP recovery after the turn. The Life Orb case gives the lead mon
Tackle, keeps the opponent to Growl, and checks the 1/10 max-HP recoil after a
successful hit. The No Guard case gives the lead mon
Tyranitar and verifies Tackle hits an underground target.
Choice Band, Choice Specs, and Choice Scarf cases use Tackle and verify each
item locks its user to the move used, and a real switch verifies the Choice
lock clears for the replacement Pokémon. A matched battle-state comparison also
verifies that Choice Band and Choice Specs boost physical and special damage,
respectively. Choice Scarf is tested from the same town snapshot with and
without the item. Party Speed is set to 100 before battle initialization, and
enemy Speed to 120 at its pre-status/item initialization hook. The engine
produces Speed 100 or 150 and reverses actual equal-priority turn order. The
test never overwrites the resulting Scarf-adjusted Speed. A shiny wild battle
(the shiny bit set) checks that the Run command leaves the encounter active.

`tests/emulator/test_shiny.py` covers shininess. It is bit 7
(`MON_SHINY_F`) of the Unown form byte before the DVs, not a DV pattern.
`BattleRandom` is fed fixed values through the link-battle queue. The cases
check:

- `RollShininess` makes 16/4096 values shiny (a 16-bit roll, high byte first,
  below 16), doubled by the Shiny Charm mod when equipped in any slot. Owning it
  unequipped, another mod, or the old item (now the `ITEM_88` placeholder) in
  the bag does not double it.
- `CheckShininess` follows the bit and ignores the DVs.
- Unown letters survive the bit.
- `TRAINERTYPE_SHINY` parties (Insaf, Green) are shiny. The flag reads a
  `db TRUE`/`FALSE` byte per mon after the species; a mixed party loaded from
  WRAM checks each mon's bit and that the DVs after it stay aligned.
- The Shiny Ball, the wild pokepic preroll and eggs set or roll the bit.
- `RollEggShininess` makes eggs shiny 1/128 (one roll below 2 of 256), 1/32
  with one shiny Day-Care parent (Ditto included), 1/16 with two, each doubled
  by the Shiny Charm mod (1/64, 1/16, 1/8). An Unown letter in a parent's form
  byte doesn't count.
- 4096 Battle Tower expansions give about 1/256 shiny.

`tests/emulator/test_dex_tracker.py` covers the Dex Tracker mod. `DexTrackerKO`
counts wild KOs of one species up to 50, restarts at 1 for another species, and
counts nothing unequipped; a real Route 1 KO starts a chain. `RollWildShininess`
(wild battles and the wild pokepic preroll) adds 77/16 to the 16/65536
numerator per KO of the chained species: 1/256 at 50, doubled by the Shiny
Charm; other species, gifts and an unequipped tracker keep the base odds.
Through the real menus, moving the mod between slots keeps the chain and
removing it ends it. The start menu box shows the mini, "×N" or "Max", and a
bar filled 4 px per 5 KOs in a borrowed BG palette given back on exit. Equipping
or removing it from the start menu redraws the overworld with the box shown or
hidden; a regression case checks that redraw no longer overruns the tilemap
into the map's RAM (the mods menu shares `wMenuItemsList`). Closing the
Pokémon screen or Options fades the start menu back in with the box's and the
version label's font slots and the mini's palette already as they settle
(`FinishExitMenu` calls `StartMenu_ReloadBorrowed` before the fade-in).
Closing the Pokédex, the Pokémon screen or Options, with or without the box,
leaves every BG palette in `wBGPals2` white until the fade-in starts, so the
day and weather badges and the mini fade in with the rest instead of showing
first.

`test_gender_changer.py` talks to the Pokecenter 2F gender changer (part of `make test`).
Yes swaps Chris and Kris: `wPlayerGender`, the player sprite, the palette index (red to
blue) and the loaded OBJ palette slot all follow, the player stays put, and a second
visit swaps back. No changes nothing. The spin animation is checked by eye only.
`test_wonder_trade.py` (part of `make test`, about 50 seconds) covers the Pokecenter 2F
Wonder Trade desk. `data/events/wonder_trade_levels.asm` matches
`tools/wonder_trade_table.py` and its ranges (legends 0, 0; level evolutions bound both
ends). `RollWonderTradeShininess` is shiny below 256 of 65536 (512 with the Shiny Charm)
and keeps bc, de and hl. `DoWonderTrade` at levels 5, 40, 70 and 100 gives a species
whose range holds the level, never the given species or a legend, with a table OT name
and gender, a random ID, a gift landmark, an allowed ball, full HP, the steered shiny bit,
and matching trade buffers. 132 seeded trades give all 11 balls, none more than twice its
share. Through the real NPC: Yes, Yes trades the lead (the others
move up), No at either box and an Egg change nothing. The texts and the trade animation
were checked by eye. Not tested: the mail refusal.
`test_custom_teams.py` checks that a registered team keeps its form byte.
`test_follower_palette.py` checks that the follower's colours follow the bit. The trainer AI case
uses the final-attack scoring layer and a fixed tie-break to verify it chooses
Tackle over Growl when the player can KO the enemy.
The Focus Sash case gives the lead mon a full-HP Focus Sash and verifies it
survives a lethal hit at 1 HP.
`test_battle_fixes.py` has a regression test for each fix to the battle engine and the
trainer AI's damage estimates, 1-on-1 simulation, move choice and switching. Most call one
ROM routine on a set-up battle, so they don't cover its place in a whole turn.
Snow's move case uses it in a real battle and checks that snow remains active
after the first turn. It checks the five-turn timer normally and the 16-turn
extension from Weather Rock. The
Spikes case uses the move in a real battle and checks that the opponent's
hazard state is set, and separate switch-in cases check 1/8 max-HP Spikes damage
and super-effective 1/4 max-HP Stealth Rock damage to a newly active party
member. Stealth Rock is also used in a real turn and checked in the opponent's
hazard flags. EXP cases verify that Zero awards no EXP, Scaled EXP
reduces gain for a lower-level wild enemy, and EXP Share awards a nonparticipant
less than the active mon.

`battle_lab.py` sets up any two teams in a trainer battle (`Lab.setup`), gives any ability to any
species (`Lab.ability`) and times one routine in CPU cycles (`Lab.run`). `test_battle_audit.py`
uses it to compare the engine's rules with the AI's copies; `docs/battle_audit.md` is its ledger.
Its Speed cases check that Swift Swim, Chlorophyll, Sand Rush and Slush Rush double Speed in
their weather for the turn order (Trick Room, paralysis and stages included), the AI and the Info tab.
`tools/benchmark_ai.py --compare benchmarks/ai_thinking.json` times the AI's whole decision
(`AIChooseMove` + `AI_PlanSwitch`) over 55 battles and prints each one's choice.

`tools/selfplay_ai.py N [seed] [jobs] --policy random|greedy|smart|lookahead [--sets 16|all] [--rom old.gbc] [--dump file]`
measures the AI's strength: whole 3-on-3 trainer battles in the engine (`BattleTurn`, text and animations off) between
teams drawn from 40 sets (`--sets 16`: the first 16). The player picks a random move, its hardest hit, or (`smart`)
plays like a careful human: it takes a sure KO, heals, sets up or spreads a status when that is safe, else hits
hardest, and sends in its best matchup (with no PP left, any of them Struggles); `lookahead` plays out the next two turns in a model of the two mons out,
for each move and each switch against each of the AI's moves, and also switches by choice. Each of the N team pairs
is played twice, the AI with each team, from a fixed RNG state, so two ROMs play the same battles; `--dump` writes
each battle's result to compare them one by one. The average turns count only battles someone won; a draw (a
stalemate run to the turn limit) is listed apart with its turns. 800 battles take about 3 minutes (6 jobs; `lookahead` about 13);
the AI won 70.8% vs greedy, 59.1% vs smart and 50.1% vs lookahead (`400 31 6`, F94; `test_selfplay_tool.py`).

`tools/benchmark_menu.py` plays the same battles in real frames and presses A at 0, 30, 60 and 120 frames after the
menu opens: how long the player waits for the AI, which thinks behind the menu (`test_battle_menu_thinking.py`).
It then presses Fight at once and picks a move 0 to 120 frames after the move list shows. `--rom` times another build.
The same test file checks the move list that opens while the AI thinks: tiles, colors and sprites against the usual list for
every move, each button's outcome, the AI's choice, the memory preparing it touches, stack use, and that VBlank sends it in time.

The save regression now corrupts the primary checksum and verifies backup
recovery. The current batch does not test frostbite infliction odds or
immunities, weather duration across many turns, or the remaining Phase 2
backlog. All four hazard placement flags and switch-in effects are now covered:
Spikes damage, super-effective Stealth Rock damage, Toxic Spikes poisoning, and
Sticky Web's Speed drop. Route 1 traversal also verifies that the
no-wild-encounters flag suppresses battles even with the encounter rate forced.
The production encounter threshold is sampled 512 times at a 64/256 rate and
checked against a broad statistical interval. Grand Gauntlet source validation
checks the lobby entry, all 49 linked floor transitions with three trainers
each, and the floor-50 prize/exit path; this verifies map routing data, not a
full 150-trainer playthrough.
The Grand Gauntlet test runs entry, successful completion cleanup, and give-up
to verify EXP and Exp. Share locks, bag isolation and restoration, preserved
party on completion, and the documented Feebas penalty.
The Swift Swim case restores the same battle-menu state with and without rain
and checks that Omastar moves first only under rain, using equal-priority moves.
The Grounded ability case gives Jolteon a real Thunderbolt target and verifies
the defensive ability hook leaves its HP unchanged. A matching Mold Breaker
case uses Haxorus to bypass Grounded and damage Jolteon.
The trainer-scaling case reads Falkner's actual bracket data at party levels 5
and 11, checking the expected one-mon and three-mon teams.
The AI speed-down scoring case calls the real score layer against the seeded
battle state: it encourages a speed drop when the AI is slower and leaves the
score unchanged when the AI is already faster.
The trainer switch-request case confirms the AI stays at neutral Accuracy and
requests a switch once its Accuracy has fallen by two stages. With a second
living opponent-party member, the switch planner selects its valid party slot.
The data validation case looks up every valid species base-data ID and every
move-data index from 1 through `NUM_ATTACKS` and checks the returned entry identity.
Trainer AI has a KO-range check that chooses Tackle over Growl and another that
chooses Tackle over Swords Dance setup when the opponent can be finished. At
critical HP, its score for Recover is lower than its score for Tackle.

## Auto wild battles

`tests/emulator/test_auto_wild.py` (part of `make test-regression`) covers the
player-side AI prototype. With the Wild Encounters option on (`wOptions5` bit 7), a real Route 1 wild battle
must reach the FIGHT menu with the AI's stream running; the cursor must walk to
the strongest usable move (Hyper Beam against Growl and Tackle) through the real
move menu, and only that move's PP is spent. Battle text advances by itself after 20 frames; one test plays a Route 1 battle to the knockout with no presses, another checks a full turn. A real B press (held about 3
frames, when `GetJoypad` next samples it) must end the stream, clear
`wAutoWildActive` and leave the next menus alone. With the flag off the menus
must not be touched. Switching: with a Fire foe and a Growl-only lead, the AI opens the party menu itself and sends out a Water bench mon; it stays in when a move can knock the foe out; and after the lead faints (trapped, so no voluntary switch) it answers "Use next?" and picks the replacement. Another test runs three turns with no press. The option toggle is checked by calling `Options_WildEncounters` with Left, Right and no press; menu layout, forced switches
and the second-encounter re-arm are not covered.

The AI arms before the "Wild X appeared!" text (`AutoWild_BattleStart`, called from `BattleIntro`), so that text advances by itself. Any button press, even a one-frame tap, is caught through `hJoypadSum` (cleared at arming) at the next check and hands the battle to the player: tested for all eight buttons, in the menu stream and during battle text. Control also goes to the player for a shiny foe (the intro's shininess check) and when a full-moveset mon must forget a move (`LearnMove`); the level-up stats box advances by itself. The option is Manual / Auto / Run (`wAutoWildRun`, saved as the third byte of `sOptions5`): Run starts the battle menu cursor on RUN and presses A after 5 frames every turn until the battle ends. While the AI's stream plays, the 2D menu loop waits one frame per pass (`AutoWild_MenuFrame`), so stream durations are frames.

## Safari Zone

`tests/emulator/test_safari_zone_maps.py` checks the maps ported from sour (Route 14 and 15,
Cliff Edge Gate, Cliff Cave, the Safari Zone Gate, its Pokemon Center, the entrance, the four
areas and their rest houses): layouts fit their size and tileset and never use block `$00`
(`GetCoordTileCollision` reads it as no tile), warps sit on warp tiles and lead back, objects
and signs are on open ground, Route 14's trainers have their own IDs and flags, the Pokegear
and Pokedex Johto maps draw Route 14, Cliff Cave, Route 15 and the Safari Zone north of
Cianwood under their landmarks, and each map loads with its tileset and music. `test_safari_game.py` plays the Safari Game: the officer's
fee, 30 balls and 500 steps, the steps running out, the last ball ending the game right after
the battle (walking, fishing or Headbutt), leaving early or another way,
Quit from the start menu, the status box, wandering spawns from Area 1's lists (touching one
starts a Safari battle), Bait / Ball / Rock / Run in a
Safari battle (a caught mon keeps the Safari Ball and gives no Exp.; the time icon's sprites
leave with the menu; with a full party, a nicknamed catch's "sent to BOX" text is over its
frontpic, not the naming screen; Yes at the nickname prompt leaves the new Pokedex entry's
frontpic, without redrawing the enemy HUD, and the naming screen starts from a blank BG map,
so that frontpic cannot flash in its palettes), each area's name on its map sign, and Baoba's one Lucky Egg.
`test_safari_mons.py` checks `data/wild/safari_mons.asm` (each list's chances add up to 100,
which the build also asserts; Areas 1, 3 and 4 have surf and rod lists; each area fits the
Field Guide's 15 cells) and calls `ChooseWildSpawnMon_Safari`, `SafariSpawnGround`
and `Fish` in a game: land spawns come from the area's list for the time of day, water
spawns and each rod from their own lists at the lists' levels (the desert has none, and a rod keeps the fish
group's bite chance), and the Nomad Sigil stops spawns.
It also checks that the Field Guide lists and rates each area's Pokemon from those lists.
`test_wild_spawns.py` covers the Bug-Catching Contest's spawns (ContestMons, a contest battle,
the last Park Ball ending the contest).
`test_wild_spawns.py` also covers Repels: their level is the party's highest (a fainted one
counts, an Egg doesn't); a step or an idle tick takes away the non-shiny spawns lower than it
(again after a level up), a lower roll adds no spawn while higher ones still come in, and a
lower shiny one that stayed, Bold or not, starts no battle itself.
`test_no_step_encounters.py` checks that a step never rolls a random encounter (tall and long
grass, a cave floor, surfing: `CheckTileEvent` picks no wild Pokémon), that walking through
Route 1 grass starts no battle, and that the old routines are gone.
`test_no_sweet_scent.py` checks that Sweet Scent's field code and the Roselia Call are gone:
the PPS card lists 9 Calls, the item's slot is the `ITEM_82` placeholder (no effect), the
Route 6 gate's teacher gives no Call, and the old encounter code is gone. `test_weather_chain.py` checks the Marshland's constant rain and the Desert's day and
night weathers. Route 14 trainers' battles are not tested: like most JA route trainers they
have no party data yet.

## Cave spawn masks

`tests/emulator/test_cave_spawn_masks.py` (part of `make test`, about 40 seconds) covers
the reachable-tile masks that keep wandering wild Pokémon in caves and dungeons off the
rock the walls cut off. `data/maps/cave_spawn_masks.asm` is generated by
`tools/cave_spawn_masks.py`: rerun it after editing a cave or dungeon map's blocks, warps
or coord events (the test runs `--check`). The test also checks that the ROM's masks
match the tool's, that only caves with cut-off floor are listed, that
`CheckCaveSpawnMask` and `IsSpawnGround` read the bits in Mt. Mortar 1F and accept
everything in Union Cave 1F (unlisted), and that 40 spots `FindSpawnSpot` picks in
Mt. Mortar 1F are all reachable (without the mask, about 33 of 40 are not). The masks
treat objects (boulders, rocks) as passable and water as surfable, and don't see
`changeblock` layouts.

## OW Turbo A

`tests/emulator/test_ow_turbo_a.py` (part of `make test-regression`) covers the
OW Turbo A option (`wTextboxFrame` bit 7, `OW_TURBO_A_F`; off by default). With
it on and no button held, `CheckAPressOW` runs its A-press checks every 8
frames (`OWTurboA`), exactly as a real A press does. Holding B, Select or a
direction stops it, and it resumes once released. Facing Elm's Lab sign in New
Bark Town, turbo reads the sign without a press or a step; with the option off
it does not, and holding a direction walks the player away with no read. The
toggle is checked by calling `Options_OWTurboA`, which must leave the frame
bits alone, and `Options_Frame` must leave the turbo bit alone.
NPCs, trees, rocks, water, waterfalls, whirlpools and the follower are not
tested one by one: turbo enters the same chain as A (`CheckAPressOW.pressed`).
A script's `yesorno`/`nooryes` box is armed too (`ArmOWTurboAYesNo`): at the
Pokecenter 2F gender changer, turbo answers Yes (the cursor's default) after
8 idle frames and disarms when the box closes; with the option off the box
waits; any button but A hands the box back (it then waits for the player).
Non-script yes/no boxes (saving, the PC, tossing items) are never armed.
A script's text prompts (`PromptButton`, `JoyWaitAorB`) advance too
(`OWTurboA_TextFrame`): with no input, turbo talks to the gender changer, reads
its text, answers Yes and ends the script. A button other than A at a prompt
sets `wOWTurboAManual`, so the rest of that script's text and yes/no boxes wait
for the player; the overworld clears it. Called directly, the routine presses
every 8 idle frames and never with the option off, outside a script, in
battle, after a take-over, or while A is held.

## Turn-end held items

`tests/emulator/test_turn_end_items.py` (part of `make test-regression`) runs one real
Route 1 turn (lead uses Protect, foe Growls) per case. Mystery Berry refills the first
empty move by 5 (PP Up bits kept), in both the battle and party copies, and is consumed
on both; it is kept when no move is empty, refills the move a turn just emptied, and
works for a wild foe (`wWildMonPP` too). Flame Orb burns and Toxic Orb badly poisons the
holder after the turn, but not Fire / Poison / Steel types or a mon that already has a
status; the foe's Flame Orb works too. Weather shards set their weather on entry, fire at
turn end when given mid-battle, and are kept (timer untouched) when that weather is up.
Not covered: Sketch's +1, transformed holders, sent-out-this-turn deferral, Leftovers
beyond its own case in `test_battle.py`.

## Hit and critical-hit cues

`tests/emulator/test_hit_cues.py` (part of `make test-regression`) calls
`_BattleCommand_CheckHit`, `_BattleCommand_Critical` and
`BattleCommand_CriticalText` in a real Route 1 battle, with `ShowAbilityPopup`,
`ItemCueAnim` and `SwitchCoreItemCueAnim` stubbed in ROM to count
calls and `BattleRandom` fed through the link-battle queue. Each cue fires only
for the rolls its effect decided, found by rerunning `.FinalAccuracy` without it
(`wHitCueFlags`): Keen Eye's popup and Wide Lens's animation for rolls in
[without, with), BrightPowder's for misses in [with, without). A move Keen Eye
makes sure (90% at neutral stages) rolls for its popup; a sure hit with no cue
uses no roll. The move struct keeps one run's stat-modified accuracy. Scope
Lens's flag follows the same roll checked one stage lower (+1 vs base 1/24,
+3 vs +2), and `BattleCommand_CriticalText` plays its animation only with the
flag. `ItemCueAnim` plays the animation without `EmptyBattleTextbox`, so the
move's "used" text stays up; `ItemRecoveryAnim` still clears it. `AI_EnemyMoveAccuracy` shows nothing and leaves the flags clear. The
shipped Keen Eye list is empty, so the test patches the lead into it. Zoom
Lens (same code path as Wide Lens), Crit Guard blocking a lens crit, and the
on-screen animations are not tested.

## Ultimate

`tests/emulator/test_ultimate.py` (part of `make test-regression`) runs real Route 1
turns with a wild Mewtwo, or with the lead patched into a Mewtwo (its stats kept).
A wild Mewtwo shows its entry popup (`AnnounceNeutralizingGas.ultimate`) and
suppresses the player's ability (`wNeutralizingGas` = 1). The player's Growl, Thunder
Wave, Toxic, Seismic Toss and Roar fail on it at `UltimateMoveCheck.blocked` (no stat,
status or HP change, battle goes on); Tackle still hits; Knock Off leaves its item.
A player Mewtwo suppresses a wild Salamence's Intimidate (`wNeutralizingGas` = 2),
keeps its Attack stage through the foe's Growl and Haze, and takes no sandstorm damage
while the foe does. A wild foe with Growl and Tackle never uses Growl on it. Not
covered: damaging moves' side effects (status, flinch, stat drops, trapping), hazards
on entry, Perish Song, Destiny Bond, Explosion, Thief / Bug Bite, the popup count, two
Ultimate Pokémon, and the trainer AI's choices.

## Pokérus

`tests/emulator/test_pokerus.py` (part of `make test`) covers Pokérus, kept in
bits 7-5 of `MON_CAUGHTBALL`. It stubs `Random` with a queue of rolls, then calls
the routines directly: the daily countdown keeps the ball and the cured bit, the
nurse's check needs days left, a new infection is a roll of 0 (1/256) and skips
an immune mon, and spread (1/3) goes forward, passes infected mons, stops at a
cured one, goes backward from the last slot, and never starts in a party of one.
Through the real screens and scripts (about 30 seconds in all): the summary's pink
page shows the infected or cured icon (window buffer and window map), and the
caught ball's sprites don't change; mons deposited into box 1 keep their bits (valid
checksum), and the PC's info panel shows "Rs" or "." beside them; in Cherrygrove's
Pokecenter the nurse heals an infected party, sets `ENGINE_CAUGHT_POKERUS` and
queues Elm's call, which rings on the next step outside and clears itself, while
a clean or cured-only party gets no warning. `test_mods.py` checks that infected
and cured mons double EVs, with the Power Belt too. `test_link_trade.py` trades an
infected Mew and a cured Porygon by link: B's reloaded save keeps both states.

## Mods and the scrolling start menu

`tests/emulator/test_mods.py` (part of `make test-regression`) covers the Mods
entry and the start menu scrolling it needs. Mods is hidden until a mod is
owned (`wModsOwned`), then sits right above Exit. With every entry unlocked the
menu has 9 entries for 8 rows: the ▼/▲ arrows on the box border, scrolling down
to Exit, and wrapping both ways are checked, plus the bug contest's 7 rows. Through
the real menus, the Healer Charm is equipped into slot 1 and removed again, the
start menu reopens on Mods. All three slots open with no badges: the charm goes
into slot 3, then equipping it in slot 2 moves it out of slot 3. The mod list's
top bar shows a pip per slot, the equipped pip where a mod is in that slot.
Leaving the mods menu, the start menu fades back in with a solid cursor that
never blinks off (regression: it came back hollow, then went blank for a few
frames while the menu redrew).
With both mods owned, the list is Healer Charm then Shiny Charm, and the Shiny
Charm equips into slot 2 beside the Healer Charm. `HealerCharmStep` is probed directly: on every 64th step an equipped Healer
Charm heals 1/16 of max HP (at least 1), capped at max HP, skipping fainted
Pokémon and Eggs; unequipped or off-step it does nothing. One real overworld
step onto the 64th also heals the party. Reading the bedroom bookshelf at (5, 1)
from a new game gives nothing in either ROM (the debug ROM's mods moved to the
Debug menu's Unlock Flags > Mods; the debug case is skipped unless
`johtofrontier_debug.gbc` is built).
`AmbrosiaAfterBattle` (called from `ExitBattle`) is probed directly: with the
Ambrosia mod equipped on an outdoor map (route or town) it restores full HP and
clears status for the whole party, fainted Pokémon included; unequipped, indoors
or in a link battle it does nothing. A real Route 1 wild KO with it equipped
leaves the party at full HP. The Tohjo Falls spot's script gives the mod. The
old Ambrosia item is now the `ITEM_45` placeholder; Cherrygrove's Pokéfan gives
the mod to saves that picked up the item, which is not tested. The slot screen's and list's graphics
are only checked by tile IDs, not by screenshot.

## Debug menu

`tests/emulator/test_debug_menu.py` covers the debug ROM's start menu Debug
entry (`engine/menus/debug_menu.asm`; the debug tests skip unless
`johtofrontier_debug.gbc` is built). From a new game, Debug sits at the top of
the start menu, and the normal ROM has no Debug entry. B in the Debug menu reopens the
start menu with the cursor on Debug, and Debug opens again from there; Save or
Exit from that start menu closes it without rerunning the Debug menu
(regression: `hMenuReturn` still held the Debug pick's script). Debug Basics (the old debug radio's
kit) gives a full party (level 49 Magikarp, then Tyranitar, Gengar, Scizor,
Dragonite and Lapras with held items), each with its set moves and full PP, 10 of each TM, the Pokédex, every Pokégear card
and the Warp Menu, then reloads the map. Through the real menus, #mon & Item's
Give #mon
sets the species, level, held item and moves with left/right (SELECT held: by
10). The mon in the party has those, and each picked move has full PP. With no
moves picked it keeps its level-up moves, and B gives nothing. Give Item puts the
item in the Bag with the quantity picked, and the quantity wraps past 1 and 99
and clamps at 99 with SELECT held. Each Unlock Flags entry sets only its own
flags (#dex: `ENGINE_POKEDEX`; #Gear: the Pokégear with its Phone and Pager
cards; Map: the Map card; Radio: the Radio card; Mods: every mod; Warp Menu:
`ENGINE_START_MENU_WARP`), and each pick returns to Unlock Flags; B in either
submenu returns to the Debug menu. Unown Dex sets `ENGINE_UNOWN_DEX`, catches
every Unown form and marks Unown seen and caught. In View Animations' battle the
sweep shows "B: Cancel" on the textbox's bottom border. B stops it after the
current animation (it waits for B to be let go, as in the Move Dex), and the
turn then uses the move the player picked (regression: it used the sweep's last
move). A full party or Bag, TMs, and the editor's graphics are not tested
(screenshots were checked by eye).

## Placeholders past 255 (debug ROM)

`tests/emulator/test_16bit_placeholders.py` runs the debug ROM's moves 254-256
through the real game with no fake index hooks (`make test` builds the debug
ROM; the file skips if it is missing). Real moves fill those indexes now; while
there were fewer real moves, the debug ROM padded up to 256 with
`PLACEHOLDER_MOVE_<index>` (copies of Tackle), and does again if moves are
removed. Three
Mewtwos from `givepoke`, each taught one of them, use them in battle (from
`loadwildmon`, run from a script in ROM0's spare header). It also checks their
table entries, the Pokédex orders, the box, a save and reload, and the link
party payload. The release ROM must have no placeholders. `test_16bit_move_dex.py` scrolls the
Move Dex (a word list of every move index, `SCROLLINGMENU_ITEMS_MOVE_INDEX`) to
the last move, checks the cancel row and the wrap both ways and Left/Right paging;
`test_debug_menu.py` steps the Give #mon move rows (big-endian words) to the last move and back, and gives a
mon the last move with its PP. The Move Dex's scroll position never passes 255 in the debug ROM
(255 at most): the high byte stays 0 in tests, though the entry position does carry past 255. Not tested: the
Pokédex and PC screens drawn. A real two-game link and trade evolution: see Link trade below.

## Species past 255

There are 270 species, so indexes 254-270 (Darkrai to Mewtwo) are real species
with no fake index hooks. Tests take indexes from the constants (`harness.SPECIES`,
`NUM_POKEMON`), never as literals. A species field is written as a list of 16-bit
indexes (`[MEWTWO]`, `$ffff` the list end, `$fffe` EGG) and read back with
`read_species`; `read` gives a list instead of bytes once an index is past 255.
`mon_id` takes `$fe` and `$ff` as species 254 and 255; pass `exact=False` for the
reserved IDs. The species-wide table tests (base data, learnsets, evolutions,
TM/HM, cries, names, dex entries and orders, pics, palettes, icons, minis,
footprints) cover every index; the Unown checks (`IsUnown`, the box icons, the
Unown Dex) and breeding with Ditto run past 255, and the link trade sends a Mew
past 255. Mon icons span three banks
("Mon Icons 2" and "3" start at Feebas and Dhelmise). Not tested: an evolution or
egg whose species is past 255 (none of 254-270 evolve or hatch from another).

## Link trade (two linked games)

`tests/emulator/test_link_trade.py` (part of `make test`; debug ROM) runs a real Cable Club
trade between two games. `harness.link_games(drive_a, drive_b, rom=, carts=)` runs two `Game`s,
each in its own thread, joined by a `LinkCable`: PyBoy's `serial_shared_memory` hook (byte-wise,
`serial_interrupt_based`), where each side's transfer waits at a barrier for the other's, as if
one clocked the other. Linked games cannot take or load save states, so each side is prepared
unlinked (a new game, `givepoke`, a warp to the receptionist, a quick-save) and handed over as
cartridge RAM. Game A holds a Mew (taught move 256) and a Porygon holding an
Up-Grade; game B gives out 60 species and 60 move IDs first, so the ID tables differ. Through
the real receptionist (who saves), the Trade Center console and the trade menus, A trades Mew
for B's Mewtwo, then Porygon for B's Ditto, which evolves into Porygon2 on B's side. Each party
is checked by index (species, item, moves) after each trade and after reloading the save the
trade made. A failing side unplugs the cable, so the other cannot wait forever. The test takes
about three minutes. Not covered: link battles (Colosseum), mail, leaving the Trade Center,
and a trade with the release ROM.

## Facility regression

```sh
.venv/bin/python tools/test_tower_arrival.py johtofrontier.gbc
```

This standalone Battle Tower check saves one prepared room state, then restores
it for three seeded arrivals. It verifies distinct trainer selection, sprite
loading timing, and arrival animation timing; it passed three arrivals at 143
frames each on revision `e45eabdf2`.

## Battle Factory exchange

`tests/emulator/test_battle_factory_exchange.py` (part of `make test`, ~25 s) starts a
new Factory challenge from a queued map script and drives the exchange screen with the
real buttons. It checks both teams on one screen (whole names in the variable-width
font, compared byte for byte in VRAM bank 1 against a Python model of `PlaceNextVWFChar`,
also after a swap, a reorder and a summary; every species name fitting its 7-tile
column; the hint pages, with the START button in VRAM bank 1 shaped like the font's
`<se><le><ct>` and no bank-1 cell left under the other hints or "Finished?"; the
tags in one-color glyph tiles, "Out"/"New" in the text palette's blue and "In"/"Gave"
in its red, compared with the font's glyphs; the divider down the offers' cursor
column in VRAM bank 1, its cursor tile the font's `▶` one pixel right; the info box's type icons in VRAM bank 1,
one color each with BG palette 0's colors 1-2 set from `MoveTypeIconPals` and pushed to
the hardware, a blank second icon for one type, hooks on `FactoryMenu_ShowTypeIcons`
checking that tiles and colors change before the info row's scanlines or after them,
within three frames of a move; each held item's name drawn once per block (wFactoryBlocks
follows swaps and reorders) and compared with the model, every item name fitting 8
tiles, and nothing written when no item is held; the
offers' minis as BG tiles
in palettes 1-6, both frames loaded and alternating in the shown BG map and in
`wTilemap`, in step with your rentals' sprites on every drawn frame, also after a swap
and a summary: hooks on `FactoryMenu_AnimateOffers` check that each offer row is
written before its scanline), a swap reaching VRAM within three frames with its "New"/"Gave" tags
and swap count, the two-offer limit (a swap back still allowed), a species already on
the team refused, Select reordering with the marks, B's "Finished?" (No stays; Yes saves
both teams and the masks, which reopening restores), an offer's summary, new offers
clearing the masks, and masks from another layout lending no swaps. Set
`FACTORY_SHOTS=<folder>` to save screenshots. Not covered: Unown offers' minis, and the
Yes path through the real Battle Room script.

## 4 MB ROM

`tests/emulator/test_mbc30.py` (part of `make test`) checks both ROMs' headers, a far
call into bank $85, and the startup check (`CheckMBC30`). It breaks the ROM the way an
emulator without an MBC30 does (bank numbers cut to 7 bits, and a plain 2 MB MBC3) and
checks that A turns the message's two pages, the title is never reached and the save is
untouched. It only runs in PyBoy: try the ROM by hand in other emulators.

## Custom team book

`tests/emulator/test_custom_teams.py` (part of `make test-regression`) drives
Dueling Book in `BattlePlazaRaJaHouse` through the real menus. It checks:
registering stores species, item, moves and DVs per Pokémon (Eggs skipped);
teams survive party changes and a cartridge export/reload; all 90 slots stay
separate, clear of the rest of the save and of new Hall of Fame entries; the list
scrolls to slots 9, 10, 22 and 90 with the right number and name, loops at both ends,
and jumps 5 teams with Left and Right, stopping at teams 1 and 90; a 32 KB save padded
with $ff gets an empty book; level-50 opponents with level-derived EVs; empty/corrupt slots refuse
to battle; a lost battle causes no whiteout and restores party items,
happiness and HP; a won battle gives no EXP, money or Tower progress; the
opponent's held item returns for the next fight.
On a loss, the foe's party balls (healthy, statused, fainted, empty) show over its HUD
at once, the trainer slides in 90 frames later and the balls stay through its text; the
active foe's HP counts before it reaches its party slot, a tie shows every ball fainted,
and a wild loss shows none. The link, can-lose and loss-text paths are not tested.

`tests/emulator/test_evo_spotlight.py` (part of `make test-regression`, about 25
seconds) covers Polished Crystal's evolution spotlight. A Rare Candy evolves a
Cyndaquil. The scene draws rows 0-11 black ("■"), with the cone's 12 tiles from
`$62` around the mon's 7x7 box at (7, 2). The attribute map puts palette 1 (the
spotlight palette) on those rows, X-flips the cone's right side, and gives the box
palette 0. The light balls load the new bubble tiles. After the evolution, the
screen is blank, with `PAL_BG_TEXT` attributes. Egg hatching uses the same
layout (`CGB_EVOLUTION` with c = 2) but keeps Crystal's plain screen. A Day-Care
egg that hatches after one step leaves rows 0-11 blank in palette 0, with the egg
at (7, 4) and the hatchling at (6, 3). `EVO_SHOTS=<folder>` saves screenshots.
Not tested: cancelling with B, and a statused (no cry) evolution.

`tests/emulator/test_silver_cave_maps.py` (about 25 seconds) covers Silver Cave's
floors and the Lower and Upper Mountainside maps. From the map sources: each layout
fits its map size and tileset, cave and dark cave keep one shared metatile list,
every warp sits on a warp tile and leads to a warp that leads back, no object is
in a wall, the hidden items kept their spots, and the mountainsides have no
objects but do have grass encounter tables. In the emulator, every floor and Lower Mountainside load without the
snow palette or forced snow, and Upper Mountainside always loads its tileset,
snow and snow palette. `SILVER_CAVE_SHOTS=<folder>` saves a screenshot of each
map. Not tested: walking each warp, Room 1's darkness with Flash, and the
mountainsides' tile animation.

`tests/emulator/test_field_guide.py` (~30 s) covers the Field Guide key item
(`engine/pokedex/field_guide.asm`). Its lists match the wild tables read from
the ROM for every map with grass, water, Headbutt or Rock Smash Pokémon (no
swarms, at most 15 species per method). A map without water blocks lists no
surfing or fishing species, and an indoor map lists nothing. Every listed
species' chances match the tables in the morning, at night and in the evening:
on land by time of day, with the evening 60% day and 40% night as
GetTimeOfDayNotEve; on each rod given a bite, with TimeFishGroups' day or night
species; when surfing and in the Headbutt and Rock Smash sets. The times it is
met match too. Elm hands it over with the Pokédex in normal play (the opening
fixture). Opened with Select in New Bark, it starts on the first method with
species, with the cursor's cell highlighted, the grid's VBlank hook and LCD
interrupt set, and the BG map matching wTilemap and wAttrmap after every push.
Right moves the cursor and Select goes to the next method; Left on the first
species goes back. Opening takes under 4 frames, a cursor move under 2 and a
tab change under 3.5 (the Field Guide this was ported from took about 27, 1.2
and 13). Seen and caught species have their own colours, an unseen one a gray
silhouette, and the top row's palettes are whole OBJ palettes with black
outlines from the first frame. This is a regression test: a silhouette kept the
outline colour the map left in OBJ palette 5 until a tab change. The info box
is drawn in the VWF font into its own VRAM bank 1 tiles: on the fishing tab,
for a caught, a seen and an unseen ("?????") species, those tiles match a
Python render of the font read from the ROM. That render shows the name, the
tab's caught/total at the right, "Old 85% Good 35% Super --" and the times.
Its GDMA starts only on lines where it delays neither the grid's palettes nor
VBlank. A plays the cry of a seen species only. LCDDexGrid sets its ten
palettes in the right rows and
then idles for both the Field Guide's grid and the grid Pokédex's. With no
species anywhere it shows "No wild #mon live here.", an empty info box, and
ignores Select and the D-pad. B closes it from the map or from the Pack, back
to 8x8 sprites and the default LCD interrupt. Not tested: the Pack's icon art,
and the handover with minimal dialogue.

`tests/emulator/test_move_dex.py` (part of `make test-regression`) opens the
Move Dex from the Pokédex option screen and previews a move. The old Move Dex
item's slot (`\`) is now the Field Guide. Without input, both
sides play (both phases for Fly). B mid-animation stops the preview, skips the
remaining phases and side, clears LCD effects and scroll, and returns to the
list; a held B does not also close the list. The hidden BG map columns
(20-31) and rows (18-31) that shakes scroll into view are blank tiles in the
background's black palette, not white.

`tests/emulator/test_dex_options.py` (part of `make test-regression`) opens the
Pokédex option screen with Select, with and without Unown Mode. The modes are
one blank row apart and Move Dex is last. Choosing Move Dex opens the move list
(hSCX 0); closing it, after a preview too, redraws the option screen with the
cursor still on Move Dex, and the Pokédex main screen still works afterwards.
Rendered frames are checked: opening fades to white with no black flash, and
closing shows only plain white or black frames before the finished option
screen (no Move Dex palettes on its borders). The Move Dex starts with both BG
maps blank (the previews' shakes and window showed Pokédex tiles) and `hWX` 7.
The contact icon on a move details page has its own palette with the physical
colours, for Drain Kiss (special) as for Drain Punch. The party Moves screen
gets the same palette (4) but is not tested; battle, the TM pocket and the
Battle Plaza menus still draw it in the move icons' colours.

The harness in `tests/emulator/harness.py` provides `press`, `tick`, `until`,
`read`, `write`, `symbol`, `hook`, `save_state`, `load_state`, and `screenshot`.
Use `Game()` as a context manager. `read` and `write` use the symbol's bank;
plain 16-bit addresses are ambiguous for switchable ROM and WRAM. For example:

```python
from harness import Game

with Game() as game:
    game.hook("_TitleScreen")
    game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
    print(game.read("wMapGroup", 2))
```

Every instance loads the ROM from memory and runs without a display or
throttling. No `.sav` or `.rtc` beside the ROM is read or written. Save states
are byte strings in memory; `export_cartridge()` returns disposable RAM and
RTC images for a `Game(ram=..., rtc=...)` reload. For optional screenshots, call
`game.screenshot("/tmp/johto-screen.png")`; Pillow is included in the pinned
requirements. `until` raises with map, coordinates and hook hits on timeout.
Hooks apply to executable routines; do not place one on data. The initial
compatibility probe is required before the gameplay tests because unsupported
mapper, ROM size, or hook behavior invalidates their results.

## Reliability audit

Earlier Choice Scarf and Master Ball bug reports were test errors and are
withdrawn. Scarf's adjusted Speed had been overwritten after initialization;
ball quantity had been observed before the capture routine reached TossItem.
Abomasnow's commented Snow Warning entry is intentional and is not a bug.

State restore now clears Python hook observations. Named hook registration is
idempotent, encounter/switch helpers clear their own prior observations, and
repeated battle setup replaces its StartBattle callback. Snapshots are made
from the current ROM in each run; no persisted emulator states are used.
Banked reads/writes and state restoration are exercised by the harness test.
WRAM bank register zero aliases bank one on CGB; it is not a separate bank for
wMapMusic, which resides in fixed WRAM. Music probes now use bank one normally.

Grounded now waits for a completed turn and verifies PP was spent, rather than
checking unchanged HP at the ability routine's entry. Full-party capture has
six complete party structs and waits for battle exit before checking storage.
The AI switch planner has a complete living opponent party instead of copying
uninitialized wild-battle opponent-party RAM. Tests that control turn order
write active battle Speed, not the cached unmodified wPlayerSpeed/wEnemySpeed.
The encounter-rate probe initializes terrain, time, movement and held items.
EXP Share uses the option's canonical bit; its test claims only the measured
relative gain, not an exact half multiplier under all EXP settings.

The Gauntlet integration test schedules the existing accepted-team script,
loads floor 1 normally, warps to the actual floor-50 map, executes its crystal
script, and waits for PlayerEvents in the returned lobby. It retains the real
CPU, stack, interrupts, callbacks and script dispatcher. Starting from Normal
EXP/Share off, both completion and give-up restore both settings. Initialization,
map and timing failures are not masked. This is a
reproduction of the exit script path; team selection and the 150 battles are
skipped, so it is not a complete Gauntlet playthrough. Gameplay code is unchanged.

Coverage limits: call_rom_routine deliberately replaces the CPU stack, PC,
ROM bank and interrupt state, and is used only for isolated routine probes.
It does not establish that ordinary gameplay calls that routine correctly;
reload a gameplay snapshot before resuming play. AI scoring tests that set
trainer mode in a wild encounter are synthetic score-layer checks, not complete
trainer battles. Encounter sampling tests the threshold routine with interrupts
disabled, not independent real walking encounters. Species substitutions reuse
fixture stats unless a test explicitly controls them; they test ability/type
behavior, not species stat generation. The Gauntlet chain check validates source
text, not script execution or battle progression. Green results do not establish
comprehensive coverage, full weather expiry, infliction probabilities, complete
facility runs, or overall AI strength.

## Phase 3 performance benchmarks

Run under WSL using the same environment as the emulator tests:

```sh
PIP_NO_INDEX=1 make benchmark
PIP_NO_INDEX=1 make benchmark BENCHMARK_ARGS="--repeats 5 --output /tmp/johto-benchmark.json --compare benchmarks/baseline.json"
```

The target checks the ROM dependencies and compatibility probe first. The
benchmark regenerates town and real Battle Tower battle fixtures from the
current ROM once per process, then restores them before each repetition.
It uses disposable cartridge RAM, the existing opening and warp helpers,
level group 1, Protect on the lead, fixture Speed 1000, and the recorded
23/83 battle RNG seed. The RTC is locked before boot with PyBoy's rtc_lock_experimental(True);
host elapsed time cannot advance game time between restores. Raw snapshot
hashes still contain serialized host RTC timestamps and need not match between
processes. It preserves normal battle calls and interrupts.
No CPU/stack injection is used. Setup and state restoration are untimed.

| Scenario | Emulated boundary | Initial baseline frames (all five repetitions) |
|---|---|---|
| Overworld step startup | Right input to first coordinate change | 27 |
| Battle turn startup | Next BattleTurn.loop entry to BattleMenu entry | 8 |
| Trainer AI decision | AIChooseMove entry to its actual return | 8 |
| Protect execution | DoPlayerTurn entry to its actual return | 199 |

Battle startup is measured on the next turn after Protect, excluding menu input.
The AI sample is also the next turn's decision, against a fully initialized
Tower trainer. Protect includes text/animation waits. Replay presses A for two
frames every 24 frames after the initial two menu presses; overworld movement
uses held Right and single-frame polling. Coordinates change before the step
animation finishes, so the movement result is startup latency, not walk speed.

Hook timestamps use PyBoy's public frame_count, validated with three ticks
advancing three frames. CALL return addresses come from the live stack;
return hooks require the expected stack depth. Missing boundaries, mismatched
repetitions, or incompatible comparison scenarios fail the command. There are
no performance pass/fail thresholds. Frame timestamps are quantized: short
routines may measure zero, and these are not CPU-cycle measurements. No
validated public cycle counter is used. Host seconds time the entire replay
driver (including input and lead-in), not the isolated hooked routine; host
load and Python/hook overhead affect them.

Tracked baseline/verification JSON files record raw repetitions, host times,
fixture and ROM/symbol hashes, source checkout commit, PyBoy/Python/host versions,
seed, scenario and boundaries. The rom_commit field identifies the source
checkout used with the dependency-checked ROM; hashes identify the actual binary.
Comparison output shows median frame deltas; use the same emulator/scenario.
ROM hashes may differ intentionally when comparing game revisions. These four
scenarios are representative baselines, not a claim about all moves or AI teams.

`--rom PATH` runs another build, such as an older checkout's ROM, without rebuilding
this one. The harness loads the ROM and the `.sym` file beside it, so symbol lookups
follow that build; the command fails if the `.sym` is missing. Call the tool directly,
since `make benchmark` would first rebuild the repository ROM:

```sh
.venv/bin/python tools/benchmark.py --rom /tmp/jabase/johtofrontier.gbc --compare benchmarks/baseline.json
```

The report records the ROM's path and hashes. `rom_commit` is still this checkout's
HEAD, so it names the ROM only for the default build. `tools/benchmark_pc.py` takes
the same option, but its `fill_pc` writes this checkout's box layout: an older ROM
with another layout fails the lap's icon check.

## Bill's PC box-switch benchmark

```sh
PIP_NO_INDEX=1 make benchmark-pc
PIP_NO_INDEX=1 make benchmark-pc BENCHMARK_ARGS="--repeats 5 --output benchmarks/pc_box_switch.json"
```

`tests/emulator/test_pc_box_switch.py` (regression) and `tools/benchmark_pc.py`
share `tests/emulator/pc_setup.py`. `fill_pc` writes 500 mons (25 boxes x 20, across the 3 PokeDB banks) straight into
SRAM: species, AltSpecies (icon), DVs, the box entry/bank tables and the WRAM
used-entry flags. Checksums are not written, so these mons are valid for the box
screen and icons only (Stats would show a Bad Egg). Bill's PC is opened through
the real `Script_LoadPocketPC_Register` script and its first menu entry.

The test does a full 25-box lap (plus a Left wrap) with every box empty and with
every box full, checking `wCurBox` and that the icon list has 0 or 20 mons each
time. `test_box_icons_reach_vram` compares each slot's icon tiles (VRAM bank 1,
from tile $98) with the mini in ROM, an Unown's by its form, and checks that a box
with empty slots blanks them after a full box. The benchmark times one Right press on the box name, from
`ManageBoxes.pressed_right` to the next `ManageBoxes.loop` entry, for each of the
25 switches. Frame-quantized, no thresholds. `PCIconLoop` reads every slot
first, then copies the icons, and the blank tiles use GDMA, so an empty box takes
3 frames. The full per-switch spread (11-23 frames) depends on ID allocation,
garbage collection and frame phase. Baseline: `benchmarks/pc_box_switch.json`
(empty median 3 frames, lap 48; full median 17.5 frames, lap 265). Before the
two-pass loop (2026-12-22) the laps took 337 and 391 frames; the identity build
took 327 for full boxes.

## Tileset graphics load benchmark

```sh
PIP_NO_INDEX=1 make benchmark-tileset
PIP_NO_INDEX=1 make benchmark-tileset BENCHMARK_ARGS="--repeats 3 --output benchmarks/tileset_load.json --compare benchmarks/tileset_load_lz.json"
```

Tileset graphics are stored uncompressed in banks $80-$84 (`tileset_gfx` in
`gfx/tilesets.asm`) and `LoadTilesetGFX` copies them by GDMA, only up to the last
tile each VRAM bank's metatiles use. `tests/emulator/tileset_lab.py` boots to the
player's room, then for each tileset runs `LoadMapTileset` and `LoadTilesetGFX`
with interrupts and the LCD off, after filling VRAM with a pattern.
`tests/emulator/test_tileset_gfx.py` (in `make test`) checks that every tile any
metatile uses reaches VRAM bank 0 or 1, New Bark's roof over tiles $0a-$12 in the
four roof tilesets, and that every load takes under a quarter of a frame.
`tools/benchmark_tileset.py` (`--rom`, `--compare`) prints each load in frames:
CPU cycles, plus GDMA's hardware time (32 T-cycles a 16-byte block), which PyBoy
does not emulate. Deterministic, no thresholds. Baseline: `benchmarks/tileset_load.json`
(median 0.072 frames, worst 0.153, Johto Modern); `benchmarks/tileset_load_lz.json`
is the LZ-compressed build before (median 2.919, worst 3.814, Ruins of Alph).

## Overworld step benchmark

```sh
PIP_NO_INDEX=1 make benchmark-step
PIP_NO_INDEX=1 make benchmark-step BENCHMARK_ARGS="--repeats 3 --output benchmarks/step.json --compare benchmarks/step_full_redraw.json"
```

A step streams only the screen edge it brings in (`StreamOverworldEdge`,
`engine/overworld/stream_map_part.asm`) into the VBlank upload buffers; wTilemap and
wAttrmap are not kept up to date while walking, and full-screen users rebuild them
(`LoadOverworldTilemap`); tests that snapshot them as the overworld screen call
`game.sync_overworld_tilemap()` first. `tests/emulator/test_map_streaming.py` (in `make test`)
checks that after every step the visible VRAM BG map (tiles and attributes) matches
a full `_LoadOverworldTilemap` redraw: all four directions on both metatile halves,
across New Bark Town's connection to Route 1, and after the Start menu.
`tools/benchmark_step.py` (`--rom`, `--compare`) walks a fixed New Bark Town route and
prints the CPU cycles of each `UpdateOverworldMap` call per direction (median and
minimum; a VBlank inside a call counts with it). Deterministic, no thresholds.
Baseline: `benchmarks/step.json` (median 8,476-10,256 cycles, 0.060-0.073 frames);
`benchmarks/step_full_redraw.json` is the full 20x18 redraw before
(30,380-31,356 cycles, 0.216-0.223 frames).

## LZ decompression

`.lz` files are built by `tools/lzpcompress` (Polished Crystal's LZP: 9-bit long
lengths and the `$fc`-`$fe` nibble-packed specials), decoded by `home/decompress.asm`.
`tests/emulator/test_lz_decompress.py` (in `make test`, ~10 s) runs the game's
`Decompress` on every INCBIN'd `.lz` whose label names one symbol (about 1,700) and
compares the output with the source file, plus `hl`/`de` on return; it also walks the
ROM's streams to check that all seven commands, long lengths and the three specials
are used. Against the old LZ3 format and decoder, the assets are 27,216 bytes smaller
and decode in 65.8 cycles a byte instead of 89.2 (worst: the Latios/Latias
front pics, 2.49 frames, was 3.31).

## Home routines and the crash screen

`tests/emulator/test_home_copy.py` (part of `make test`) calls the home copy routines
directly: `CopyBytes` (4 bytes a pass) for every length mod 4 and around 256 (bytes,
guard bytes, bc = 0, z, a = last byte, hl/de after), `ByteFill`, `AddNTimes`, the rst
vectors (Bankswitch, the farcall, AddNTimes, CopyBytes, ByteFill, PlaceString at $08-$30,
each a `jp` to its body), the routines in their spare bytes (`SwitchToMapScriptsBank` and
`FarCopyWRAM` falling through into Bankswitch and CopyBytes, `_de_`, `SwapHLDE`), `JumpTable`, the far helpers (`GetFarByte`, `GetFarWord`,
`FarCopyBytes`, `FarCopyBytesDouble`, `Call_a_de`, `GetFarWRAMByte`, `FarCopyWRAM`, and
the caller's ROM and WRAM banks after them) and `Decompress`: from normal VBlank it runs
in VBlank 2 (sound only, plus `rSCY` from `hSCY`) and goes back to 0; other modes and an
active VBlank hook keep theirs.

`tests/emulator/test_common_text.py` (part of `make test`, no emulator) checks the common
text in `data/text/common_*.asm`: each text is its own ROMX section (any bank), ends in
`done`, `prompt` or `text_end` (none runs on into the next), and is only reached through
far references (`text_far`, `farwritetext` and the like).

`tests/emulator/test_text_farend.py` (part of `make test`) covers `text_farend` (`text_far`
with bit 15 of the address set, in place of `text_far` + `text_end`): text after it does not
print, the text engine ends at `TextCommand_FAR.end`, `FarCopyRadioText` reads both forms,
and no `text_far` + `text_end` pair is left in the source.

`tests/emulator/test_home_bank_wrappers.py` (part of `make test`) covers the home wrappers
that run code in another bank. `AnonBankPush` (`anonbankpush`) runs a stub from WRAM: a,
flags and hl reach the code in the named bank, and its `ret` brings back the stub's af and
hl and the caller's bank. `Sine`, `PrintNum` and `LoadOverworldTilemap` give the same
results as their banked routines. `GetBaseData`, `GetPokemonName`, `GetMapSceneID`,
`GetAnyMapField` and `LoadCry` keep their registers and restore the caller's bank, as do
`PlayMusic`, `PlayCry`, `PlaySFX` and `InitSound` (which also set the song, cry and sound
effect). Not covered directly: `PlayMusic2` (it waits a frame, which `game.call` cannot run).

`tests/emulator/test_crash.py` (part of `make test`) sends a running game to $0000, to
$0038, into an $ff byte, and gives VBlank's stack check a stack below or above its page:
each stops on the crash screen (sound off, LCD on, "Error: N" and the error's name) and
stays there. A real overflow crashes before the check (VBlank's own returns go bad), still
on the screen. It also keeps the SRAM access count in step (each `OpenSRAM`, and after`nEmptyAllSRAMBanks`) and stops on SRAM whose count is off (`ERR_SRAM_MISMATCH`). Not covered:
the screen's colours (checked by eye).

# 16-bit Pokémon and move indexes: upgrade plan

Goal: raise JA's species and move cap from 8-bit (currently 252 mons, 254 moves,
both full) to 16-bit, with every existing system (abilities, items, AI, battle
engine, breeding, newbox, Pokédex, link, saves) adapted and passing tests.
No new mons or moves are added here; that is a later, separate project.

Reference implementation: CrystalShireEngine in `../aaron` (pokecrystal16
design). Port its mechanism only, not its content or battle engine.

## Design (from pokecrystal16)

- Real identity is a 16-bit **index** (`dw`). Runtime code keeps an 8-bit **ID**.
- WRAM conversion tables map index to ID on demand, with LRU reuse and locking
  (`wPokemonIndexTable`, move table). Party/battle structs keep 8-bit IDs.
- Anything persistent or static stores the index: ROM data tables, save data,
  boxes, Day-Care, Hall of Fame, link payloads.
- Code that tests for a specific mon or move compares indexes, not IDs:
  `cp THUNDERBOLT` becomes a lookup (or a precomputed ID locked for the battle).

Source files to port from `../aaron`:

- `home/16bit.asm`, `home/pokemon.asm` (conversion routines)
- `macros/wram_16bit.asm` (`wram_conversion_table`)
- `constants/16_bit_locking_constants.asm`, `constants/16_bit_translation_constants.asm`
- Table definitions in `ram/wram.asm`
- Commit `d41a39d05` and history of these files, for the generic home-call macros

## Rules for every phase

- Each phase ends with a build that works, `make test` and `make test-regression` passing,
  and one or more small commits. You can stop at any phase boundary.
- Saves need not stay compatible. Bump the save version and accept old saves breaking.
- No behaviour change except the raised cap. Diff-check ROM output where possible.
- Use scripts for mechanical edits. Review by hand: engine compares, storage, AI.
- Model use: Sonnet for scripted/data batches, Opus for phases 1, 4, 5, 6.

## Phase 0: Audit (no code)

1. Generate a full list of hardcoded ID sites:
   - `cp <SPECIES|MOVE>`: 270 sites in `engine/`, `home/`. Biggest files: `ai/layers/ai_smart.asm` (29),
     `effect_commands.asm` (28), `item_effects.asm` (21), `battle/core.asm` (16), `breeding.asm` (13).
   - `ld`/`db` with IDs: 373 sites in engine/home, 1415 in `data/`.
   - Indirect uses: tables indexed by `species - 1` or `move - 1`, `NUM_POKEMON`/`NUM_ATTACKS`
     bounds, `$ff`/`EGG` sentinels, bit arrays sized by species (Pokédex, TM/HM, tutor flags).
2. Classify each site: data table, ID compare, ID bound/sentinel, storage, struct offset.
3. Check WRAM and ROM free space (`.map`). Conversion tables need WRAM in a bank you can reach;
   home-bank routines need ROM0 space.
4. Record the list in `docs/16bit_sites.md`, so later sessions skip re-searching.

Gate: site list complete; space budget confirmed or a plan to free space.

### Phase 0 findings (2026-12-20)

Site list: `docs/16bit_sites.md`, made by `tools/16bit_audit.py` (`--check` for Phase 6).
5351 lines name a species or move: engine 690 (621 8-bit, 66 files), home 1, constants 80
(`add_tm`/`add_mt`), data 4331 (336 files), maps 249 (41 files). 145 indirect uses of
`NUM_POKEMON`, `NUM_ATTACKS`, `EGG`, `NUM_BATTLE_ANIMS`.

Biggest code files: `used_move_text.asm` (256, a move table), `follower.asm` (51),
`effect_commands.asm` (40), `boosting_abilities.asm` (33), `ai_smart.asm` (31),
`effect_commands_far.asm` (30), `overworld.asm` (25), `entry_abilities.asm` (22), `item_effects.asm` (20).

Space, from the map (built 2026-12-20) against what CSE uses:

| Region | JA free | CSE needs | Status |
|---|---|---|---|
| ROM0 | 306 | about 100-200 (home routines) | Fits, tight |
| ROMX | 498 KB | about 3 KB ("16-bit ID stuff") | Fits |
| WRAM0 | 0 | 32 ("16-bit WRAM home data") | **Blocker** |
| WRAMX | 29 (7 banks) | $100 per table, $100-aligned: $200 minimum, $300 at CSE sizes | **Blocker** |
| SRAM | 179 (4 banks, the 32 KB MBC3 maximum) | $200 per saved table, $400 for two | **Blocker** |

Space options:

- WRAMX: shrink the window stack (`wWindowStack`, bank 7, $1000) by $200-$300 after measuring
  its maximum depth with an emulator test. Bank 3 (Battle Tower, Factory, custom teams) and bank 6
  (scratch union) are in use and cannot hold persistent tables. Keep the move table at about
  100 entries so it fits $100, like CSE's mon table.
- WRAM0: free 32 bytes, or keep the table state in WRAMX beside the tables (costs a bank switch per lookup).
- SRAM: do not save the conversion tables. Store indexes in the save data instead: CSE splits
  `savemon_struct` into low bytes plus packed high bits. JA's `savemon_struct` has
  `AltSpecies` (redundant except for eggs) and spare bits to hold them. Saved party
  data uses the same packing.

Other findings:

- Battle animation IDs continue the move ID space (`const_next $ff`, `ANIM_*` after the moves).
  With 16-bit moves they must move to their own range (Phase 2 and Phase 4).
- `wMonPalOverrideSlots:: ds NUM_POKEMON + 1` grows with the species count. Replace it with a
  sparse lookup or size it to the ID table.
- Pokédex seen/caught flags, TM/HM/tutor bit arrays and dex-order tables scale with `NUM_POKEMON`.
  Each new species costs SRAM in the Pokédex flags (2 bits per species).

## Phase 1: Core mechanism (Opus)

1. Add the constants, macros, WRAM tables and home routines from CSE.
2. Initialise and clear the tables on new game, continue, and battle start/end.
3. Convert the species/move constants to index values (keep names). Define `NUM_POKEMON`,
   `NUM_ATTACKS` as index counts; separate `MON_TABLE_ENTRIES`/`MOVE_TABLE_ENTRIES` for ID slots.
4. Nothing calls the new routines yet, except a self-test.

Gate: builds; existing tests pass; new emulator test round-trips index↔ID for mons and moves,
including LRU eviction and locking.

### Phase 1 implementation (2026-12-21)

- **Identity mode** (`ID16_IDENTITY` in `constants/16_bit_translation_constants.asm`): the home
  routines return ID = low byte of index, so unconverted `cp SPECIES` code keeps working while
  phases 2-6 convert call sites to the routines. Phase 7 clears the flag to switch on the real tables.
  The real table code is always assembled; `test_16bit_tables.py` calls it directly.
- Constants (`NUM_POKEMON`, species/move IDs) are unchanged in Phase 1. EGG stays $fe, the first
  reserved species ID (asserted).
- Layout: `layout.link` puts `"16-bit WRAM tables"` at the start of WRAMX bank 7: mon table $d000,
  move table $d100 (102 entries, so it fits $100), and `wConversionTableBitmap` ($10) at $d200.
  The window stack shrank by $210 to $d210-$dfff. The harness fails any test whose menus push below it.
- The bitmap setter switches to the bitmap's WRAM bank, because WRAM0 is full.
- CSE's move garbage collection never cleared the bitmap. JA's does.
- Home routines: `GetPokemonIndexFromID`, `GetPokemonIDFromIndex`, `GetMoveIndexFromID`,
  `GetMoveIDFromIndex`. The ROMX code is in `engine/16/`. The `LockPokemonID` and
  `GetLockedPokemonID` home stubs were removed when identity mode went off (no callers, and ROM0
  had overflowed by 12 bytes): call `_LockPokemonID` with `newfarcall`. Move locks and items are
  not ported.
- Garbage collection marks CSE's vanilla RAM roots plus every JA field found to hold a species or
  move ID (battle, AI simulation, follower, palette overrides, factory/custom teams, link buffers,
  Bill's PC, evolution, pic animation, dex grid): see `engine/16/table_functions.asm`.
- **Roots rule (2026-12-22).** Any RAM that holds a species or move ID across an allocation must be
  a root in `engine/16/table_functions.asm`, or hold a 16-bit index instead.
  `tests/emulator/test_16bit_gc_roots.py` enforces it. It lists the build's RAM labels whose names
  say they hold a species or move (struct fields included; "Index" and "Name" fields left out, and
  SRAM, whose saved fields hold indexes). Then it reads the scanned bytes from the collection's
  source. Every label must be scanned, or be in its `ALLOWED` table with the reason it needs no
  scan. The first run found these unscanned, now roots: the traded mons (`wPlayerTrademonSpecies`,
  `wOTTrademonSpecies`, `wLinkTradeSendmonSpecies`, `wLinkTradeGetmonSpecies`), a field move's mon
  (`wOverworldMoveSpecies`, which can hold a Pidgeot ID made for Fly), the Odd Egg's moves
  (converted one by one), and the TM pocket's cached move (`wTMHMDisplayedMove`, compared with
  the hovered move). It also found the Battle Tower and Factory records. A trainer's six records
  in `wBT_OTTrainer` (bank 3), and the scratch record `wBT_OTTempMon1` each one is built in, held
  their IDs alone while the later records were picked and expanded, and while the Factory loaded
  the player's rentals: a collection then could free and reuse them. They are scanned while
  `BT_RECORDS_F` (`wStateFlags`) is set: from `LoadOpponentTrainerAndPokemon` (or the Dueling
  Book's `CustomTeams_LoadOpponent`) until `RunBattleTowerTrainer` (or `CustomTeamBattle`) has
  read the battle's party, and around the Factory's offer and random-team expansions.
- **ID table room (2026-12-22).** `tests/emulator/test_16bit_id_room.py` opens Bill's PC on a full
  box (with the party and box icon lists), with a full party of distinct species and moves, a
  6-mon trainer party, the follower, the dex grid's cursor mon and pic animation, the Day-Care
  pair and egg, the roamers, and stale box-view, wild, contest and TM fields. Box view and battle
  never happen at once, so this is more than play can hold. It allocates 400 fresh species and
  400 fresh moves, about four collections a table, and checks that every held ID keeps its index.
  After one more collection: species, 43 held and 54 live of 100 entries (headroom 46); moves, 77
  held and 93 live of 102 (headroom 9). The live counts add the recent-allocation lists (8 and
  16 IDs), which collection always keeps. No size was raised: WRAM bank 7 is full (each table
  fills its 256-byte page, and the stack takes the rest). A full table cannot recover:
  allocation collects again and again, and the game hangs. The 30 species and 18 move lock slots
  are unused; they could become 15 and 9 more entries at no cost if move room runs short. During
  a Battle Tower trainer's generation the six records add up to 24 more moves.

## Phase 2: Static data to `dw` (Sonnet, scripted)

Convert with one script per table type, then review diffs:

- Base stats lookup, names, Pokédex entries/order, pics/palettes/icons/footprints, cries.
- Learnsets, evolutions (target species), egg moves, TM/HM/tutor tables, move data/names/descriptions.
- Trainer parties, wild encounter tables, fishing/headbutt/swarm tables, event `givepoke`/`loadwildmon`,
  scripted battles, gift/trade mons, Unown/form tables.
- Script commands that take a species or move argument (macros become `dw`).

Each table's reader switches from `id - 1` indexing to index lookup.

Gate: builds; ROM still plays identically (smoke + regression); spot-check a dump of every table
against the old ROM.

### Phase 2 progress

Home helpers (`home/16bit.asm`) for readers: `GetSpeciesIDFromHL`, `GetFarSpeciesID` (read a 16-bit
species index and return its ID), `IsSpeciesAtHL`, `FarIsCurSpeciesAtHL`, `IsSpeciesInList` (compare as indexes, so a
search allocates no IDs). Searches compare indexes. Only code that uses the species converts to an ID.

| Table | Status | Readers changed |
|---|---|---|
| Grass/water wild data (Johto, swarm, swarm alt) | Done: `wildmon level, species`, `WILDMON_SIZE` 3 | `wildmons.asm` (now its own section, "Wild Mons"), `pokedex.asm`, `pokedex_area_page.asm`, `home/array.asm`, `radio.asm`, `pokegear.asm` |
| Fish, tree/rock, bug contest, flee/asleep lists | Done: `fishmon`/`fishtimegroup`/`timefishgroup`, `treemon`, `contestmon` (species `dw`); lists are `dw`, end `-1` | `events/fish.asm`, `events/treemons.asm`, `overworld/events.asm`, `battle/core.asm`, `pokedex_area_page*.asm`, `FarSumCurSpeciesChances` |
| Trainer parties, scaled and random teams | Done: `trmon level, species[, item, moves]` (species and moves `dw`); random lists found by pointer (`RandomPartyLists`) | `read_trainer_party.asm`: `SkipTrainer`/`SkipTrainerMon` skip field by field (bytes can be `-1`/`$fe`); `SetTrainerBattleLevel` now reads `TrainerGroups` as 3-byte entries (was 2, a pre-existing bug); dead random-trainer fragment removed from `wildmons.asm` |
| Battle Tower pools (Elite, Champ, Mewtwo) | Done: `bt_mon` writes `dw` species and moves, `BATTLETOWER_MON_STRUCT_LENGTH` 13 | `load_trainer.asm`: `PickRandomBattleTowerCompactMon` (index x13), `ExpandBattleTowerCompactMonToTemp` |
| Dueling Book custom teams (SRAM) | Done: records keep index bits 0-7; bits 8-10 of species and moves go in `sCustomTeamHighBits` (72 bytes, SRAM bank 0; caps indexes at 2047). Old teams read as high bits 0 | `custom_teams.asm`: register packs (`CustomTeams_PackHighBits`), load unpacks (`CustomTeams_ReadIndex`) and checks the species index is 1 to `NUM_POKEMON`; init and delete clear the bits |
| Battle Factory | Done (nothing to convert): rentals come from the Battle Tower pools; `sBattleFactoryTeam`/`sBattleFactoryOffers` are `wPartyCount` copies, packed like the saved party since Phase 5 | none |
| Evolutions and learnsets | Done: `evo method, param[, param2], species` and `learnset level, move` (`dw` species/moves; entries 4/5 and 3 bytes); `EvolutionMoves` is `dw` | Home `SkipEvolutions` (steps entry by entry), `GetMoveIDFromHL`, `GetFarMoveID`; `evolve.asm` (`CheckHowToEvolve`, `TryToEvolve`, `LearnEvolutionMove`, `LearnLevelMoves`, `FillMoves`, `GetPreEvolution`), `move_relearner.asm`, `overworld.asm`/`mon_submenu.asm` level-up checks, `breeding.asm`, `party_menu.asm`, Moon Ball (now reads the item byte: it read past the entry before; no Moon Stone evolutions, so no change), Pokédex evolution and moves pages |
| Egg moves | Done: lists are `dw` moves, end `-1` (index `-1` converts to ID `-1`, so readers keep `cp -1` on the ID) | `egg_master.asm`, `breeding.asm` (`GetEggMove`), Pokédex moves page (page offset is 2 bytes per move) |
| TM/HM/tutor list | Done: `TMHMMoves` is `dw` moves, end `0` (80 entries, match the 8-bit ROM) | `tmhm2.asm`: `GetTMHMMove` converts the entry; new `FindTMHMMove` (search as indexes, carry and position in c) serves `CanLearnTMHMMove` and breeding's TM inheritance |
| Move tables, battle animation IDs | Done: special animations count down from -1 (`const_def -1, -1`), so move indexes never reach them; `BattleAnimations` lists moves only, `SpecialBattleAnimations` the rest (entry `-id - 1`). `ANIM_MISS` + `BATTLEANIM_*` still gives the hit animations. `Moves`, names and descriptions hold no other move's ID (the animation byte is the move itself, checked for all 253), so they only need index lookup: Phase 3. Move lists read by the battle engine and AI (critical hit, Metronome, contact, `data/battle/ai`) and ability species lists go with their readers in Phase 4 | `anim_commands.asm`: `GetBattleAnimEntry` picks the table; `BattleAnimRunScript` plays special animations with the scene off except `ANIM_BATTLE_MISS` (as before); Rollout/Softboiled/Milk Drink checks compare both bytes; `BattleDodgeAnimation` sets the high byte |
| Pokédex orders | Done: `NewPokedexOrder` and `AlphabeticalPokedexOrder` are `dw` (match the 8-bit ROM). `wPokedexOrder` holds indexes since Phase 3 (WRAM bank 3) | `pokedex.asm` `Pokedex_OrderMonsByMode` (new and ABC modes) |
| Script commands | Done: `checkpoke`, `checkpokelevel`, `givepoke`, `getmonname`, `pokepic`, `loadwildmon`, `cry` and `giveegg` take `dw` species (0 still means `wScriptVar` where it did). New `setmonval`/`setmoveval` replace `setval SPECIES`/`setval MOVE` (38 sites; `overworldmon`/`wildpokepic` use `setmonval`). `wScriptVar` stays an 8-bit ID | `scripting.asm` `GetScriptSpecies` and the handlers |
| NPC trades | Done: `NPCTRADE_GIVEMON`/`GETMON` are `dw` (entries 34 bytes, match the 8-bit ROM); `GetTradeAttr` uses `AddNTimes` instead of `* 32`. Fixed `Pokedex_DetailedArea_npctrades` passing an unset `b` to `AddNTimes` | `npc_trade.asm`, `pokedex_area_page.asm` trade check and page |
| Dex area casino, event and gift lists | Done: `CasinoMons`, `EventWildMons` and `GiftMons` species are `dw`, lists end with `dw -1` (match the 8-bit ROM). Fixed `Pokedex_DetailedArea_eventmons` passing an unset `b` to `AddNTimes` | `pokedex_area_page.asm` `DexArea_IsSpeciesListEnd`, casino and event checks and pages |
| Bug Contest winners | Done: each contestant's three mons are `dw species, score` (match the 8-bit ROM) | `judging.asm` `ComputeAIContestantScores` |
| Grand Gauntlet Party Keeper list | Done: `PartyKeeperSpeciesList` is `dw`, ends with `dw -1` (matches the 8-bit ROM) | `BattlePlazaGrandGauntlet.asm` `PickPartyKeeperSpecies` |
| Other event/gift mons | Done (left for later phases, by reader): `odd_eggs.asm` and `bad_egg.asm` are whole party structs (Phase 5 storage). The Battle Plaza tutor list (`BattlePlazaMart.asm` `.FullMoveList`) is read straight from ROM by the scrolling menu as `SCROLLINGMENU_ITEMS_QUANTITY` byte pairs, so it changes with the menu (Phase 3, or build an 8-bit list in a WRAM buffer). `SpriteMons`, pager icons, Buena passwords, `MonMenuOptions` field moves and `ld a, SPECIES` in map asm are generic lookups (Phase 3); legendary battle music is battle code (Phase 4) | none |

The wild tables were checked byte-for-byte against the 8-bit ROM (same levels and species on all
137 maps). `test_16bit_wild.py` covers the nest search and the Pokédex area slot scan. Radio
(Oak's talk) and the pokegear swarm lookup are covered by `test_16bit_wild_radio.py`.
Fish, tree/rock, contest, flee and asleep tables were also compared with the 8-bit ROM (all match);
`test_16bit_wild_misc.py` calls each picker and Pokédex reader. The tree rare-score `.skip` now
steps whole entries, because a species index byte may be ``.
Evolutions, learnsets and evolution moves match the 8-bit ROM for all 253 mons (6 evolutions, 283
learnset entries), and so do the egg move lists (12 moves); `test_16bit_learnsets.py` calls each reader. Pointer tables indexed by
`species - 1` (`EvosAttacksPointers` etc.) still use the 8-bit ID: that is Phase 3.

## Phase 3: Generic engine call sites (Sonnet with review)

Convert every site that reads a species or move out of a struct and uses it to index data:
party menus, stats screen, Pokédex, mon icons, PC UI, move menus, move details, evolution,
level-up, TM/tutor use, Mart/Move Reminder, Name Rater, phone, overworld followers, if present.

Gate: builds; all tests pass; manual check of party, stats, Pokédex, PC, evolution, move learning.

### Phase 3 progress

Readers find an entry with home `GetSpeciesTableEntry` / `GetMoveTableEntry` (a = ID, de = table,
bc = entry size; hl = entry for the ID's index) or `GetIndexedTableEntry` (hl = index). They take
16-bit indexes, so tables stay single, `table_width`-checked blocks for now. CSE's indirect tables
(`LoadIndirectPointer`, about 75 bytes of ROM0) are only needed once a table outgrows a bank.
The "Home" section has 18 bytes left (ROM0's other free bytes are rst gaps), so new home code
must stay small; move per-table logic into the table's bank. Reserved indexes (`$ff00 + ID`, such as
EGG) and 0 give entry ID - 1 mod `$100`, as 8-bit IDs did, so tables padded to `$100` entries
(names, descriptions) keep their EGG and `?` entries.

| Table | Status | Readers |
|---|---|---|
| `BaseData` | Done | `GetBaseData`, `GetGender`, AI type lookups (`double_switch`, `matchup`, `switch_in`, `switch_prediction`) |
| `PokemonNames`, `MoveNames`, `MoveDescriptions` | Done. Move names are a string list: `GetName` hands `MOVE_NAME` to `_GetMoveNameByIndex` in their bank, which skips strings with `GetNthString16` (16-bit count) | `GetPokemonName`, `GetName`/`GetMoveName`, `PrintMoveDescription` |
| `Moves` (move data) | Done: `MoveData_GetEffect`/`Power`/`Type`/`Accuracy`/`PP`/`Chance` (bank of `Moves`; `newfarcall`, a = move ID in and the byte out, keep bc/de/hl) serve the 30 menu, item, learning, trainer-PP and icon reads. The battle engine, AI and ability reads were converted in Phase 4 | `crystals_tm_trader`, `dratini`, `move_details_menu`, `move_icons`, `item_effects`, `item_icons`, `tmhm`, `debug_menu`, `evolve`, `learn`, `mon_menu`, `move_mon` (`FillPP`), `read_trainer_party`, `move_info` |
| `EvosAttacksPointers`, `EggMovePointers`, `EvolutionMoves` | Done: `GetEvosAttacksPointer` and `GetEggMovesPointer` (in the tables' own sections; `newfarcall`, a = species ID, hl = the data pointer, keep bc/de) and `GetSpeciesTableEntry` for `EvolutionMoves` and the party menu's item check. `GetPreEvolution` still walks IDs 1 to `NUM_POKEMON`, which matches the indexes only while species fit in 8 bits | `evolve.asm`, `breeding.asm`, `egg_master.asm`, move relearner, level-up checks, Pokédex pages, `core2.asm`/`effect_commands.asm` |
| `PokemonCries` | Done: `GetCryIndex` returns the row as the 16-bit index - 1 and rejects 0 and indexes past `NUM_POKEMON`; `PlayCry`/`LoadCry` already scale a 16-bit row | `home/audio.asm`, `home/pokemon.asm` |
| `PokedexDataPointerTable` | Done: `GetDexEntryPointer` (b = species ID; `newfarcall` from other banks) serves the dex pages, the radio Pokédex show and the Heavy Ball | `pokedex_2.asm`, `radio.asm`, `item_effects.asm` |
| Pics, palettes, animations | Done: front/back pic pointers use `GetSpeciesTableEntry` (Unown keeps its letter tables); `GetMonROMPalettePointer` indexes `PokemonPalettes` (entry 0 kept) for the normal/shiny lookup and the palette editor; `PokeAnim_SpeciesOrUnownEntry` serves the animation, idle, frames and bitmask tables, and the Kanto/Johto frames bank split compares indexes. `wMonPalOverrideSlots` is still keyed by ID (Phase 5 with the saved overrides) | `load_pics.asm`, `color.asm`, `sprite_palettes.asm`, `pic_animation.asm`, palette editor, PC UI |
| Icons, menu icon palettes, followers | Done: `GetSpeciesIconEntry` (tables with an entry per ID from 0) serves `IconPointers`, `MiniIconPointers` and `MiniMaskPointers`; the icon bank split compares indexes; `MonMenuIconPals` and `FollowerGraphics` use `GetSpeciesTableEntry` | `mon_icons.asm`, `pokedex_grid.asm`, `overworld.asm`, `party_follower.asm` |
| `BattleAnimations` | Done: `GetBattleAnimEntry` already takes the 16-bit `wFXAnimID` (Phase 2); `LoadMoveAnim` and the move details menu now store the move's index. The rest of the battle code stores whole indexes since Phase 4 (`ldanim`) | `anim_commands.asm`, `home/battle.asm`, `effect_commands.asm`, `move_details_menu.asm` |
| Phase 2 leftovers | Done (`ld a, SPECIES` / `ld a, MOVE` constants became `ldspecies` / `ldmove` in Phase 4). `wPokedexOrder` holds 16-bit indexes in WRAM bank 3 (`$d2e2`, room for `MAX_DEX_ORDER_LENGTH` = 512; asserts keep the Battle Tower and Factory records clear of it), read and written by `Pokedex_ReadOrderEntry`/`WriteOrderEntry`; the dex cursor, scroll and counts are still bytes. The Battle Plaza tutor menu lists positions 1-30 and `.TutorMoves` gives each its 16-bit move. `SpriteMons`, the pager icons, Buena's options and `MonMenuOptions` field moves are `dw` indexes | `pokedex.asm`, `pokedex_grid.asm`, `BattlePlazaMart.asm`, `overworld.asm`, `pokegear.asm`, `radio.asm`, `mon_submenu.asm` |
## Phase 4: Custom battle engine, abilities, items, AI (Opus, by hand)

This is the riskiest phase. Work one file per commit:

1. `effect_commands.asm`, `effect_commands_far.asm`, `core.asm`, `core2.asm`.
2. `engine/abilities/*` (species/move checks inside ability logic).
3. `item_effects.asm` and held-item code (signature-mon items, move-type items).
4. AI: `ai/layers/ai_smart.asm`, `sim_moves.asm`, other layers; move lists in AI tables become `dw`.

Approach: where a battle checks the same move often, look up and lock the ID once at battle
start, then keep the cheap `cp` against a WRAM byte (keeps speed). Elsewhere use index compares.

Gate: builds; full regression suite passes; add regression tests for each ability or item
that compares a specific species or move.

### Phase 4 progress

Species come first (the goal is more than 255 species; moves stay at 254 for now). Helpers:
`IsInSpeciesList` (home; a = species ID, hl = `dw` list ending with -1; carry if listed,
preserves every register), `IsInWordArray` (home), `IsAegislash` (home), and the macros
`cpspecies SPECIES` (z if species ID a is that species; clobbers a only) and `cphl16`.

| Area | Status |
|---|---|
| Direct species compares in battle, AI and item code (43 sites) | Done: Master Ball fail list, AI heal legendaries, Smeargle, unscaled-EXP mons, Splash, Unown/Magikarp wild checks, Light Ball (`SpeciesItemBoost` takes the index in bc), Lucky Punch, Aegislash stance (battle and 1-on-1 sim). `GetTMHMName` moved out of home to make room |
| Ability species lists (`data/abilities`, Spikes immunity; about 175 labels) | Done: `dw` lists ending in `dw -1`. `IsInAbilityList(NG)`, `CurMonInList`, `SendOutAbilityPopup`, `surefire_ability`, the turn-end table and every direct search use `IsInSpeciesList`; far lists (`MSim_IsInFarList`, `AI_IsEnemyInFarList`, `MSim_FarAbilityList`, `IsSpeciesImmuneByAbility`, the speed-boost and sim-moves lists) use `IsInFarSpeciesList` (home, list in bank d). `MSim_IsInFarList_Bank` (move effects) keeps `IsInFarByteList` |
| Move compares | Done: every `cp MOVE` in code is `cpmove MOVE` (home `CompareMoveIndex`; z if move ID a is that index; preserves a, bc, de, hl), and constant move IDs load with `ldmove MOVE` (a = its ID through `GetMoveIDFromIndex`; preserves bc, de, hl). Battle animation loads before `LoadAnim`/`BattleItemAnimCommon`, and the `HIGH`/`LOW` compares in `engine/battle_anims`, are animation indexes and stay bytes |
| Move lists and tables | Done: the AI lists (Encore, useful, stall, Rain Dance, Sunny Day, Snow), contact, critical-hit, Metronome exceptions, Overcoat/powder and the boosting-ability lists are `dw` lists searched with `IsInMoveList` (home). `AIHasMoveInArray` checks each enemy move with it. The trap texts and sure-hit abilities are `dw move, pointer` tables found with `IsInWordArray`. Metronome draws a random index (one more random bit once `NUM_ATTACKS` passes 255). The Dratini gift movesets, the debug animation sweep's `MoveTable`, and the wild area special moves (`db` landmark, `dw` species, move) hold indexes. `GetDrainHealingAmount` has Drain Kiss and half entries, and `MSim_NoUsableMove` returns Struggle's ID, so the matchup AI loads no move constant. `MSim_ScaleWord` and `DarkenColorByAQuarter` moved out of home and the AI Matchup bank to make room |
| Battle, AI and ability reads of `Moves` (about 40 sites) | Done: home `GetMoveDataEntry` (a = move ID; hl = its entry; preserves bc, de) and `AILoadMoveStruct` (a = move ID, de = struct; falls into `AICopyMoveStruct`) serve the struct copies; single fields use `MoveData_Get*`. `GetMoveData` and `GetMoveDataEffCmd2` take the move ID (callers lost their `dec a`). `GetMoveAttr`/`GetMoveByte` are gone. Auto-wild's power checks called `GetMovePower` (b = move) with the move in a, so they read a stale b: they now use `MoveData_GetPower`. No battle-start locks: one lookup per read costs about what the old `AddNTimes` did, and the AI banks gained bytes |
| Battle animations from a move (`wFXAnimID`) | Done: new macro `ldanim MOVE` writes the high byte of a constant animation index to `wFXAnimID + 1` and loads its low byte for `LoadAnim`/`BattleItemAnimCommon` (charge turn, Substitute raise/lower and effect, Destiny Bond, Transform, weather items); the Bind release stores the trapping move's index from `GetMoveIndexFromID`; the move selection screen sets index 1 as a word. `LoadAnim` and `BattleItemAnimCommon` no longer touch the high byte |
| Constant species loads (20 sites) | Done: new macro `ldspecies SPECIES` (a = its ID through `GetPokemonIDFromIndex`; preserves bc, de, hl) replaces `ld a, SPECIES` in the Pidgeot fly icons, move details and intro mons, Shuckle gift, Ho-Oh chamber, Unown stamps, Pokédex and palettes, the debug Unown dex, `loadpikachudata`, the beasts check and the Grand Gauntlet Feebas. EGG stays a byte: it is a reserved ID |
| Move data left as bytes | Phase 5: the odd egg and Bad Egg party-struct images (`data/events/odd_eggs.asm`, `data/pc/bad_egg.asm`) hold move and species IDs as stored in a party mon. The Battle Tower mon check (`cp NUM_ATTACKS + 1` on a move ID) assumes IDs below the move count |
## Phase 5: Storage and saves (Opus)

1. Party, box (newbox database entries and metadata), Day-Care, Hall of Fame, Pokédex
   seen/caught bit arrays: store indexes, convert on load/save.
2. Resize the Pokédex flags and any species-sized bit arrays for the new max.
3. Breeding (`breeding.asm`): egg species/moves via index.
4. Bump the save version. Update `docs/newbox_format.md`.

Gate: tests for save, reload, box deposit/withdraw, Day-Care egg, and Hall of Fame all pass
with an index above 255.

### Phase 5 progress

Stored form: each mon keeps the low byte of its species and move indexes where the IDs were, and
the high bits in one byte (`PackMonIndexes`/`UnpackMonIndexes` in `engine/pokemon/stored_indexes.asm`,
section "Stored Mon Indexes"): bits 0-2 species bits 8-10 (`%111` for a reserved `$ffxx` index),
bit 3 + n move n+1's bit 8. That caps stored species at `$6ff` and moves at `$1ff` (asserted).
Tests use `tests/emulator/fake_indexes.py` to give indexes 300/301 stand-in IDs in identity mode.

| Area | Status |
|---|---|
| Saved party and Day-Care | Done: `SavePokemonData`/`SaveBackupPokemonData` pack the SRAM copy (`PackSavedPokemonData`); the high bits go in `wPartyMonIndexHigh` and `wBreedMonIndexHigh`, in the saved padding after the party names. Loading unpacks in WRAM and rebuilds `wPartySpecies` (Eggs keep `EGG`). Breed mons pack only while in the Day-Care. `wEggMon` and `wContestMon` (`wEggMonIndexHigh`, `wContestMonIndexHigh`), `wBugContestSecondPartySpecies` and the roamers' species (`wBugContestSecondSpeciesHigh`, `wRoamMonSpeciesHigh`, species bits only, via `PackSpeciesIndex`) are always packed: they hold kept IDs or zeros whatever the state, and `EGG` and `-1` round trip as reserved indexes |
| Battle Tower previous teams | Done: `sBTMonPrevTrainer1-3` and `sBTMonPrevPrevTrainer1-3` are `dw` species indexes, compared by index when a team is picked |
| Mail | Done: the species is an index, its high byte in `Nationality`'s first byte (never read; the second is 0) and its low byte in `Species`. The author copy is `PLAYER_NAME_LENGTH` bytes, so it no longer overwrites `Nationality`. The struct size is unchanged, so link mail needs no change |
| Newbox entries | Done: `SAVEMON_ALTSPECIES` holds the high bits, bit 7 for an Egg (`EncodeBufferMonIndexes` before the checksum, `DecodeBufferMonIndexes` after it, also for the Bad Egg). The box icon fast path uses `GetStorageIconSpecies`. Box metadata holds only entry numbers |
| Hall of Fame | Done: `hof_mon` species is a 16-bit index, high byte first (so the `-1` list end stays a byte check). `GetHallOfFameParty` moved to "Stored Mon Indexes"; readers use `HOF_ReadSpecies`. `NUM_HOF_TEAMS` went from 30 to 28 to fit (only slots 0 and 1 hold teams). `DisplayHOFMon` prints the index as the dex number (via `wNumSetBitsWord`) |
| Battle Factory | Done: the team and offer copies run to `wPartyMonIndexHighEnd` (`BATTLE_FACTORY_PARTY_DATA_LENGTH` + 6) and pack with `PackPartyImage`; loads unpack with `UnpackPartyImage`, a single offer with `UnpackMonIndexes` |
| Pokedex flags | Done: `wPokedexCaught` and `wPokedexSeen` are `flag_array MAX_DEX_ORDER_LENGTH` (64 bytes each), a flag per index - 1. Bank 1 had no room: caught moved into `wPlayerData`'s saved padding, seen took both old arrays' place in `wPokemonData`, so the save layout did not grow. `PokedexFlagAction` takes hl = array, bc = index, d = action, and ignores index 0 and indexes past the flags; `SetSeenAndCaughtMon`, `SetSeenMon`, `CheckCaughtMon` and `CheckSeenMon` take the species ID (callers lost their `dec a`) and preserve e. The flag counts (`CountSetBits`) are still bytes |
| Breeding | Done: the 15 `cp DITTO` in `breeding.asm` and `daycare.asm` call `IsDitto` (compares the index; preserves a and the other registers). The egg's species comes from `GetPreEvolution` (still an ID walk, see the loop audit) and its moves from the learnset, egg move and TM tables, which Phase 2-3 already read by index; the Egg is stored like any party mon |
| Odd eggs and Bad Egg | Done: the images hold stored-form species and moves (`stored_mon_ids` and `def_stored_index_high` in `macros/data.asm`). `OddEggIndexHigh` holds each odd egg's high bits; `GiveOddEgg` unpacks `wOddEgg` after the copy. The Bad Egg's Alt species byte is the Egg bit plus its high bits, decoded like a newbox entry |
| Save version | Done: `SAVE_CHECK_VALUE_2` doubles as the save version, 127 to 128, so 8-bit saves read as missing. `docs/newbox_format.md` describes the stored form |

## Phase 6: Link, trade, Mystery Gift, edge cases

- Link battle and trade payloads: send indexes, or reject mons above the 8-bit range.
- Mystery Gift, if kept.
- `EGG` and `$ff` sentinels: make sure no index collides with them.
- Search for remaining raw `db`/`cp` uses with the Phase 0 script (it must return zero).

Gate: Phase 0 script reports no unconverted sites.

### Phase 6 progress

| Area | Status |
|---|---|
| Link payload | Done: `PackLinkParty` (after `Link_PrepPartyData_Gen2`) turns the sent party copy into index low bytes, with each mon's packed high bits in its spare `MON_STATUS + 1` byte (bit 7 = Egg). `UnpackLinkParty` (after the OT party is copied) converts back to IDs, clears that byte and rebuilds `wOTPartySpecies`. Code in `engine/link/link_indexes.asm`, inside "Stored Mon Indexes" |
| `EGG` in the link species list | Fixed: `EGG` ($fe) equals `SERIAL_NO_DATA_BYTE`, and the species list lies outside the patched area, so `Link_CopyOTData` dropped it and shifted the rest of the payload (found by reading the code; an Egg in a linked party corrupted the received party). The sent list now holds 0 per mon, then -1 |
| Trade check byte | The Mew/Celebi byte (`GetLinkTradeCheckByte`) compares indexes, and is worked out before the trade adds and evolves a mon, while both IDs are valid |
| Mystery Gift | Nothing to do: `MysteryGiftNPC` gives items only; there is no IR or mon payload |
| Sentinels | Asserted in `home/16bit.asm`: table IDs stay below `EGG` and -1; stored indexes stay below `$ff00` |
| Remaining compares | `cp UNOWN` → `IsUnown` (home, keeps a); `cp MAGIKARP/PIKACHU/SHUCKLE/MEWTWO` → `cpspecies`; follower interactions and `.Starters`, and `BattleMusic_Legendaries`, hold `dw` indexes. Base data's first byte is `base_species` (`db LOW(\1)`): `GetBaseData` overwrites it with the ID, and `tools/content_tools.py` checks it |
| Audit | `tools/16bit_audit.py --check` reports 0. It now accepts `HIGH()`/`LOW()` halves, which are 16-bit compares in parts |

The pack/unpack routines and check byte are unit-tested in `test_16bit_link.py`. A real two-game
link trade (two linked emulators, `harness.link_games`) is tested in `test_link_trade.py`: a
placeholder past 255 traded between games whose ID tables differ, and a trade evolution.

## Phase 7: Above-255 proof and final suite

1. Add a test-only placeholder mon and move with index above 255 (debug/test build only).
2. Emulator tests: catch it, battle with it, use the move, evolve, breed, box, save/reload, trade path.
3. Run the full suite; play-test a long route of the real game.
4. Remove or flag the placeholders before content work begins.

Gate: all tests pass; placeholder works in every system; release build has no placeholders.

Reserved indexes follow CSE: index 0, the -1 list end and `EGG` (index `$fffe`, ID `$fe`) read
the entries just above a table's label (`GetIndexedTableEntry` gives a negative offset). Tables
indexed from 1 hold [EGG, -1, 0] above the label; tables indexed from 0 (icons, minis, palettes)
hold [EGG, -1]. Species therefore run 1 to `NUM_POKEMON` with no gap at 254-256, and `EGG` is a
plain `DEF` rather than the constant after the last species.

The debug build (`_DEBUG`) adds `PLACEHOLDER_254`-`256` (Mewtwo with a breedable egg group; 254
evolves at level 10, 255 at level 20) and `PLACEHOLDER_MOVE_254`-`256` (copies of Tackle).
`tests/emulator/test_16bit_placeholders.py` runs them through catching, battle, evolution, the
Pokédex, breeding, the box, saving and the link payload (steps 1 and 2 done). The `move` macro's
animation byte keeps only the low byte, which is fine: the move struct copies give it the ID.

Moves past 254 (2026-12-22): the Move Dex's list of every move (`MoveDetailsMenuAllMovesList`)
and the debug Give #mon move rows held one byte per move and stopped at `NUM_REAL_MOVES`. Both
now hold 16-bit indexes and run to `NUM_ATTACKS`. `SCROLLINGMENU_ITEMS_MOVE_INDEX` is a word list
(a word count, word indexes, `dw -1`) with a word scroll position (`wMenuScrollPositionHigh`);
entries become IDs only when shown or picked. The debug rows are big-endian words with word
min/max (`debug_row`, `DEBUGROW_FIRST_WORD`). No other byte-sized move list or loop is left.
Tests: test_16bit_move_dex.py, test_debug_menu.py.

**Move cap: 511 indexes.** Stored mons keep a move index in 9 bits (`MAX_STORED_MOVE_INDEX`
`$1ff`, asserted in stored_indexes.asm), and Metronome's random pick asserts
`NUM_ATTACKS < $200`. Past 511, both need a new stored format. The move ID table
(`MOVE_TABLE_ENTRIES`) is separate: it bounds how many moves are live at once, not the count.

`CheckTrainerBattle` moved from Home to ROMX (`engine/overworld/trainer_sight.asm`), freeing
205 bytes of ROM0. It reads the trainer's flag with `GetFarWord`.

Status (2026-12-22): Phase 7 done. The full suite passes, and a manual play-test of the real
game (party, PC, Day-Care, evolution, Pokédex, saving, Battle Tower, the move lists) and of the
debug placeholders (`PLACEHOLDER_256` with `FakeMove256` in the box and in battle) found no
issue. The play-test found that Debug Basics stored move indexes with `loadmem`; it now stores
IDs, and `tools/16bit_audit.py --check` (now in the suite, `test_16bit_audit.py`) flags
`loadmem` with a species or move constant. Steps 1 to 4 are done (the placeholders are
debug-only). A real two-game link trade and trade evolution are tested since (test_link_trade.py).

## Road past 255 species (2026-12-21)

Target: finish the engine work now so the species count can later go past 255 (likely about
350; the final count is not decided) by adding content only. Moves unchanged. Phases 4-7 above
still apply; this section lists what they must also cover, and the work outside them. Sizes
below are worked out for the 512-entry ceiling (`MAX_DEX_ORDER_LENGTH`), so nothing needs redoing
if the count grows. Measured on
the 2026-12-21 build (252 species).

### Hard limits found

| Limit | Now | Needed past 255 |
|---|---|---|
| ROM size | 2 MB MBC3 (`-m 0x10`, 128 banks), 447 KB free in total | About 2.5 KB of ROM per species (pics 1.4 KB, follower 0.35 KB, minis, icons, anims, dex entry, base data, learnset). 2 MB holds about 420 species, so about 350 fits. Only past about 420 would the game need a 4 MB ROM (MBC30 keeps the RTC; MBC5 needs a software clock): decide then, not now |
| `ID16_IDENTITY` | Off (2026-12-22): real tables, IDs allocated on demand | Done. The suite runs with real tables; the harness converts species and move fields |
| `BaseData` / `PokemonNames` | Own sections, pinned in layout.link to banks `$76` ("Base Data") and `$7a` ("Pokemon Names"), which were empty | Done. Base data (about 30 bytes each) and names (10 bytes each) fit about 540 and 1600 species in a bank, so adding species needs no layout change. Every reader uses `BANK(BaseData)` / `BANK(PokemonNames)`; bank `$14` keeps its code |
| Pokédex flags | 512 flags each since Phase 5; `PokedexFlagAction` takes the 16-bit index in bc | Done |
| `wMonPalOverrideSlots` | Gone: `FindMonPalOverride` scans the saved entries by 16-bit index | Done |
| `wPokedexOrder` | 16-bit, 512 entries in WRAM bank 3 | Done (`MAX_DEX_ORDER_LENGTH`) |
| Pokédex cursor, scroll, list end, seen/caught counts | Words (`wNumSetBitsWord`, list and grid positions; the 0-7 cursor and the grid's top row stay bytes) | Done |
| Mon conversion table | `MON_TABLE_ENTRIES` = 100 live IDs, 30 locked | Enough for play (party, box view, battle). The Pokédex list and the grid's cells read indexes and allocate no ID per entry (the cursor's mon gets one). Garbage collection also scans the battle's working species and move fields, so no mon or move in battle loses its ID |

### Species loop and bound audit (new step, before identity is turned off)

These loop or compare by ID against `NUM_POKEMON`. Each must loop by 16-bit index (and get an
ID only when a routine needs one), or compare the index:

- `engine/pokedex/pokedex.asm` (seen/caught scans, `c = NUM_POKEMON` loops, list end checks)
- `engine/pokemon/evolve.asm` (`GetPreEvolution` walks IDs), `engine/pokemon/mon_menu.asm`
- `engine/overworld/wildmons.asm`, `engine/overworld/party_follower.asm`, `engine/pokegear/radio.asm`
- `engine/gfx/color.asm`, `engine/events/mon_palette_editor.asm`, `engine/events/custom_teams.asm`
- `engine/menus/debug_menu.asm` (species row is a byte), `engine/menus/intro_menu.asm` (flag fill)
- `home/pokemon.asm` (`cp NUM_POKEMON + 1`)
- Every `ld a, SPECIES` / `cp SPECIES` left in map scripts and engine code (Phase 6 zero-check)

#### Loop audit progress (2026-12-21)

- `MAX_SPECIES_ID` (16_bit_translation_constants.asm) bounds 8-bit IDs: `NUM_POKEMON` with identity
  on, `MON_TABLE_ENTRIES` off. `IsAPokemon`, the move screen arrows, `FindPartyFollower` and
  `ValidateTempWildMonSpecies` use it.
- `GetPreEvolution` walks `EvosAttacksPointers` and compares indexes (it used to allocate an ID
  per species). The radio Pokédex show picks by index (`PokedexShow_RandomCaughtMon`).
- Debug Give mon: the species row is a big-endian word index; species and move rows are converted
  to IDs when named and given.
- Palette overrides: `wMonPalOverrideSlots` is gone. Entries keep the index (low byte, then the
  high byte in flags bits 2-7); `FindMonPalOverride` scans them. Index 0 marks removal.
- `CountSetBits` returns bc and a big-endian word at `wNumSetBitsWord` (a capped at 255); it is
  in ROMX behind a `farjp` stub. Trainer card, Continue screen, Oak's PC and the grid print words.
- Pokédex list (pokedex.asm): orders, type and area searches, cursor search and listing work on
  indexes; they allocate no IDs (they used to allocate one per species). Names come from
  `PokemonNames` by index; the old-mode number is the index.
- `custom_teams.asm` already checks the index; `intro_menu.asm` needed only the count.
- Pokédex list and grid positions are little-endian words: `wDexListingEnd`,
  `wDexListingScrollOffset`, its backups, `wBackupDexListingPage`, `wDexSearchResultCount` and
  `wDexGridIndex`. `Pokedex_SetListingPosition` places the 7-row listing at a position; the grid
  divides by 5 in 16 bits (`DexGrid_DivMod5Word`). `wDexGridTopRow` stays a byte (103 rows at
  most). Tests: test_16bit_dex_positions.py.
- `wCurPartySpecies` and other working variables stay 8-bit IDs, as `wScriptVar` does; only
  saved fields hold indexes.

- The grid's cells keep indexes (`wDexGridCellMon`, 15 words): seen/caught flags, minis
  (`GetIndexedTableEntry`), palettes (`GetMonPalettePointerByIndex`, `FindMonPalOverrideByIndex`)
  and numbers by index. Only the cursor's mon (`wDexGridSpecies`) gets an ID.
- Saved species fields hold the little-endian index (0: none): `wDexTrackerSpecies`,
  `wLastKOWildSpecies` (Dex Lock) and `wPokepicWildSpecies`, through `StoreSpeciesIndex` and
  `CompareSpeciesIndex` (ROMX, `newfarcall`). Tests: test_16bit_saved_species.py.
- Battle IDs: rather than spend lock slots, garbage collection scans the battle's working
  species (`wTempEnemyMonSpecies`, `wTempBattleMonSpecies`, `wTempWildMonSpecies`,
  `wCurPartySpecies`, `wCurSpecies`, `wTempSpecies`, `wAIProtectMon`) and moves
  (`wBattleLastEnemyMove`, the switch-in saved move structs, `wMagicBounceSavedMove`,
  `wCurMove`) besides the party structs it already scanned. Tests: test_16bit_id_gc.py.
- Tests use indexes: the harness's `read`/`write` (and `call`'s writes) convert species and move
  fields (`SPECIES_FIELDS`, `MOVE_FIELDS`) when identity is off; `mon_id`/`move_id`/
  `mon_index`/`move_index` convert register values; `read_raw`/`write_raw` see IDs.
  With the real tables, the harness allocates an ID by writing a free table entry itself (no
  game code runs, so it works inside a hook); only a full table runs the game's allocator,
  which collects garbage. `call` enters at the VBlank vector when the game does not call
  `DelayFrame` (a battle menu polling the joypad).

#### Identity off: what the suite found (2026-12-22)

Identity mode hid every place where an index low byte stood in for an ID. Found and fixed:

- Move structs: `Moves` keeps each move's index low byte as its animation, so a copied struct's
  `MOVE_ANIM` was no ID, while `cpmove`, the move lists and garbage collection read it as one.
  `GetMoveData`, `GetMoveDataEffCmd2` and `AILoadMoveStruct` now store the move ID there; the
  four plain animation plays in effect_commands.asm convert it back (`GetMoveAnimIndex`), as
  `LoadMoveAnim` already did.
- Move Dex: its list holds move indexes 1 to `NUM_REAL_MOVES`; the new list format
  `SCROLLINGMENU_ITEMS_MOVE_INDEX` hands the callbacks the ID. After a preview the cursor row is
  saved and restored (it was worked out from the selection, as if it were a list number).
- Bill's PC: `wBillsPC_PartyList` to `wBillsPC_QuickIcon` hold species IDs but share the
  overworld map's union, so garbage collection keeps them only while `BILLS_PC_OPEN_F`
  (`wStateFlags`) is set around `UseBillsPC`.
- Speed: a lap of the 16 full boxes took 594 frames (327 in identity mode). Nearly every icon's
  index was missing from the table, and each miss searched all 100 entries before allocating
  (about 6 scanlines), so more icon copies missed their VBlank window (`BillsPC_SafeGet2bpp`
  waits for LY < $40). `wPokemonIndexTablePresence` (64 bytes, taken from the window stack)
  has a bit per species index below `MON_TABLE_PRESENCE_LIMIT` (512): allocation sets it,
  collection rebuilds it from the entries, and a clear bit skips the search. The lap then took
  395 frames. The harness sets the bit when it allocates. Moving `CheckTrainerBattle` out of
  Home made room to run `GetPokemonIndexFromID` and `GetMoveIndexFromID` in Home with no bank
  switch (34 bytes): the lap takes 391 frames, and `make benchmark`'s battle turn start and
  trainer AI decision take 6 frames, as in identity mode (7 before).
- Speed, 2026-12-22 (`make benchmark-pc`, laps of 16 switches): 165 of the 320 icon copies
  still missed the window, as the reads between two copies (ID allocation, now and then a
  collection, the palette with its override search) ran past LY $40. `PCIconLoop` now makes two
  passes: it reads every slot's species, form and palette, then copies all the icons in a tight
  loop. `BillsPC_SafeGet2bpp` also starts a copy in VBlank (LY 144 and up: the palette
  interrupts run from LYC 71 to the screen's end). `wBillsPC_Blank2bppTiles` and
  `wBillsPC_ItemVWF` had drifted off their 16-byte alignment (in the identity build too), so
  each blank slot's copy waited a frame instead of using GDMA: padding realigns them, and asserts
  keep them aligned. Full boxes: 391 to 265 frames (327 in identity mode). Empty boxes: 337 to
  48 frames. No ID handling changed: the
  icon lists stay garbage-collection roots, and the copy pass allocates nothing.
  `test_pc_box_switch.py` checks each slot's VRAM tiles against its mini (an Unown's by its form)
  and that empty slots are blank.
- Garbage collection also keeps the IDs outside battle: `wFollowerSpecies`, the evolution's old
  and new species, `wPokeAnimSpecies` and `wDexGridSpecies` (`wMSimSavedPlayerMon` copies a party
  mon, which is kept already). `wTempSpecies` shares its byte with `wNamedObjectIndex` and
  `wTextDecimalByte`, as in pokecrystal: collection can at worst keep one stale ID.
- Lock slots (`_LockPokemonID`) stay unused: collection roots cover every case found so far.
- The Hall of Fame prints the index as the dex number (it printed the ID).

### Order of work

1. Phase 4 (battle, abilities, items, AI) and Phase 5 (storage, Pokédex flags, saves).
2. The loop and bound audit above; widen the Pokédex counters; replace `wMonPalOverrideSlots`.
3. Phase 6 (link, Mystery Gift, sentinels). `EGG` stays the reserved ID `$fe` (index `$fffe`).
4. Turn `ID16_IDENTITY` off (done). The suite must pass with no content change.
5. Phase 7 proof with placeholder species and moves at indexes 254-256 (debug build only).
6. Move `BaseData` and `PokemonNames` into their own banks (done: `$76`, `$7a`).
7. Content work (new species) as a separate project. Move to a 4 MB ROM only if the count goes past about 420.

## Rough effort split

| Phase | Share | Notes |
|---|---|---|
| 0 Audit | 5% | Saves cost in every later phase |
| 1 Core | 15% | Mostly a port |
| 2 Data | 10% | Scripted |
| 3 Generic sites | 15% | Many sites, low risk |
| 4 Battle/abilities/items/AI | 30% | Highest risk |
| 5 Storage | 15% | Saves and newbox |
| 6 Link/edge | 5% | |
| 7 Proof/tests | 5%+ | Plus bug fixing |

## Main risks

- A missed `cp SPECIES` compiles fine and fails silently. The Phase 0 site list and the Phase 6
  zero-check guard against this.
- LRU eviction mid-battle: lock the IDs of every mon and move in battle.
- WRAM/ROM0 space for the tables and home routines.
- Speed: index lookups in hot battle/AI loops. Cache locked IDs instead.

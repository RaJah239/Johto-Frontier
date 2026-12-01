# Pokedex migration progress

Resume with `.claude-tools/dexmig` (git-excluded; python3). Run from the repo root:
- `python3 .claude-tools/dexmig/mig.py swap OLD NEW` swaps tables/assets/refs (edits only, no build)
- fix remaining references by hand (`mig.py remaining OLD`), build (`make -j2`), run tests, commit `[dex] Replace Old with New`
- `python3 .claude-tools/dexmig/progress.py` regenerates this file from `.claude-tools/dexmig/state.json`

Done: 58 in-place swaps, then one commit adding Melmetal (ID 253) and reordering every species-indexed table to POKEDEX_LIST.txt
(IDs 1-253, EGG 254, JOHTO_POKEMON boundary kept at ID 0x98 with the frames files re-split), then final verification.

## Phase: complete

## Completed swaps (58/57)

- SUNKERN -> GLACEON 40d427fb6
- CYNDAQUIL -> LEAFEON ae37cce6b : Elm's Lab starter is Quilava; swarm table uses Flaaffy
- TOTODILE -> POLIWHIRL c75958811 : Elm's Lab starter is Croconaw
- CHIKORITA -> POLIWRATH 9391755d3 : Elm's Lab starter is Bayleef
- TOGEPI -> POLITOED 6c745a86e : Mr. Pokemon's egg is Togetic
- CHARMANDER -> MAWILE 409699d96 : Overworld sprite/doll species -> Charmeleon
- SQUIRTLE -> DUOSION 73fcee9a6 : Overworld sprite/doll species -> Wartortle
- TURTWIG -> REUNICLUS a8d514cb7 : Overworld sprite/doll species -> Torterra
- GROTLE -> COTTONEE f7ca7ae0d
- TORCHIC -> WHIMSICOTT 8316221d8
- ROWLET -> MACHOKE 9977b552a
- DARTRIX -> MACHAMP de6f5839d
- DECIDUEYE -> SLOWKING 94cf6ed99 : BT entry removed
- RALTS -> FOONGUS f995c36f5
- SUNFLORA -> AMOONGUSS c043cc94c
- PIDGEY -> DIPPLIN 84a550a25 : Overworld/NPC species -> Pidgeotto; tree mons use Pidgeotto
- ZUBAT -> HYDRAPPLE 74edb9ab6 : Placeholder trainers use Golbat
- TEDDIURSA -> ROSELIA bf2cbbc60 : Odd egg Teddiursa -> Ursaring
- MAREEP -> ROSERADE dc0b93e1c : Mareep Call is now Flaaffy Call (pager, item text, NPC text)
- WIMPOD -> KADABRA 35161d287 : Bug contest Wimpod slot -> Yanma; rebalanced Pics 5
- GOLISOPOD -> ALAKAZAM c2d4b1f67 : Bug contest Golisopod slot -> Yanmega; BT entry removed
- RHYHORN -> VULPIX 8403a2598
- GASTLY -> NINETALES 425ead5cc : Debug trainer Ping uses Haunter
- NATU -> NINETALES_A b5a98ab96 : Overworld NPC species -> Hoothoot (sprite art unchanged); rebalanced pics
- KATU -> DUGTRIO_A 8401dd6f6
- XATU -> MAGMORTAR de302801d : BT entry removed
- GROWLITHE -> PRIMARINA 0f2feca48 : Overworld NPC species -> Houndour
- ARCANINE -> EXPLOUD 5f4f0be54 : Exploud sprites from chattycrystal; BT entry removed
- GIBLE -> TYRANTRUM 51a2cfdaf
- MAKUHITA -> DRAGONITE 058ad9534 : Dragonite sprites from sour
- HARIYAMA -> HYDREIGON f9e8225d1 : Overworld NPC/doll species -> Primeape
- IRON_MOTH -> GOODRA 64df5df3d : Iron Moth shared Volcarona's icon: Goodra icon added
- TROPIUS -> DRAGAPULT 4156e138f : Removed Tropius+Stick crit code
- TANGELA -> BAXCALIBUR 8bbc44dbd : Tangela Call is now Roselia Call
- TANGROWTH -> VOLCANION d58f829f5
- LITWICK -> IVYSAUR 56db729e6
- LAMPENT -> VENUSAUR 979170757 : rebalanced pics
- VOLTORB -> SABLEYE dfcee0d21 : NPC trade and Rocket trap use Magneton; rebalanced pics
- ELECTRODE -> SHELLDER 38978a72d : Rocket trap, doll, sprite use Magneton
- ELEKID -> CLOYSTER ad645480b : swap
- MAGNEMITE -> VIKAVOLT 41d2af2b1 : Rocket B1F wildmon uses Magneton
- REMORAID -> DUSCLOPS 1d50a290a : fish tables use Feebas
- OCTILLERY -> DUSKNOIR d7cf995f8 : swap; rebalanced pics
- MANTINE -> EELEKTROSS e4c2d7909 : swap
- SEEL -> DHELMISE 91fa5a9c4 : drop Seel/Dewgong Polar Fang boost; rebalanced pics
- DEWGONG -> DRAGALGE 3ae7fcfe6 : swap
- HORSEA -> HONCHKROW fa841e60f : fish tables use Staryu; rebalanced pics
- STANTLER -> MARSHTOMP cdf96b2bd : swap
- WYRDEER -> SWAMPERT 49086e23c : swap
- SMOOCHUM -> JUMPLUFF f78de2cec : swap
- SWINUB -> GROVYLE afaac947c : swap
- RIOLU -> SCEPTILE e9d37640d : Kiyo gift and encounter use Mankey
- NIDOKING -> CRABOMINABLE e8089a6f8 : drop Nidoking always-male rule
- REGIROCK -> DONDOZO 08a3cca0d : drop Regi master ball entries
- REGICE -> CYCLIZAR 8f3b9a1ea : swap
- REGISTEEL -> KROOKODILE 6ca6b9ab4 : swap; rebalanced pics
- REGIGIGAS -> RHYPERIOR 4d446f8d4 : swap
- VICTINI -> MIMIKYU a30d092bc : drop Victini master ball entry

## Remaining swaps


## Issues / flags

- KrisGroup (unused dummy trainer) had only Cyndaquil: now Quilava lv5 so the party is not empty (review)
- Starters: Elm's Lab now gives Quilava/Croconaw/Bayleef at lv5 (Cyndaquil/Totodile/Chikorita removed)
- 30 unused placeholder trainers (`L@`, Scientist/Giovanni/Proton... group chain) were Zubat-only: kept as lv2 Golbat so no party is empty (review)
- Odd Egg entry for Teddiursa now hatches Ursaring (egg structure/probabilities unchanged)
- Trainer Ping (debug trainer, 5 Gastly-only teams) keeps Haunter lv1-5 so no party is empty (review)
- Mareep Call is now Flaaffy Call and Tangela Call is now Roselia Call (items, pager, text, flag comments)
- Seel/Dewgong Polar Fang attack boost and Tropius+Stick crit boost removed with their species; Polar Fang item stays with a "no effect" description
- Nidoking always-male rule removed; Regi* and Victini entries removed from the Master Ball fail list
- Kiyo (Mount Mortar) gift Riolu is now a Mankey; Pokebros swarm NPC and Pokemon Academy lists now name the replacement swarm species
- Fish tables: Remoraid -> Feebas, Horsea -> Staryu. Wild/swarm/tree/Rocket trap species replaced by retained species of the same area
- Overworld NPC sprite art is unchanged for removed species; their species fields now point to retained species
- IDs of all species changed: old saves are not compatible with this ROM (save-compat not preserved)
- Missing footprint/icon source PNGs were regenerated from the existing .1bpp/.2bpp so a fresh checkout builds; placeholder footprints for new species are original shapes
- Left on purpose: Voltorb Flip minigame name/graphics, Natu mail graphic and "NATU-print MAIL" description, credits Smoochum GFX file name, dialogue lines that only mention a removed species by name in unrelated flavor text
- Ursaluna B uses in-game name "Ursaluna B"; Crabominable is "Crabominal"; Ninetales (Alolan) is "NinetalesA" (10 character limit)

## Testing
- Build: rgbds 0.7.0 `make -j2`, EXIT 0, no new warnings per swap.
- Per swap: quick subset of .claude-tools/romtest tests compared with a baseline run of the original commit; full suite every few swaps.
- Known baseline failures (unchanged): test_cherry_blossoms 20/21, test_gallade_call 4/5, test_map_blocks (error), test_map_weather.
- Final full suite equals the baseline run of the original commit. Tests that hardcoded removed species were edited (git-excluded); test_gallade_call counts the species ID byte in a script, so it was made ID-independent.
- Clean build from `git archive HEAD` succeeds (no reliance on untracked generated files).
- No emulator available: nothing was run in an emulator or on hardware. Graphics were checked only by the build (rgbgfx) and the decompress test.

## Placeholder assets (created, not taken from another repo)
- Cries: all new species reuse an existing cry ID with custom pitch/length (placeholder, see .claude-tools/dexmig/newdata.py CRY).
- Dex text, base stats, heights/weights for species not in polishedcrystal/sour were authored from canonical values.
- Footprints missing in other repos were drawn as simple placeholder shapes (footprints.py).

; Mods: perks the player owns for good and equips in a few slots (engine/menus/mods.asm).
; ModNames, ModDescriptions, ModConflicts and ModIcons follow this order.
	const_def
	const MOD_HEALER_CHARM ; every HEALER_CHARM_STEPS steps, the party heals 1/16 of max HP
	const MOD_SHINY_CHARM  ; doubles the shiny odds (RollShininess)
	const MOD_DEX_TRACKER  ; KOs of one wild species chain up its shiny odds (RollWildShininess)
	const MOD_AMBROSIA     ; fully heals the party after each battle outdoors (AmbrosiaAfterBattle)
	const MOD_NOMAD_SIGIL  ; no wild or sight trainer battles; keep money on whiteout
	const MOD_SMOKE_BALL    ; run from any non-shiny wild encounter (TryToRunAwayFromBattle)
	const MOD_POWER_BELT    ; doubles Effort Values gained in battle (GiveExperiencePoints)
	const MOD_ANGLER_PRO    ; every fishing rod always bites (Fish)
	const MOD_PICKUP_LOOT   ; 10% chance for bonus loot after wild KO (_TryPickupLoot)
	const MOD_DEX_LOCK      ; auto-KO last wild KO'd species, else auto-run (AutoWild_BattleStart)
	const MOD_TREE_SHAKER   ; every headbutted tree in a tree area holds a mon (TreeMonEncounter)
	const MOD_ROCK_BREAKER  ; every smashed rock in a rock area holds a mon (RockMonEncounter)
	const MOD_AMULET_COIN   ; doubles money won in battle, Pay Day's too (GiveMoney/CheckPayDay)
	const MOD_FRENZY_MUSK   ; every new spawn is aggressive; idle spawns twice as fast (SetSpawnBehavior)
DEF NUM_MODS EQU const_value

DEF MOD_BYTES EQU 4 ; wModsOwned: a bit per mod
	assert NUM_MODS <= MOD_BYTES * 8

DEF MOD_ICON_ENTRY_LENGTH EQU 3 + 2 * 2 ; ModIcons: a far pointer to its graphics, two colours
DEF MOD_ICON_NO_CORNERS_F EQU 7 ; LoadModIcon's palette bit: drop the icon's corner pixels
DEF MOD_ICON_NO_CORNERS EQU 1 << MOD_ICON_NO_CORNERS_F

DEF HEALER_CHARM_STEPS EQU 64 ; a power of 2

DEF MAX_MOD_SLOTS EQU 4 ; all open from the start

; The Dex Tracker's chain (wDexTrackerSpecies, wDexTrackerChain): each wild KO of
; the chained species adds 1, up to DEX_TRACKER_MAX_CHAIN; a KO of another species
; starts a new chain at 1. Catching a wild mon or unequipping the mod ends the chain.
DEF DEX_TRACKER_MAX_CHAIN EQU 50

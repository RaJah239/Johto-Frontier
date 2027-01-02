; Ability names (<=17 chars) and 1-3 line descriptions (<=18 chars/line)
; for the summary screen's Ability page (engine/pokemon/summary/purple_page.asm).
; Indexed by ABILITY_* (0..NUM_ABILITIES).

AbilityNamePointers::
	table_width 2, AbilityNamePointers
	dw AbilityName_None
	; BOOST (1..18)
	dw AbilityName_Guts
	dw AbilityName_Rivalry
	dw AbilityName_SandForce
	dw AbilityName_Technician
	dw AbilityName_SheerForce
	dw AbilityName_Analytic
	dw AbilityName_Multiscale
	dw AbilityName_ThickFat
	dw AbilityName_SolarPower
	dw AbilityName_IronArm
	dw AbilityName_ZenFocus
	dw AbilityName_RainSurge
	dw AbilityName_PillowFort
	dw AbilityName_ChrysalisHide
	dw AbilityName_Sharpness
	dw AbilityName_Ballistics
	dw AbilityName_IronFist
	dw AbilityName_StrongJaw
	; EFF_DEF (19..21)
	dw AbilityName_TintedLens
	dw AbilityName_SolidRock
	dw AbilityName_FurCoat
	; TYPE_IMMUNE (22..26)
	dw AbilityName_FlameWard
	dw AbilityName_Grounded
	dw AbilityName_Immunity
	dw AbilityName_Levitate
	dw AbilityName_Waterproof
	; ENTRY (27..61)
	dw AbilityName_SpinGuard
	dw AbilityName_Drizzle
	dw AbilityName_Drought
	dw AbilityName_SandStream
	dw AbilityName_SnowWarning
	dw AbilityName_NaturalCure
	dw AbilityName_Seedfall
	dw AbilityName_DefenseMode
	dw AbilityName_Scrappy
	dw AbilityName_Intimidate
	dw AbilityName_Menace
	dw AbilityName_StiflingAura
	dw AbilityName_CleanSweep
	dw AbilityName_LightBarrier
	dw AbilityName_RockSnare
	dw AbilityName_Caltropper
	dw AbilityName_VenomField
	dw AbilityName_SilkSnare
	dw AbilityName_ChronoShift
	dw AbilityName_Fortify
	dw AbilityName_Imposter
	dw AbilityName_ReflectBarrier
	dw AbilityName_InfernalHowl
	dw AbilityName_BattleStance
	dw AbilityName_BattleDrive
	dw AbilityName_FadeIn
	dw AbilityName_Download
	dw AbilityName_TrueSight
	dw AbilityName_FogOfWar
	dw AbilityName_ChaoticBoost
	dw AbilityName_Sanctuary
	dw AbilityName_Siegebreaker
	dw AbilityName_Provocateur
	dw AbilityName_Disarm
	dw AbilityName_Allure
	; TURN_END (62..70)
	dw AbilityName_Recovery
	dw AbilityName_SpeedBoost
	dw AbilityName_Hydration
	dw AbilityName_IceBody
	dw AbilityName_RainDish
	dw AbilityName_SandBody
	dw AbilityName_Tenacity
	dw AbilityName_Photosynthesis
	dw AbilityName_Harvest
	; KO (71..76)
	dw AbilityName_Moxie
	dw AbilityName_Ignis
	dw AbilityName_FlashStep
	dw AbilityName_LifeDrain
	dw AbilityName_Renewal
	dw AbilityName_Bloodlust
	; TRAP (77..79)
	dw AbilityName_ArenaTrap
	dw AbilityName_MagnetPull
	dw AbilityName_ShadowTag
	; OTHER (80..140)
	dw AbilityName_Aftermath
	dw AbilityName_BadDreams
	dw AbilityName_Blessing
	dw AbilityName_Chlorophyll
	dw AbilityName_Combatant
	dw AbilityName_Contrary
	dw AbilityName_CritGuard
	dw AbilityName_DrowsyAura
	dw AbilityName_FeralMind
	dw AbilityName_GaleWings
	dw AbilityName_HazardGuard
	dw AbilityName_HugePower
	dw AbilityName_Infiltrator
	dw AbilityName_IronWill
	dw AbilityName_KeenEye
	dw AbilityName_Kindle
	dw AbilityName_LeafBladeCrits
	dw AbilityName_LeafGuard
	dw AbilityName_MagicBounce
	dw AbilityName_MagicGuard
	dw AbilityName_MoldBreaker
	dw AbilityName_NeutralizingGas
	dw AbilityName_NoGuard
	dw AbilityName_Oblivious
	dw AbilityName_Overcoat
	dw AbilityName_Overdrive
	dw AbilityName_PoisonHeal
	dw AbilityName_Prankster
	dw AbilityName_PreemptIronHead
	dw AbilityName_PreemptZenHead
	dw AbilityName_Pressure
	dw AbilityName_QuickDraw
	dw AbilityName_Regenerator
	dw AbilityName_Resilience
	dw AbilityName_RockHead
	dw AbilityName_RoughSkin
	dw AbilityName_RunAway
	dw AbilityName_SandRush
	dw AbilityName_Serenity
	dw AbilityName_SlashCrits
	dw AbilityName_SlushRush
	dw AbilityName_Sniper
	dw AbilityName_SnowCloak
	dw AbilityName_Stall
	dw AbilityName_StickyHold
	dw AbilityName_Stonebound
	dw AbilityName_Stormbound
	dw AbilityName_Sturdy
	dw AbilityName_SuctionCups
	dw AbilityName_SuperLuck
	dw AbilityName_SureShock
	dw AbilityName_SureStream
	dw AbilityName_SwiftSwim
	dw AbilityName_TrueBlizzard
	dw AbilityName_TrueFlame
	dw AbilityName_TrueHorn
	dw AbilityName_TypeSync
	dw AbilityName_Ultimate
	dw AbilityName_Unaware
	dw AbilityName_Unburden
	dw AbilityName_Unshaken
	assert_table_length NUM_ABILITIES + 1

AbilityDescPointers::
	table_width 2, AbilityDescPointers
	dw AbilityDesc_None
	; BOOST (1..18)
	dw AbilityDesc_Guts
	dw AbilityDesc_Rivalry
	dw AbilityDesc_SandForce
	dw AbilityDesc_Technician
	dw AbilityDesc_SheerForce
	dw AbilityDesc_Analytic
	dw AbilityDesc_Multiscale
	dw AbilityDesc_ThickFat
	dw AbilityDesc_SolarPower
	dw AbilityDesc_IronArm
	dw AbilityDesc_ZenFocus
	dw AbilityDesc_RainSurge
	dw AbilityDesc_PillowFort
	dw AbilityDesc_ChrysalisHide
	dw AbilityDesc_Sharpness
	dw AbilityDesc_Ballistics
	dw AbilityDesc_IronFist
	dw AbilityDesc_StrongJaw
	; EFF_DEF (19..21)
	dw AbilityDesc_TintedLens
	dw AbilityDesc_SolidRock
	dw AbilityDesc_FurCoat
	; TYPE_IMMUNE (22..26)
	dw AbilityDesc_FlameWard
	dw AbilityDesc_Grounded
	dw AbilityDesc_Immunity
	dw AbilityDesc_Levitate
	dw AbilityDesc_Waterproof
	; ENTRY (27..61)
	dw AbilityDesc_SpinGuard
	dw AbilityDesc_Drizzle
	dw AbilityDesc_Drought
	dw AbilityDesc_SandStream
	dw AbilityDesc_SnowWarning
	dw AbilityDesc_NaturalCure
	dw AbilityDesc_Seedfall
	dw AbilityDesc_DefenseMode
	dw AbilityDesc_Scrappy
	dw AbilityDesc_Intimidate
	dw AbilityDesc_Menace
	dw AbilityDesc_StiflingAura
	dw AbilityDesc_CleanSweep
	dw AbilityDesc_LightBarrier
	dw AbilityDesc_RockSnare
	dw AbilityDesc_Caltropper
	dw AbilityDesc_VenomField
	dw AbilityDesc_SilkSnare
	dw AbilityDesc_ChronoShift
	dw AbilityDesc_Fortify
	dw AbilityDesc_Imposter
	dw AbilityDesc_ReflectBarrier
	dw AbilityDesc_InfernalHowl
	dw AbilityDesc_BattleStance
	dw AbilityDesc_BattleDrive
	dw AbilityDesc_FadeIn
	dw AbilityDesc_Download
	dw AbilityDesc_TrueSight
	dw AbilityDesc_FogOfWar
	dw AbilityDesc_ChaoticBoost
	dw AbilityDesc_Sanctuary
	dw AbilityDesc_Siegebreaker
	dw AbilityDesc_Provocateur
	dw AbilityDesc_Disarm
	dw AbilityDesc_Allure
	; TURN_END (62..70)
	dw AbilityDesc_Recovery
	dw AbilityDesc_SpeedBoost
	dw AbilityDesc_Hydration
	dw AbilityDesc_IceBody
	dw AbilityDesc_RainDish
	dw AbilityDesc_SandBody
	dw AbilityDesc_Tenacity
	dw AbilityDesc_Photosynthesis
	dw AbilityDesc_Harvest
	; KO (71..76)
	dw AbilityDesc_Moxie
	dw AbilityDesc_Ignis
	dw AbilityDesc_FlashStep
	dw AbilityDesc_LifeDrain
	dw AbilityDesc_Renewal
	dw AbilityDesc_Bloodlust
	; TRAP (77..79)
	dw AbilityDesc_ArenaTrap
	dw AbilityDesc_MagnetPull
	dw AbilityDesc_ShadowTag
	; OTHER (80..140)
	dw AbilityDesc_Aftermath
	dw AbilityDesc_BadDreams
	dw AbilityDesc_Blessing
	dw AbilityDesc_Chlorophyll
	dw AbilityDesc_Combatant
	dw AbilityDesc_Contrary
	dw AbilityDesc_CritGuard
	dw AbilityDesc_DrowsyAura
	dw AbilityDesc_FeralMind
	dw AbilityDesc_GaleWings
	dw AbilityDesc_HazardGuard
	dw AbilityDesc_HugePower
	dw AbilityDesc_Infiltrator
	dw AbilityDesc_IronWill
	dw AbilityDesc_KeenEye
	dw AbilityDesc_Kindle
	dw AbilityDesc_LeafBladeCrits
	dw AbilityDesc_LeafGuard
	dw AbilityDesc_MagicBounce
	dw AbilityDesc_MagicGuard
	dw AbilityDesc_MoldBreaker
	dw AbilityDesc_NeutralizingGas
	dw AbilityDesc_NoGuard
	dw AbilityDesc_Oblivious
	dw AbilityDesc_Overcoat
	dw AbilityDesc_Overdrive
	dw AbilityDesc_PoisonHeal
	dw AbilityDesc_Prankster
	dw AbilityDesc_PreemptIronHead
	dw AbilityDesc_PreemptZenHead
	dw AbilityDesc_Pressure
	dw AbilityDesc_QuickDraw
	dw AbilityDesc_Regenerator
	dw AbilityDesc_Resilience
	dw AbilityDesc_RockHead
	dw AbilityDesc_RoughSkin
	dw AbilityDesc_RunAway
	dw AbilityDesc_SandRush
	dw AbilityDesc_Serenity
	dw AbilityDesc_SlashCrits
	dw AbilityDesc_SlushRush
	dw AbilityDesc_Sniper
	dw AbilityDesc_SnowCloak
	dw AbilityDesc_Stall
	dw AbilityDesc_StickyHold
	dw AbilityDesc_Stonebound
	dw AbilityDesc_Stormbound
	dw AbilityDesc_Sturdy
	dw AbilityDesc_SuctionCups
	dw AbilityDesc_SuperLuck
	dw AbilityDesc_SureShock
	dw AbilityDesc_SureStream
	dw AbilityDesc_SwiftSwim
	dw AbilityDesc_TrueBlizzard
	dw AbilityDesc_TrueFlame
	dw AbilityDesc_TrueHorn
	dw AbilityDesc_TypeSync
	dw AbilityDesc_Ultimate
	dw AbilityDesc_Unaware
	dw AbilityDesc_Unburden
	dw AbilityDesc_Unshaken
	assert_table_length NUM_ABILITIES + 1

; =========
; = Names =
; =========
AbilityName_None:            db "None@"
AbilityName_Guts:            db "Guts@"
AbilityName_Rivalry:         db "Rivalry@"
AbilityName_SandForce:       db "Sand Force@"
AbilityName_Technician:      db "Technician@"
AbilityName_SheerForce:      db "Sheer Force@"
AbilityName_Analytic:        db "Analytic@"
AbilityName_Multiscale:      db "Multiscale@"
AbilityName_ThickFat:        db "Thick Fat@"
AbilityName_SolarPower:      db "Solar Power@"
AbilityName_IronArm:         db "Iron Arm@"
AbilityName_ZenFocus:        db "Zen Focus@"
AbilityName_RainSurge:       db "Rain Surge@"
AbilityName_PillowFort:      db "Pillow Fort@"
AbilityName_ChrysalisHide:   db "Chrysalis Hide@"
AbilityName_Sharpness:       db "Sharpness@"
AbilityName_Ballistics:      db "Ballistics@"
AbilityName_IronFist:        db "Iron Fist@"
AbilityName_StrongJaw:       db "Strong Jaw@"
AbilityName_TintedLens:      db "Tinted Lens@"
AbilityName_SolidRock:       db "Solid Rock@"
AbilityName_FurCoat:         db "Fur Coat@"
AbilityName_FlameWard:       db "Flame Ward@"
AbilityName_Grounded:        db "Grounded@"
AbilityName_Immunity:        db "Immunity@"
AbilityName_Levitate:        db "Levitate@"
AbilityName_Waterproof:      db "Waterproof@"
AbilityName_SpinGuard:       db "Spin Guard@"
AbilityName_Drizzle:         db "Drizzle@"
AbilityName_Drought:         db "Drought@"
AbilityName_SandStream:      db "Sand Stream@"
AbilityName_SnowWarning:     db "Snow Warning@"
AbilityName_NaturalCure:     db "Natural Cure@"
AbilityName_Seedfall:        db "Seedfall@"
AbilityName_DefenseMode:     db "Defense Mode@"
AbilityName_Scrappy:         db "Scrappy@"
AbilityName_Intimidate:      db "Intimidate@"
AbilityName_Menace:          db "Menace@"
AbilityName_StiflingAura:    db "Stifling Aura@"
AbilityName_CleanSweep:      db "Clean Sweep@"
AbilityName_LightBarrier:    db "Light Barrier@"
AbilityName_RockSnare:       db "Rock Snare@"
AbilityName_Caltropper:      db "Caltropper@"
AbilityName_VenomField:      db "Venom Field@"
AbilityName_SilkSnare:       db "Silk Snare@"
AbilityName_ChronoShift:     db "Chrono Shift@"
AbilityName_Fortify:         db "Fortify@"
AbilityName_Imposter:        db "Imposter@"
AbilityName_ReflectBarrier:  db "Reflect Barrier@"
AbilityName_InfernalHowl:    db "Infernal Howl@"
AbilityName_BattleStance:    db "Battle Stance@"
AbilityName_BattleDrive:     db "Battle Drive@"
AbilityName_FadeIn:          db "Fade In@"
AbilityName_Download:        db "Download@"
AbilityName_TrueSight:       db "True Sight@"
AbilityName_FogOfWar:        db "Fog of War@"
AbilityName_ChaoticBoost:    db "Chaotic Boost@"
AbilityName_Sanctuary:       db "Sanctuary@"
AbilityName_Siegebreaker:    db "Siegebreaker@"
AbilityName_Provocateur:     db "Provocateur@"
AbilityName_Disarm:          db "Disarm@"
AbilityName_Allure:          db "Allure@"
AbilityName_Recovery:        db "Recovery@"
AbilityName_SpeedBoost:      db "Speed Boost@"
AbilityName_Hydration:       db "Hydration@"
AbilityName_IceBody:         db "Ice Body@"
AbilityName_RainDish:        db "Rain Dish@"
AbilityName_SandBody:        db "Sand Body@"
AbilityName_Tenacity:        db "Tenacity@"
AbilityName_Photosynthesis:  db "Photosynthesis@"
AbilityName_Harvest:         db "Harvest@"
AbilityName_Moxie:           db "Moxie@"
AbilityName_Ignis:           db "Ignis@"
AbilityName_FlashStep:       db "Flash Step@"
AbilityName_LifeDrain:       db "Life Drain@"
AbilityName_Renewal:         db "Renewal@"
AbilityName_Bloodlust:       db "Blood Lust@"
AbilityName_ArenaTrap:       db "Arena Trap@"
AbilityName_MagnetPull:      db "Magnet Pull@"
AbilityName_ShadowTag:       db "Shadow Tag@"
AbilityName_Aftermath:       db "Aftermath@"
AbilityName_BadDreams:       db "Bad Dreams@"
AbilityName_Blessing:        db "Blessing@"
AbilityName_Chlorophyll:     db "Chlorophyll@"
AbilityName_Combatant:       db "Combatant@"
AbilityName_Contrary:        db "Contrary@"
AbilityName_CritGuard:       db "Crit Guard@"
AbilityName_DrowsyAura:      db "Drowsy Aura@"
AbilityName_FeralMind:       db "Feral Mind@"
AbilityName_GaleWings:       db "Gale Wings@"
AbilityName_HazardGuard:     db "Hazard Guard@"
AbilityName_HugePower:       db "Huge Power@"
AbilityName_Infiltrator:     db "Infiltrator@"
AbilityName_IronWill:        db "Iron Will@"
AbilityName_KeenEye:         db "Keen Eye@"
AbilityName_Kindle:          db "Kindle@"
AbilityName_LeafBladeCrits:  db "Keen Blade@"
AbilityName_LeafGuard:       db "Leaf Guard@"
AbilityName_MagicBounce:     db "Magic Bounce@"
AbilityName_MagicGuard:      db "Magic Guard@"
AbilityName_MoldBreaker:     db "Mold Breaker@"
AbilityName_NeutralizingGas: db "Neutralizing Gas@"
AbilityName_NoGuard:         db "No Guard@"
AbilityName_Oblivious:       db "Oblivious@"
AbilityName_Overcoat:        db "Overcoat@"
AbilityName_Overdrive:       db "Overdrive@"
AbilityName_PoisonHeal:      db "Poison Heal@"
AbilityName_Prankster:       db "Prankster@"
AbilityName_PreemptIronHead: db "Preempt Iron@"
AbilityName_PreemptZenHead:  db "Preempt Zen@"
AbilityName_Pressure:        db "Pressure@"
AbilityName_QuickDraw:       db "Quick Draw@"
AbilityName_Regenerator:     db "Regenerator@"
AbilityName_Resilience:      db "Resilience@"
AbilityName_RockHead:        db "Rock Head@"
AbilityName_RoughSkin:       db "Rough Skin@"
AbilityName_RunAway:         db "Run Away@"
AbilityName_SandRush:        db "Sand Rush@"
AbilityName_Serenity:        db "Serenity@"
AbilityName_SlashCrits:      db "Keen Slash@"
AbilityName_SlushRush:       db "Slush Rush@"
AbilityName_Sniper:          db "Sniper@"
AbilityName_SnowCloak:       db "Snow Cloak@"
AbilityName_Stall:           db "Stall@"
AbilityName_StickyHold:      db "Sticky Hold@"
AbilityName_Stonebound:      db "Stonebound@"
AbilityName_Stormbound:      db "Stormbound@"
AbilityName_Sturdy:          db "Sturdy@"
AbilityName_SuctionCups:     db "Suction Cups@"
AbilityName_SuperLuck:       db "Super Luck@"
AbilityName_SureShock:       db "Sure Shock@"
AbilityName_SureStream:      db "Sure Stream@"
AbilityName_SwiftSwim:       db "Swift Swim@"
AbilityName_TrueBlizzard:    db "True Blizzard@"
AbilityName_TrueFlame:       db "True Flame@"
AbilityName_TrueHorn:        db "True Horn@"
AbilityName_TypeSync:        db "Type Sync@"
AbilityName_Ultimate:        db "Ultimate@"
AbilityName_Unaware:         db "Unaware@"
AbilityName_Unburden:        db "Unburden@"
AbilityName_Unshaken:        db "Unshaken@"

; ================
; = Descriptions =
; ================
; Up to 3 lines of 18 chars each (separated by <NEXT>).

AbilityDesc_None:
	db   "No special"
	feed "ability.@"

AbilityDesc_Guts:
	db   "Status boosts"
	feed "physical attacks"
	feed "by 50%.@"

AbilityDesc_Rivalry:
	db   "1.25x vs same"
	feed "gender; 0.75x vs"
	feed "opposite gender.@"

AbilityDesc_SandForce:
	db   "Sandstorm boosts"
	feed "non-STAB Rock,"
	feed "Ground, Steel 30%.@"

AbilityDesc_Technician:
	db   "Moves with 60 or"
	feed "less power get a"
	feed "50% boost.@"

AbilityDesc_SheerForce:
	db   "Removes secondary"
	feed "effects for 30%"
	feed "more damage.@"

AbilityDesc_Analytic:
	db   "Moving last in a"
	feed "turn boosts"
	feed "attacks by 30%.@"

AbilityDesc_Multiscale:
	db   "Halves damage"
	feed "taken when at"
	feed "full HP.@"

AbilityDesc_ThickFat:
	db   "Halves damage"
	feed "taken from Fire"
	feed "and Ice moves.@"

AbilityDesc_SolarPower:
	db   "Sun boosts Sp.Atk"
	feed "50%, but drains"
	feed "1/8 HP each turn.@"

AbilityDesc_IronArm:
	db   "Boosts Steel-type"
	feed "attacks by 50%.@"

AbilityDesc_ZenFocus:
	db   "Boosts Psychic-"
	feed "type attacks by"
	feed "50%.@"

AbilityDesc_RainSurge:
	db   "Rain boosts"
	feed "special attacks"
	feed "by 50%.@"

AbilityDesc_PillowFort:
	db   "Reduces physical"
	feed "damage taken by"
	feed "25%.@"

AbilityDesc_ChrysalisHide:
	db   "Halves damage"
	feed "taken from"
	feed "special attacks.@"

AbilityDesc_Sharpness:
	db   "Non-STAB slicing"
	feed "moves get a 50%"
	feed "damage boost.@"

AbilityDesc_Ballistics:
	db   "Non-STAB beam and"
	feed "blast moves get"
	feed "a 50% boost.@"

AbilityDesc_IronFist:
	db   "Non-STAB punching"
	feed "moves get a 20%"
	feed "damage boost.@"

AbilityDesc_StrongJaw:
	db   "Non-STAB biting"
	feed "moves get a 50%"
	feed "damage boost.@"

AbilityDesc_TintedLens:
	db   "Doubles damage of"
	feed "not-very-effective"
	feed "attacks.@"

AbilityDesc_SolidRock:
	db   "Super-effective"
	feed "hits deal neutral"
	feed "damage instead.@"

AbilityDesc_FurCoat:
	db   "Halves damage"
	feed "taken from"
	feed "physical attacks.@"

AbilityDesc_FlameWard:
	db   "Immune to Fire-"
	feed "type attacks.@"

AbilityDesc_Grounded:
	db   "Immune to"
	feed "Electric-type"
	feed "attacks.@"

AbilityDesc_Immunity:
	db   "Immune to Poison"
	feed "moves and poison"
	feed "status.@"

AbilityDesc_Levitate:
	db   "Immune to Ground-"
	feed "type moves and"
	feed "Spikes.@"

AbilityDesc_Waterproof:
	db   "Immune to Water-"
	feed "type attacks.@"

AbilityDesc_SpinGuard:
	db   "Entry: clears"
	feed "hazards on its"
	feed "own side.@"

AbilityDesc_Drizzle:
	db   "Entry: summons"
	feed "permanent rain.@"

AbilityDesc_Drought:
	db   "Entry: summons"
	feed "permanent sun.@"

AbilityDesc_SandStream:
	db   "Entry: summons"
	feed "permanent"
	feed "sandstorm.@"

AbilityDesc_SnowWarning:
	db   "Entry: summons"
	feed "permanent snow.@"

AbilityDesc_NaturalCure:
	db   "Entry: cures own"
	feed "status condition.@"

AbilityDesc_Seedfall:
	db   "Entry: plants"
	feed "Leech Seed on the"
	feed "foe.@"

AbilityDesc_DefenseMode:
	db   "Entry: raises"
	feed "Defense and"
	feed "Sp.Def by 2.@"

AbilityDesc_Scrappy:
	db   "Normal & Fighting"
	feed "hit Ghost; immune"
	feed "to Intimidate.@"

AbilityDesc_Intimidate:
	db   "Entry: lowers the"
	feed "foe's Attack by"
	feed "1 stage.@"

AbilityDesc_Menace:
	db   "Entry: lowers the"
	feed "foe's Attack and"
	feed "Speed by 1 stage.@"

AbilityDesc_StiflingAura:
	db   "Entry: lowers the"
	feed "foe's Speed by"
	feed "1 stage.@"

AbilityDesc_CleanSweep:
	db   "Entry: clears"
	feed "weather, screens,"
	feed "and hazards.@"

AbilityDesc_LightBarrier:
	db   "Entry: sets up"
	feed "Light Screen.@"

AbilityDesc_RockSnare:
	db   "Entry: sets up"
	feed "Stealth Rock.@"

AbilityDesc_Caltropper:
	db   "Entry: sets up a"
	feed "layer of Spikes.@"

AbilityDesc_VenomField:
	db   "Entry: sets up"
	feed "Toxic Spikes.@"

AbilityDesc_SilkSnare:
	db   "Entry: sets up"
	feed "Sticky Web.@"

AbilityDesc_ChronoShift:
	db   "Entry: sets up"
	feed "Trick Room.@"

AbilityDesc_Fortify:
	db   "Entry: uses"
	feed "Barrier to raise"
	feed "Defense by 2.@"

AbilityDesc_Imposter:
	db   "Entry: transforms"
	feed "into the opposing"
	feed "#MON.@"

AbilityDesc_ReflectBarrier:
	db   "Entry: sets up"
	feed "Reflect.@"

AbilityDesc_InfernalHowl:
	db   "Entry: lowers the"
	feed "foe's Sp.Atk by"
	feed "1 stage.@"

AbilityDesc_BattleStance:
	db   "Entry: raises"
	feed "Defense by 1"
	feed "stage.@"

AbilityDesc_BattleDrive:
	db   "Entry: raises"
	feed "Attack by 1 stage.@"

AbilityDesc_FadeIn:
	db   "Entry: raises"
	feed "evasion by 1"
	feed "stage.@"

AbilityDesc_Download:
	db   "Entry: raises Atk"
	feed "or Sp.Atk vs foe's"
	feed "weaker defense.@"

AbilityDesc_TrueSight:
	db   "Entry: identifies"
	feed "the foe with"
	feed "Foresight.@"

AbilityDesc_FogOfWar:
	db   "Entry: resets all"
	feed "stat changes with"
	feed "Haze.@"

AbilityDesc_ChaoticBoost:
	db   "Entry: raises a"
	feed "random stat by"
	feed "1 stage.@"

AbilityDesc_Sanctuary:
	db   "Entry: protects"
	feed "side with"
	feed "Safeguard.@"

AbilityDesc_Siegebreaker:
	db   "Entry: shatters"
	feed "the foe's"
	feed "screens.@"

AbilityDesc_Provocateur:
	db   "Entry: taunts the"
	feed "opposing #MON.@"

AbilityDesc_Disarm:
	db   "Entry: knocks off"
	feed "the foe's held"
	feed "item.@"

AbilityDesc_Allure:
	db   "Entry: infatuates"
	feed "an opposite-"
	feed "gender foe.@"

AbilityDesc_Recovery:
	db   "Restores 1/16 max"
	feed "HP at the end of"
	feed "each turn.@"

AbilityDesc_SpeedBoost:
	db   "Raises Speed by 1"
	feed "stage at the end"
	feed "of each turn.@"

AbilityDesc_Hydration:
	db   "Cures status at"
	feed "turn end while it"
	feed "is raining.@"

AbilityDesc_IceBody:
	db   "Restores 1/16 max"
	feed "HP at turn end"
	feed "during snow.@"

AbilityDesc_RainDish:
	db   "Restores 1/16 max"
	feed "HP at turn end"
	feed "during rain.@"

AbilityDesc_SandBody:
	db   "Restores 1/16 max"
	feed "HP at turn end in"
	feed "a sandstorm.@"

AbilityDesc_Tenacity:
	db   "1/3 chance to"
	feed "cure status at"
	feed "the end of turn.@"

AbilityDesc_Photosynthesis:
	db   "Restores 1/16 max"
	feed "HP at turn end"
	feed "during sun.@"

AbilityDesc_Harvest:
	db   "May regrow a used"
	feed "Berry at turn end"
	feed "(always in sun).@"

AbilityDesc_Moxie:
	db   "KO: raises Attack"
	feed "by 1 stage (up to"
	feed "+3).@"

AbilityDesc_Ignis:
	db   "KO: raises Sp.Atk"
	feed "by 1 stage (up to"
	feed "+3).@"

AbilityDesc_FlashStep:
	db   "KO: raises Speed"
	feed "by 1 stage (up to"
	feed "+3).@"

AbilityDesc_LifeDrain:
	db   "KO: restores 1/8"
	feed "of max HP.@"

AbilityDesc_Renewal:
	db   "KO: cures own"
	feed "status condition.@"

AbilityDesc_Bloodlust:
	db   "KO: raises Atk &"
	feed "Sp.Atk by 1 stage"
	feed "(up to +3).@"

AbilityDesc_ArenaTrap:
	db   "Traps grounded"
	feed "foes from fleeing"
	feed "or switching.@"

AbilityDesc_MagnetPull:
	db   "Traps Steel-type"
	feed "foes from fleeing"
	feed "or switching.@"

AbilityDesc_ShadowTag:
	db   "Prevents foes"
	feed "from fleeing or"
	feed "switching out.@"

AbilityDesc_Aftermath:
	db   "Damages a foe"
	feed "that KOs it with"
	feed "a contact move.@"

AbilityDesc_BadDreams:
	db   "Sleeping foes"
	feed "lose 1/8 max HP"
	feed "each turn.@"

AbilityDesc_Blessing:
	db   "Doubles the"
	feed "chance of move"
	feed "secondary effects.@"

AbilityDesc_Chlorophyll:
	db   "Doubles Speed"
	feed "while the sun is"
	feed "shining.@"

AbilityDesc_Combatant:
	db   "Punching and"
	feed "kicking moves"
	feed "never miss.@"

AbilityDesc_Contrary:
	db   "Reverses all stat"
	feed "stage changes.@"

AbilityDesc_CritGuard:
	db   "Protects against"
	feed "critical hits.@"

AbilityDesc_DrowsyAura:
	db   "Sleep-inducing"
	feed "moves never miss.@"

AbilityDesc_FeralMind:
	db   "Rampage moves do"
	feed "not cause"
	feed "confusion.@"

AbilityDesc_GaleWings:
	db   "Flying-type moves"
	feed "get +1 priority"
	feed "at full HP.@"

AbilityDesc_HazardGuard:
	db   "Unaffected by"
	feed "entry hazards.@"

AbilityDesc_HugePower:
	db   "Doubles Attack"
	feed "stat in battle.@"

AbilityDesc_Infiltrator:
	db   "Moves bypass"
	feed "Substitute,"
	feed "screens, and Mist.@"

AbilityDesc_IronWill:
	db   "Steel-type moves"
	feed "never miss.@"

AbilityDesc_KeenEye:
	db   "All moves gain"
	feed "1.3x accuracy.@"

AbilityDesc_Kindle:
	db   "Flamethrower"
	feed "always burns the"
	feed "target.@"

AbilityDesc_LeafBladeCrits:
	db   "Leaf Blade always"
	feed "lands a critical"
	feed "hit.@"

AbilityDesc_LeafGuard:
	db   "Prevents status"
	feed "conditions in"
	feed "sunlight.@"

AbilityDesc_MagicBounce:
	db   "Reflects status"
	feed "moves back at"
	feed "the user.@"

AbilityDesc_MagicGuard:
	db   "Takes damage only"
	feed "from direct"
	feed "attacks.@"

AbilityDesc_MoldBreaker:
	db   "Attacks ignore"
	feed "the target's"
	feed "defensive ability.@"

AbilityDesc_NeutralizingGas:
	db   "Suppresses the"
	feed "opposing #MON's"
	feed "ability.@"

AbilityDesc_NoGuard:
	db   "Moves never miss."
	feed "Always gets hit.@"

AbilityDesc_Oblivious:
	db   "Immune to Taunt,"
	feed "Attract, and"
	feed "Intimidate.@"

AbilityDesc_Overcoat:
	db   "Immune to powder"
	feed "moves and"
	feed "sandstorm damage.@"

AbilityDesc_Overdrive:
	db   "Hyper Beam and"
	feed "Giga Impact need"
	feed "no recharge.@"

AbilityDesc_PoisonHeal:
	db   "Heals HP instead"
	feed "of taking poison"
	feed "damage.@"

AbilityDesc_Prankster:
	db   "Status moves gain"
	feed "+1 priority.@"

AbilityDesc_PreemptIronHead:
	db   "Iron Head gains"
	feed "+2 priority.@"

AbilityDesc_PreemptZenHead:
	db   "Zen Headbutt"
	feed "gains +2 priority.@"

AbilityDesc_Pressure:
	db   "Foes spend 1"
	feed "extra PP when"
	feed "targeting it.@"

AbilityDesc_QuickDraw:
	db   "1/3 chance to"
	feed "move first each"
	feed "turn.@"

AbilityDesc_Regenerator:
	db   "Restores 1/3 max"
	feed "HP upon switching"
	feed "out.@"

AbilityDesc_Resilience:
	db   "Prevents foes"
	feed "from lowering"
	feed "stats.@"

AbilityDesc_RockHead:
	db   "Prevents recoil"
	feed "damage from"
	feed "moves.@"

AbilityDesc_RoughSkin:
	db   "Contact moves"
	feed "hurt the attacker"
	feed "for 1/8 max HP.@"

AbilityDesc_RunAway:
	db   "Can always flee"
	feed "or switch out of"
	feed "traps.@"

AbilityDesc_SandRush:
	db   "Doubles Speed"
	feed "during a"
	feed "sandstorm.@"

AbilityDesc_Serenity:
	db   "Immune to all"
	feed "status problems.@"

AbilityDesc_SlashCrits:
	db   "Slash always"
	feed "lands a critical"
	feed "hit.@"

AbilityDesc_SlushRush:
	db   "Doubles Speed"
	feed "during snow.@"

AbilityDesc_Sniper:
	db   "Critical hits"
	feed "deal 2.25x"
	feed "damage.@"

AbilityDesc_SnowCloak:
	db   "Raises evasion by"
	feed "1 stage once upon"
	feed "entering snow.@"

AbilityDesc_Stall:
	db   "Speed is reduced"
	feed "to 0 in battle.@"

AbilityDesc_StickyHold:
	db   "Held item cannot"
	feed "be removed by"
	feed "foes.@"

AbilityDesc_Stonebound:
	db   "Rock-type moves"
	feed "never miss.@"

AbilityDesc_Stormbound:
	db   "Electric-type"
	feed "moves never miss.@"

AbilityDesc_Sturdy:
	db   "Survives a KO hit"
	feed "with 1 HP when at"
	feed "full HP.@"

AbilityDesc_SuctionCups:
	db   "Cannot be forced"
	feed "to switch out by"
	feed "foes.@"

AbilityDesc_SuperLuck:
	db   "Raises critical-"
	feed "hit ratio by 1"
	feed "stage.@"

AbilityDesc_SureShock:
	db   "Thunderbolt"
	feed "always paralyzes"
	feed "the target.@"

AbilityDesc_SureStream:
	db   "Water-type moves"
	feed "never miss.@"

AbilityDesc_SwiftSwim:
	db   "Doubles Speed"
	feed "while it is"
	feed "raining.@"

AbilityDesc_TrueBlizzard:
	db   "Ice-type moves"
	feed "never miss.@"

AbilityDesc_TrueFlame:
	db   "Fire-type moves"
	feed "never miss.@"

AbilityDesc_TrueHorn:
	db   "Horn moves never"
	feed "miss.@"

AbilityDesc_TypeSync:
	db   "Boosts STAB from"
	feed "1.5x to 2x.@"

AbilityDesc_Ultimate:
	db   "Suppresses foes;"
	feed "immune to status,"
	feed "hazards & recoil.@"

AbilityDesc_Unaware:
	db   "Ignores the foe's"
	feed "stat changes in"
	feed "battle.@"

AbilityDesc_Unburden:
	db   "Doubles Speed"
	feed "when its held"
	feed "item is lost.@"

AbilityDesc_Unshaken:
	db   "Cannot be made to"
	feed "flinch.@"

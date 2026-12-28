Find_Command:
; Find the appropriate battle command based on the move effect.
; Based on code from engine/battle/ai/redundant.asm
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar

	ld hl, FarCommand_BattleCommands
	ld de, 3
	call IsInArray
	ret nc

	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

FarCommand_BattleCommands:
	dbw EFFECT_FALSE_SWIPE, 	BattleCommand_FalseSwipe
	dbw EFFECT_PAIN_SPLIT,      BattleCommand_PainSplit
	dbw EFFECT_DISABLE, 		BattleCommand_Disable
	dbw EFFECT_EXPLOSION,       BattleCommand_Selfdestruct
	dbw EFFECT_THIEF, 			BattleCommand_Thief
	dbw EFFECT_TOXIC_SPIKES,	BattleCommand_ToxicSpikes
	dbw EFFECT_THUNDER,			BattleCommand_ThunderAccuracy
	dbw EFFECT_SNOW,			BattleCommand_StartSnow
	dbw EFFECT_FORESIGHT,       BattleCommand_Foresight
	dbw EFFECT_SUCKER_PUNCH,    BattleCommand_SuckerPunch
	dbw EFFECT_AVALANCHE,       BattleCommand_Avalanche
	dbw EFFECT_RAIN_DANCE,      BattleCommand_StartRain
	dbw EFFECT_SUNNY_DAY,       BattleCommand_StartSun
	dbw EFFECT_SANDSTORM,       BattleCommand_StartSandstorm
	dbw EFFECT_BARRIER,         BattleCommand_Barrier
	dbw EFFECT_TRICK_ROOM,		BattleCommand_TrickRoom
	dbw EFFECT_TAUNT,           BattleCommand_Taunt
	dbw EFFECT_BRICK_BREAK,     BattleCommand_BreakScreens
	dbw EFFECT_SPLASH,          BattleCommand_Splash
	dbw EFFECT_LEECH_SEED,      BattleCommand_LeechSeed
	dbw EFFECT_TRICK,           BattleCommand_Trick
	dbw EFFECT_KNOCK_OFF,       BattleCommand_KnockOff
	dbw EFFECT_GROWTH,          BattleCommand_Growth
	dbw EFFECT_WORK_UP,         BattleCommand_WorkUp
	dbw EFFECT_HONE_CLAWS,       BattleCommand_HoneClaws
	dbw EFFECT_CURSE,           BattleCommand_Curse
	dbw EFFECT_PROTECT,         BattleCommand_Protect
	dbw EFFECT_BULK_UP,         BattleCommand_BulkUp
	dbw EFFECT_CALM_MIND,       BattleCommand_CalmMind
	dbw EFFECT_DRAGON_DANCE,    BattleCommand_DragonDance
	dbw EFFECT_CLOSE_COMBAT,    BattleCommand_CloseCombat
	dbw EFFECT_HEX,             BattleCommand_Hex
	dbw EFFECT_VENOSHOCK,       BattleCommand_Venoshock
	dbw EFFECT_FURY_DRIVE,      BattleCommand_FuryDrive
	dbw EFFECT_QUIVER_DANCE,    BattleCommand_QuiverDance
	dbw EFFECT_STEALTH_ROCK,    BattleCommand_StealthRock
	dbw EFFECT_DEFOG,           BattleCommand_Defog
	dbw EFFECT_SPIKES,          BattleCommand_Spikes
	dbw EFFECT_PERISH_SONG,     BattleCommand_PerishSong
	dbw EFFECT_ATTRACT,         BattleCommand_Attract
	dbw EFFECT_SAFEGUARD,       BattleCommand_Safeguard
	dbw EFFECT_ACROBATICS,      BattleCommand_Acrobatics
	dbw EFFECT_PURSUIT,         BattleCommand_Pursuit
	dbw EFFECT_RAPID_SPIN,      BattleCommand_ClearHazards
	dbw EFFECT_HIDDEN_POWER,    BattleCommand_HiddenPower
	dbw EFFECT_MIRROR_COAT,     BattleCommand_MirrorCoat
	dbw EFFECT_COUNTER,         BattleCommand_Counter
	dbw EFFECT_STICKY_WEB,      BattleCommand_StickyWeb
	dbw EFFECT_HURRICANE,       BattleCommand_HurricaneAccuracy
	dbw EFFECT_FACADE,          BattleCommand_Facade
	dbw EFFECT_ENCORE,          BattleCommand_Encore
	dbw EFFECT_SKETCH,          BattleCommand_Sketch
	dbw EFFECT_SLEEP_TALK,      BattleCommand_SleepTalk
	dbw EFFECT_DESTINY_BOND,    BattleCommand_DestinyBond
	dbw EFFECT_SPITE,           BattleCommand_Spite
	dbw EFFECT_HEAL_BELL,       BattleCommand_HealBell
	dbw EFFECT_TRANSFORM,       BattleCommand_Transform
	dbw EFFECT_SUBSTITUTE,      BattleCommand_Substitute
	dbw EFFECT_MIST,            BattleCommand_Mist
	dbw EFFECT_FOCUS_ENERGY,    BattleCommand_FocusEnergy
	dbw EFFECT_MYSTIC_DANCE,    BattleCommand_MysticDance
	dbw EFFECT_KINGS_SHIELD,    BattleCommand_KingsShield
	dbw EFFECT_SNORE,           BattleCommand_Snore
	dbw EFFECT_FAKE_OUT,        BattleCommand_FakeOut
	dbw EFFECT_BELLY_DRUM,      BattleCommand_BellyDrum
	dbw EFFECT_SUPERPOWER,      BattleCommand_Superpower
	dbw EFFECT_SELF_SPATK_DN_2_HIT, BattleCommand_SelfSpAtkDown2Hit
	dbw EFFECT_SELF_SPEED_DOWN_HIT, BattleCommand_SelfSpeedDownHit
	dbw EFFECT_MAGNITUDE,       BattleCommand_Magnitude
	dbw EFFECT_TICKLE,          BattleCommand_Tickle
	dbw EFFECT_AQUA_RING,       BattleCommand_AquaRing
	dbw EFFECT_PAY_DAY,         BattleCommand_PayDay
	db -1 ; end

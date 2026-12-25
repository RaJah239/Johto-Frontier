SECTION "Egg Moves", ROMX

; All instances of Charm, Steel Wing, Sweet Scent, and Lovely Kiss were
; removed from egg move lists in Crystal.
; Sweet Scent and Steel Wing were redundant since they're TMs, and
; Charm and Lovely Kiss were unobtainable.

; Staryu's egg moves were removed in Crystal, because Staryu is genderless
; and can only breed with Ditto.

; Each list is 16-bit move indexes (dw), ending with -1.

INCLUDE "data/pokemon/egg_move_pointers.asm"

GetEggMovesPointer::
; in: a = species ID; out: hl = its egg move list in this bank, found by
; the species' 16-bit index; preserves bc, de
; From other banks, call with newfarcall.
	push de
	push bc
	ld de, EggMovePointers
	ld bc, 2
	call GetSpeciesTableEntry
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop bc
	pop de
	ret

NoEggMoves:
	dw -1 ; end

QuilavaEggMoves:
TyphlosionEggMoves:
	dw EXTREMESPEED
	dw FIRE_SPIN
	dw FLARE_BLITZ
	dw PLAY_ROUGH
	dw PURSUIT
	dw THRASH
	dw -1 ; end

BulbasaurEggMoves:
	dw LIGHT_SCREEN
	dw SAFEGUARD
	dw -1 ; end

CharmanderEggMoves:
	dw ANCIENTPOWER
	dw ROCK_SLIDE
	dw BITE
	dw OUTRAGE
	dw DRAGON_PULSE
	dw -1 ; end

SquirtleEggMoves:
	dw MIRROR_COAT
	dw HAZE
	dw MIST
	dw CONFUSION
	dw FORESIGHT
	dw DRAGON_PULSE
	dw AQUA_JET
	dw -1 ; end

PidgeyEggMoves:
	dw PURSUIT
	dw FORESIGHT
	dw AIR_SLASH
	dw -1 ; end

ZubatEggMoves:
	dw QUICK_ATTACK
	dw PURSUIT
	dw GUST
	dw NASTY_PLOT
	dw HEX
	dw ZEN_HEADBUTT
	dw -1 ; end

PoliwagEggMoves:
	dw MIST
	dw SPLASH
	dw BUBBLEBEAM
	dw HAZE
	dw -1 ; end

AbraEggMoves:
	dw LIGHT_SCREEN
	dw ENCORE
	dw BARRIER
	dw NASTY_PLOT
	dw -1 ; end

MachopEggMoves:
	dw LIGHT_SCREEN
	dw BULK_UP
	dw ENCORE
	dw -1 ; end

GastlyEggMoves:
	dw HAZE
	dw WILL_O_WISP
	dw -1 ; end

HorseaEggMoves:
	dw AURORA_BEAM
	dw DISABLE
	dw SPLASH
	dw DRAGON_RAGE
	dw SIGNAL_BEAM
	dw -1 ; end

ChikoritaEggMoves:
	dw VINE_WHIP
	dw LEECH_SEED
	dw COUNTER
	dw ANCIENTPOWER
	dw SWORDS_DANCE
	dw -1 ; end

CyndaquilEggMoves:
	dw FURY_STRIKES
	dw QUICK_ATTACK
	dw THRASH
	dw FORESIGHT
	dw -1 ; end

TotodileEggMoves:
	dw CRUNCH
	dw THRASH
	dw HYDRO_PUMP
	dw ANCIENTPOWER
	dw ROCK_SLIDE
	dw AQUA_JET
	dw -1 ; end

MareepEggMoves:
	dw THUNDERBOLT
	dw BODY_SLAM
	dw SAFEGUARD
	dw SCREECH
	dw REFLECT
	dw DRAGON_PULSE
	dw -1 ; end

MurkrowEggMoves:
	dw DRILL_PECK
	dw QUICK_ATTACK
	dw WING_ATTACK
	dw HURRICANE
	dw -1 ; end

SwinubEggMoves:
	dw BITE
	dw BODY_SLAM
	dw ROCK_SLIDE
	dw ANCIENTPOWER
	dw -1 ; end

LarvitarEggMoves:
	dw PURSUIT
	dw STOMP
	dw OUTRAGE
	dw FOCUS_ENERGY
	dw ANCIENTPOWER
	dw IRON_BASH
	dw -1 ; end

DratiniEggMoves:
	dw LIGHT_SCREEN
	dw MIST
	dw HAZE
	dw SUPERSONIC
	dw DRAGON_PULSE
	dw AQUA_JET
	dw -1 ; end

TreeckoEggMoves:
	dw CRUNCH
	dw PURSUIT
	dw SCREECH
	dw AGILITY
	dw -1 ; end

TorchicEggMoves:
	dw COUNTER
	dw ROCK_SLIDE
	dw LOW_KICK
	dw FIRE_SPIN
	dw -1 ; end

MudkipEggMoves:
	dw MIRROR_COAT
	dw STOMP
	dw COUNTER
	dw HAZE
	dw DOUBLE_EDGE
	dw -1 ; end

RaltsEggMoves:
	dw DESTINY_BOND
	dw DISABLE
	dw MEAN_LOOK
	dw -1 ; end

RowletEggMoves:
	dw HAZE
	dw CONFUSE_RAY
	dw BATON_PASS
	dw DEFOG
	dw -1 ; end

LittenEggMoves:
	dw PURSUIT
	dw NIGHT_SLASH
	dw -1 ; end

PopplioEggMoves:
	dw CHARM
	dw AQUA_JET
	dw MIST
	dw -1 ; end

AronEggMoves:
	dw BODY_SLAM
	dw STOMP
	dw STEALTH_ROCK
	dw -1 ; end

DuskullEggMoves:
	dw DARK_PULSE
	dw HAZE
	dw -1 ; end

BagonEggMoves:
	dw HYDRO_PUMP
	dw THRASH
	dw DRAGON_RAGE
	dw DEFENSE_CURL
	dw FIRE_SPIN
	dw -1 ; end

BeldumEggMoves:
	dw -1 ; end

VulpixAEggMoves:
	dw -1 ; end

GrowlitheHEggMoves:
	dw THRASH
	dw -1 ; end

DiglettAEggMoves:
	dw THRASH
	dw -1 ; end

ElekidEggMoves:
	dw KARATE_CHOP
	dw BARRIER
	dw -1 ; end

MagbyEggMoves:
	dw KARATE_CHOP
	dw BARRIER
	dw SCREECH
	dw FOCUS_ENERGY
	dw -1 ; end

SmoochumEggMoves:
	dw ICY_WIND
	dw SING
	dw -1 ; end

ExeggcuteEggMoves:
	dw ANCIENTPOWER
	dw -1 ; end

NidoranFEggMoves:
	dw SUPERSONIC
	dw DISABLE
	dw FOCUS_ENERGY
	dw CHARM
	dw COUNTER
	dw -1 ; end

NidoranMEggMoves:
	dw SUPERSONIC
	dw DISABLE
	dw CONFUSION
	dw AMNESIA
	dw COUNTER
	dw -1 ; end

CleffaEggMoves:
	dw AMNESIA
	dw SPLASH
	dw SUBSTITUTE
	dw -1 ; end

PichuEggMoves:
	dw ENCORE
	dw FLAIL
	dw -1 ; end

GibleEggMoves:
	dw DOUBLE_EDGE
	dw BODY_SLAM
	dw METAL_CLAW
	dw OUTRAGE
	dw SAND_TOMB
	dw SCARY_FACE
	dw THRASH
	dw -1 ; end

SpearowEggMoves:
	dw FALSE_SWIPE
	dw SCARY_FACE
	dw QUICK_ATTACK
	dw HURRICANE
	dw -1 ; end

TangelaEggMoves:
	dw CONFUSION
	dw MEGA_DRAIN
	dw REFLECT
	dw AMNESIA
	dw -1 ; end

PonytaGEggMoves:
	dw DOUBLE_EDGE
	dw THRASH
	dw -1 ; end

SneaselHEggMoves:
	dw COUNTER
	dw NIGHT_SLASH
	dw -1 ; end

BudewEggMoves:
	dw GIGA_DRAIN
	dw SEED_BOMB
	dw RAZOR_LEAF
	dw SLEEP_POWDER
	dw SPIKES
	dw -1 ; end

DeinoEggMoves:
	dw ASTONISH
	dw DARK_PULSE
	dw EARTH_POWER
	dw SCREECH
	dw -1 ; end

DreepyEggMoves:
	dw CONFUSE_RAY
	dw DISABLE
	dw SUCKER_PUNCH
	dw -1 ; end

AxewEggMoves:
	dw COUNTER
	dw DRAGON_PULSE
	dw FOCUS_ENERGY
	dw HARDEN
	dw NIGHT_SLASH
	dw -1 ; end

LitwickEggMoves:
	dw ACID
	dw HAZE
	dw -1 ; end

NatuEggMoves:
	dw HAZE
	dw DRILL_PECK
	dw QUICK_ATTACK
	dw ZEN_HEADBUTT
	dw SUCKER_PUNCH
	dw -1 ; end

KarrablastEggMoves:
	dw COUNTER
	dw HORN_ATTACK
	dw KNOCK_OFF
	dw MEGAHORN
	dw PURSUIT
	dw SCREECH
	dw -1 ; end

ShelmetEggMoves:
	dw BATON_PASS
	dw DOUBLE_EDGE
	dw MUD_SLAP
	dw PURSUIT
	dw SPIKES
	dw -1 ; end

MunchlaxEggMoves:
	dw LICK
	dw COUNTER
	dw DOUBLE_EDGE
	dw ZEN_HEADBUTT
	dw SLACK_OFF
	dw -1 ; end

RioluEggMoves:
	dw AGILITY
	dw BITE
	dw CRUNCH
	dw HI_JUMP_KICK
	dw LOW_KICK
	dw -1 ; end

MareanieEggMoves:
	dw HAZE
	dw -1 ; end

SolosisEggMoves:
	dw ASTONISH
	dw CONFUSE_RAY
	dw NIGHT_SHADE
	dw -1 ; end

HappinyEggMoves:
	dw METRONOME
	dw HEAL_BELL
	dw SEISMIC_TOSS
	dw -1 ; end

HoppipEggMoves:
	dw CONFUSION
	dw GROWL
	dw ENCORE
	dw REFLECT
	dw AMNESIA
	dw -1 ; end

AzurillEggMoves:
	dw AMNESIA
	dw PERISH_SONG
	dw SUPERSONIC
	dw FORESIGHT
	dw BODY_SLAM
	dw ENCORE
	dw SING
	dw -1 ; end

LotadEggMoves:
	dw COUNTER
	dw FLAIL
	dw LEECH_SEED
	dw RAZOR_LEAF
	dw TICKLE
	dw WATER_GUN
	dw -1 ; end

HelioptileEggMoves:
	dw AGILITY
	dw GLARE
	dw -1 ; end

ElectrikeEggMoves:
	dw CRUNCH
	dw DISCHARGE
	dw FIRE_FANG
	dw ICE_FANG
	dw THUNDER_FANG
	dw -1 ; end

ShinxEggMoves:
	dw FIRE_FANG
	dw HOWL
	dw ICE_FANG
	dw NIGHT_SLASH
	dw QUICK_ATTACK
	dw THUNDER_FANG
	dw -1 ; end

SandileEggMoves:
	dw AQUA_TAIL
	dw COUNTER
	dw DOUBLE_EDGE
	dw FIRE_FANG
	dw FOCUS_ENERGY
	dw MEAN_LOOK
	dw PURSUIT
	dw ROCK_CLIMB
	dw THUNDER_FANG
	dw -1 ; end

SurskitEggMoves:
	dw AQUA_JET
	dw FORESIGHT
	dw HYDRO_PUMP
	dw MUD_SHOT
	dw PSYBEAM
	dw -1 ; end

CroagunkEggMoves:
	dw BULLET_PUNCH
	dw COUNTER
	dw FAKE_OUT
	dw MEDITATE
	dw -1 ; end

WailmerEggMoves:
	dw AQUA_RING
	dw BODY_SLAM
	dw DOUBLE_EDGE
	dw THRASH
	dw TICKLE
	dw AQUA_RING
	dw ZEN_HEADBUTT
	dw -1 ; end

TrapinchEggMoves:
	dw EARTH_POWER
	dw FLAIL
	dw FOCUS_ENERGY
	dw GUST
	dw MUD_SHOT
	dw QUICK_ATTACK
	dw -1 ; end

MakuhitaEggMoves:
	dw BULLET_PUNCH
	dw COUNTER
	dw FEINT_ATTACK
	dw FORESIGHT
	dw REVENGE
	dw -1 ; end

SkittyEggMoves:
	dw BATON_PASS
	dw FAKE_OUT
	dw MUD_BOMB
	dw PAY_DAY
	dw SUCKER_PUNCH
	dw TICKLE
	dw ZEN_HEADBUTT
	dw -1 ; end

BonslyEggMoves:
	dw HARDEN
	dw SAND_TOMB
	dw SELFDESTRUCT
	dw -1 ; end

ClauncherEggMoves:
	dw AQUA_JET
	dw FLASH_CANNON
	dw -1 ; end

CrabrawlerEggMoves:
	dw AMNESIA
	dw STONE_EDGE
	dw -1 ; end

TurtwigEggMoves:
	dw AMNESIA
	dw BODY_SLAM
	dw DOUBLE_EDGE
	dw EARTH_POWER
	dw GROWTH
	dw THRASH
	dw TICKLE
	dw -1 ; end

PiplupEggMoves:
	dw AGILITY
	dw AQUA_RING
	dw FLAIL
	dw HYDRO_PUMP
	dw SUPERSONIC
	dw -1 ; end

ChimcharEggMoves:
	dw BLAZE_KICK
	dw COUNTER
	dw FAKE_OUT
	dw FOCUS_ENERGY
	dw -1 ; end

WhismurEggMoves:
	dw HAMMER_ARM
	dw SMOKESCREEN
	dw -1 ; end

GoomyEggMoves:
	dw COUNTER
	dw OUTRAGE
	dw -1 ; end

AmauraEggMoves:
	dw BARRIER
	dw DISCHARGE
	dw HAZE
	dw MIRROR_COAT
	dw -1 ; end

PinsirEggMoves:
	dw FURY_STRIKES
	dw REVERSAL
	dw FALSE_SWIPE
	dw -1 ; end

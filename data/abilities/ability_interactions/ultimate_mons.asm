; List of all Pokemon with Ultimate (engine/abilities/ultimate.asm)

; =================================
; === Ability: Ultimate         ===
; =================================
; (engine/abilities/ultimate.asm)
;
; Effects:
; - Suppresses all opponent abilities while on the field (including Neutralizing Gas);
;   the user's own other abilities remain active.
; - Entry abilities of the opponent are queued once the Ultimate mon leaves or faints.
; - Blocks all status conditions (Burn, Paralysis, Poison/Toxic, Sleep, Frostbite),
;   including secondary effects, and its own Flame/Toxic Orb. Its own Rest still works.
; - Blocks confusion from the foe (including Swagger: the entire move fails with no
;   Attack boost); its own Outrage/Thrash/Petal Dance fatigue still confuses it.
; - Blocks flinch (moves and King's Rock), Attract, Taunt, Disable, and Encore.
; - Blocks foe stat reductions (self-inflicted drops like Close Combat still apply).
; - Blocks force switch-out (Roar, Whirlwind), Counter, Mirror Coat, Ghost Curse,
;   Leech Seed, Perish Song, Mean Look/Spider Web, and partial trapping (Wrap, etc.).
; - Blocks fixed, level, and HP-fraction damage (Seismic Toss, Night Shade, Super Fang,
;   Sonicboom, Dragon Rage).
; - Blocks Explosion and Selfdestruct from either side without fainting the user.
; - Blocks item theft/removal (Thief, Covet, Trick; Knock Off deals normal damage
;   without removing the item).
; - Ignores entry hazards (Spikes, Stealth Rock, Toxic Spikes, Sticky Web).
; - No sandstorm damage, no recoil from recoil moves (Struggle's still hurts) and no
;   Life Orb cost (docs/engine_audit.md N16). Rocky Helmet and Jump Kick's crash still
;   hurt it.
; - Shows the "Ultimate" popup whenever it suppresses an ability or blocks an effect.
; - Battle AI plays around blocked moves/immunities and leverages Ultimate's traits.
;
; Ultimate vs. Ultimate:
; - Neither side suppresses the other's abilities (both keep Ultimate and any other
;   abilities they have).
; - Both keep all Ultimate immunities and passive/recoil/hazard protections.
; - Explosion/Selfdestruct and Perish Song fail for both sides.
; - Standard direct attacks and self-buffs still work normally.

UltimatePokemon::
	dw AFLAG_Ultimate ; (the AI's cache: engine/battle/ai/ability_flags.asm)
	dw MEWTWO
	dw -1 ; end

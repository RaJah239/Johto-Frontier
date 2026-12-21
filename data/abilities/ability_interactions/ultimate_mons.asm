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
;   including secondary effects, Flame/Toxic Orb, and the user's own Rest.
; - Blocks confusion (including Swagger—entire move fails with no Attack boost—and
;   self-confusion from Outrage/Thrash/Petal Dance fatigue).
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
; - Full Magic Guard passive/recoil immunity (Sandstorm, residual damage, Rocky Helmet,
;   move recoil, Jump Kick crash, and Life Orb recoil).
; - Shows the "Ultimate" popup whenever it suppresses an ability or blocks an effect.
; - Battle AI plays around blocked moves/immunities and leverages Ultimate's traits.
;
; Ultimate vs. Ultimate:
; - Neither side suppresses the other's abilities (both keep Ultimate and any other
;   abilities they have).
; - Both keep all Ultimate immunities and passive/recoil/hazard protections.
; - Explosion/Selfdestruct and Perish Song fail for both sides.
; - Standard direct attacks and self-buffs still work normally.

UltimatePokemon:
	db MEWTWO
	db -1 ; end

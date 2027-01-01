; Mod icons (24x24, 9 tiles), one per mod (constants/mod_constants.asm), as
; pointed to by ModIcons (data/items/mod_icons.asm). Kept apart from the item
; icons so items can drop theirs without affecting mods.

SECTION "Mod Icons", ROMX

HealerCharmModIcon:: INCBIN "gfx/mods/healer_charm.2bpp.lz"
ShinyCharmModIcon::  INCBIN "gfx/mods/shiny_charm.2bpp.lz"
DexTrackerModIcon::  INCBIN "gfx/mods/dex_tracker.2bpp.lz"
AmbrosiaModIcon::    INCBIN "gfx/mods/ambrosia.2bpp.lz"
NomadSigilModIcon::  INCBIN "gfx/mods/nomad_sigil.2bpp.lz"
SmokeBallModIcon::   INCBIN "gfx/mods/smoke_ball.2bpp.lz"
PowerBeltModIcon::   INCBIN "gfx/mods/power_belt.2bpp.lz"
AnglerProModIcon::   INCBIN "gfx/mods/angler_pro.2bpp.lz"
PickupLootModIcon::  INCBIN "gfx/mods/pickup_loot.2bpp.lz"
DexLockModIcon::     INCBIN "gfx/mods/dex_lock.2bpp.lz"
TreeShakerModIcon::  INCBIN "gfx/mods/tree_shaker.2bpp.lz"
RockBreakerModIcon:: INCBIN "gfx/mods/rock_breaker.2bpp.lz"
AmuletCoinModIcon::  INCBIN "gfx/mods/amulet_coin.2bpp.lz"
FrenzyMuskModIcon::  INCBIN "gfx/mods/frenzy_musk.2bpp.lz"

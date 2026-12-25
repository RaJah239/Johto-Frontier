; EGG (-2) and the -1 list end read the entries above the table, which starts at index 0
INCBIN "gfx/pokemon/egg/front.gbcpal", middle_colors ; EGG
INCLUDE "gfx/pokemon/egg/shiny.pal"
; -1
	RGB 23, 23, 23
	RGB 17, 17, 17
	RGB 23, 23, 23
	RGB 17, 17, 17
PokemonPalettes:
; entries correspond to Pokémon species, two apiece

; Each front.gbcpal is generated from the corresponding .png, and
; only the middle two colors are included, not black or white.
; Shiny palettes are defined directly, not generated.

	; 2 middle palettes, front and shiny, with 2 colors each
	table_width PAL_COLOR_SIZE * 2 * 2, PokemonPalettes

; 000
	RGB 30, 22, 17
	RGB 16, 14, 19
; 000 shiny
	RGB 30, 22, 17
	RGB 16, 14, 19

INCBIN "gfx/pokemon/cyndaquil/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/cyndaquil/shiny.pal"
INCBIN "gfx/pokemon/quilava/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/quilava/shiny.pal"
INCBIN "gfx/pokemon/typhlosion/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/typhlosion/shiny.pal"
INCBIN "gfx/pokemon/typhlosion_h/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/typhlosion_h/shiny.pal"
INCBIN "gfx/pokemon/totodile/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/totodile/shiny.pal"
INCBIN "gfx/pokemon/croconaw/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/croconaw/shiny.pal"
INCBIN "gfx/pokemon/feraligatr/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/feraligatr/shiny.pal"
INCBIN "gfx/pokemon/chikorita/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/chikorita/shiny.pal"
INCBIN "gfx/pokemon/bayleef/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/bayleef/shiny.pal"
INCBIN "gfx/pokemon/meganium/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/meganium/shiny.pal"
INCBIN "gfx/pokemon/togepi/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/togepi/shiny.pal"
INCBIN "gfx/pokemon/togetic/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/togetic/shiny.pal"
INCBIN "gfx/pokemon/togekiss/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/togekiss/shiny.pal"
INCBIN "gfx/pokemon/pichu/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/pichu/shiny.pal"
INCBIN "gfx/pokemon/pikachu/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/pikachu/shiny.pal"
INCBIN "gfx/pokemon/raichu/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/raichu/shiny.pal"
INCBIN "gfx/pokemon/eevee/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/eevee/shiny.pal"
INCBIN "gfx/pokemon/espeon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/espeon/shiny.pal"
INCBIN "gfx/pokemon/flareon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/flareon/shiny.pal"
INCBIN "gfx/pokemon/glaceon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/glaceon/shiny.pal"
INCBIN "gfx/pokemon/jolteon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/jolteon/shiny.pal"
INCBIN "gfx/pokemon/leafeon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/leafeon/shiny.pal"
INCBIN "gfx/pokemon/sylveon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/sylveon/shiny.pal"
INCBIN "gfx/pokemon/umbreon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/umbreon/shiny.pal"
INCBIN "gfx/pokemon/vaporeon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/vaporeon/shiny.pal"
INCBIN "gfx/pokemon/ralts/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ralts/shiny.pal"
INCBIN "gfx/pokemon/kirlia/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/kirlia/shiny.pal"
INCBIN "gfx/pokemon/gardevoir/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/gardevoir/shiny.pal"
INCBIN "gfx/pokemon/gallade/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/gallade/shiny.pal"
INCBIN "gfx/pokemon/wurmple/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/wurmple/shiny.pal"
INCBIN "gfx/pokemon/silcoon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/silcoon/shiny.pal"
INCBIN "gfx/pokemon/beautifly/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/beautifly/shiny.pal"
INCBIN "gfx/pokemon/cascoon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/cascoon/shiny.pal"
INCBIN "gfx/pokemon/dustox/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/dustox/shiny.pal"
INCBIN "gfx/pokemon/buneary/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/buneary/shiny.pal"
INCBIN "gfx/pokemon/lopunny/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/lopunny/shiny.pal"
INCBIN "gfx/pokemon/joltik/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/joltik/shiny.pal"
INCBIN "gfx/pokemon/galvantula/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/galvantula/shiny.pal"
INCBIN "gfx/pokemon/helioptile/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/helioptile/shiny.pal"
INCBIN "gfx/pokemon/heliolisk/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/heliolisk/shiny.pal"
INCBIN "gfx/pokemon/pidgey/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/pidgey/shiny.pal"
INCBIN "gfx/pokemon/pidgeotto/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/pidgeotto/shiny.pal"
INCBIN "gfx/pokemon/pidgeot/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/pidgeot/shiny.pal"
INCBIN "gfx/pokemon/spinarak/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/spinarak/shiny.pal"
INCBIN "gfx/pokemon/ariados/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ariados/shiny.pal"
INCBIN "gfx/pokemon/hoothoot/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/hoothoot/shiny.pal"
INCBIN "gfx/pokemon/noctowl/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/noctowl/shiny.pal"
INCBIN "gfx/pokemon/zubat/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/zubat/shiny.pal"
INCBIN "gfx/pokemon/golbat/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/golbat/shiny.pal"
INCBIN "gfx/pokemon/crobat/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/crobat/shiny.pal"
INCBIN "gfx/pokemon/phanpy/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/phanpy/shiny.pal"
INCBIN "gfx/pokemon/donphan/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/donphan/shiny.pal"
INCBIN "gfx/pokemon/baltoy/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/baltoy/shiny.pal"
INCBIN "gfx/pokemon/claydol/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/claydol/shiny.pal"
INCBIN "gfx/pokemon/bronzor/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/bronzor/shiny.pal"
INCBIN "gfx/pokemon/bronzong/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/bronzong/shiny.pal"
INCBIN "gfx/pokemon/bellsprout/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/bellsprout/shiny.pal"
INCBIN "gfx/pokemon/weepinbell/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/weepinbell/shiny.pal"
INCBIN "gfx/pokemon/victreebel/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/victreebel/shiny.pal"
INCBIN "gfx/pokemon/mareep/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/mareep/shiny.pal"
INCBIN "gfx/pokemon/flaaffy/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/flaaffy/shiny.pal"
INCBIN "gfx/pokemon/ampharos/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ampharos/shiny.pal"
INCBIN "gfx/pokemon/electrike/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/electrike/shiny.pal"
INCBIN "gfx/pokemon/manectric/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/manectric/shiny.pal"
INCBIN "gfx/pokemon/shinx/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/shinx/shiny.pal"
INCBIN "gfx/pokemon/luxio/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/luxio/shiny.pal"
INCBIN "gfx/pokemon/luxray/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/luxray/shiny.pal"
INCBIN "gfx/pokemon/azurill/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/azurill/shiny.pal"
INCBIN "gfx/pokemon/marill/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/marill/shiny.pal"
INCBIN "gfx/pokemon/azumarill/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/azumarill/shiny.pal"
INCBIN "gfx/pokemon/poliwag/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/poliwag/shiny.pal"
INCBIN "gfx/pokemon/poliwhirl/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/poliwhirl/shiny.pal"
INCBIN "gfx/pokemon/poliwrath/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/poliwrath/shiny.pal"
INCBIN "gfx/pokemon/politoed/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/politoed/shiny.pal"
INCBIN "gfx/pokemon/lotad/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/lotad/shiny.pal"
INCBIN "gfx/pokemon/lombre/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/lombre/shiny.pal"
INCBIN "gfx/pokemon/ludicolo/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ludicolo/shiny.pal"
INCBIN "gfx/pokemon/drilbur/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/drilbur/shiny.pal"
INCBIN "gfx/pokemon/excadrill/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/excadrill/shiny.pal"
INCBIN "gfx/pokemon/sandile/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/sandile/shiny.pal"
INCBIN "gfx/pokemon/krokorok/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/krokorok/shiny.pal"
INCBIN "gfx/pokemon/krookodile/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/krookodile/shiny.pal"
INCBIN "gfx/pokemon/orthworm/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/orthworm/shiny.pal"
INCBIN "gfx/pokemon/teddiursa/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/teddiursa/shiny.pal"
INCBIN "gfx/pokemon/ursaring/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ursaring/shiny.pal"
INCBIN "gfx/pokemon/ursaluna/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ursaluna/shiny.pal"
INCBIN "gfx/pokemon/ursaluna_b/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ursaluna_b/shiny.pal"
INCBIN "gfx/pokemon/mawile/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/mawile/shiny.pal"
INCBIN "gfx/pokemon/solosis/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/solosis/shiny.pal"
INCBIN "gfx/pokemon/rhyhorn/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/rhyhorn/shiny.pal"
INCBIN "gfx/pokemon/rhydon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/rhydon/shiny.pal"
INCBIN "gfx/pokemon/rhyperior/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/rhyperior/shiny.pal"
INCBIN "gfx/pokemon/duosion/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/duosion/shiny.pal"
INCBIN "gfx/pokemon/reuniclus/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/reuniclus/shiny.pal"
INCBIN "gfx/pokemon/gastly/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/gastly/shiny.pal"
INCBIN "gfx/pokemon/haunter/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/haunter/shiny.pal"
INCBIN "gfx/pokemon/gengar/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/gengar/shiny.pal"
INCBIN "gfx/pokemon/smeargle/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/smeargle/shiny.pal"
INCBIN "gfx/pokemon/cottonee/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/cottonee/shiny.pal"
INCBIN "gfx/pokemon/whimsicott/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/whimsicott/shiny.pal"
INCBIN "gfx/pokemon/swablu/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/swablu/shiny.pal"
INCBIN "gfx/pokemon/altaria/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/altaria/shiny.pal"
INCBIN "gfx/pokemon/yanma/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/yanma/shiny.pal"
INCBIN "gfx/pokemon/yanmega/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/yanmega/shiny.pal"
INCBIN "gfx/pokemon/surskit/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/surskit/shiny.pal"
INCBIN "gfx/pokemon/masquerain/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/masquerain/shiny.pal"
INCBIN "gfx/pokemon/skorupi/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/skorupi/shiny.pal"
INCBIN "gfx/pokemon/drapion/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/drapion/shiny.pal"
INCBIN "gfx/pokemon/croagunk/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/croagunk/shiny.pal"
INCBIN "gfx/pokemon/toxicroak/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/toxicroak/shiny.pal"
INCBIN "gfx/pokemon/wooper/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/wooper/shiny.pal"
INCBIN "gfx/pokemon/quagsire/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/quagsire/shiny.pal"
INCBIN "gfx/pokemon/houndour/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/houndour/shiny.pal"
INCBIN "gfx/pokemon/houndoom/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/houndoom/shiny.pal"
INCBIN "gfx/pokemon/magikarp/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/magikarp/shiny.pal"
INCBIN "gfx/pokemon/gyarados/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/gyarados/shiny.pal"
INCBIN "gfx/pokemon/feebas/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/feebas/shiny.pal"
INCBIN "gfx/pokemon/milotic/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/milotic/shiny.pal"
INCBIN "gfx/pokemon/wailmer/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/wailmer/shiny.pal"
INCBIN "gfx/pokemon/wailord/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/wailord/shiny.pal"
INCBIN "gfx/pokemon/gligar/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/gligar/shiny.pal"
INCBIN "gfx/pokemon/gliscor/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/gliscor/shiny.pal"
INCBIN "gfx/pokemon/machop/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/machop/shiny.pal"
INCBIN "gfx/pokemon/machoke/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/machoke/shiny.pal"
INCBIN "gfx/pokemon/machamp/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/machamp/shiny.pal"
INCBIN "gfx/pokemon/makuhita/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/makuhita/shiny.pal"
INCBIN "gfx/pokemon/hariyama/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/hariyama/shiny.pal"
INCBIN "gfx/pokemon/gible/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/gible/shiny.pal"
INCBIN "gfx/pokemon/gabite/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/gabite/shiny.pal"
INCBIN "gfx/pokemon/garchomp/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/garchomp/shiny.pal"
INCBIN "gfx/pokemon/trapinch/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/trapinch/shiny.pal"
INCBIN "gfx/pokemon/vibrava/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/vibrava/shiny.pal"
INCBIN "gfx/pokemon/flygon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/flygon/shiny.pal"
INCBIN "gfx/pokemon/onix/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/onix/shiny.pal"
INCBIN "gfx/pokemon/steelix/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/steelix/shiny.pal"
INCBIN "gfx/pokemon/spearow/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/spearow/shiny.pal"
INCBIN "gfx/pokemon/fearow/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/fearow/shiny.pal"
INCBIN "gfx/pokemon/doduo/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/doduo/shiny.pal"
INCBIN "gfx/pokemon/dodrio/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/dodrio/shiny.pal"
INCBIN "gfx/pokemon/ponyta/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ponyta/shiny.pal"
INCBIN "gfx/pokemon/rapidash/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/rapidash/shiny.pal"
INCBIN "gfx/pokemon/ponyta_g/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ponyta_g/shiny.pal"
INCBIN "gfx/pokemon/rapidash_g/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/rapidash_g/shiny.pal"
INCBIN "gfx/pokemon/slowpoke/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/slowpoke/shiny.pal"
INCBIN "gfx/pokemon/slowbro/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/slowbro/shiny.pal"
INCBIN "gfx/pokemon/slowking/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/slowking/shiny.pal"
INCBIN "gfx/pokemon/slowpoke_g/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/slowpoke_g/shiny.pal"
INCBIN "gfx/pokemon/slowbro_g/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/slowbro_g/shiny.pal"
INCBIN "gfx/pokemon/slowking_g/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/slowking_g/shiny.pal"
INCBIN "gfx/pokemon/shroomish/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/shroomish/shiny.pal"
INCBIN "gfx/pokemon/breloom/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/breloom/shiny.pal"
INCBIN "gfx/pokemon/tangela/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/tangela/shiny.pal"
INCBIN "gfx/pokemon/tangrowth/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/tangrowth/shiny.pal"
INCBIN "gfx/pokemon/foongus/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/foongus/shiny.pal"
INCBIN "gfx/pokemon/amoonguss/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/amoonguss/shiny.pal"
INCBIN "gfx/pokemon/venipede/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/venipede/shiny.pal"
INCBIN "gfx/pokemon/whirlipede/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/whirlipede/shiny.pal"
INCBIN "gfx/pokemon/scolipede/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/scolipede/shiny.pal"
INCBIN "gfx/pokemon/larvesta/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/larvesta/shiny.pal"
INCBIN "gfx/pokemon/volcarona/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/volcarona/shiny.pal"
INCBIN "gfx/pokemon/scyther/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/scyther/shiny.pal"
INCBIN "gfx/pokemon/scizor/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/scizor/shiny.pal"
INCBIN "gfx/pokemon/kleavor/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/kleavor/shiny.pal"
INCBIN "gfx/pokemon/karrablast/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/karrablast/shiny.pal"
INCBIN "gfx/pokemon/escavalier/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/escavalier/shiny.pal"
INCBIN "gfx/pokemon/shelmet/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/shelmet/shiny.pal"
INCBIN "gfx/pokemon/accelgor/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/accelgor/shiny.pal"
INCBIN "gfx/pokemon/mankey/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/mankey/shiny.pal"
INCBIN "gfx/pokemon/primeape/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/primeape/shiny.pal"
INCBIN "gfx/pokemon/annihilape/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/annihilape/shiny.pal"
INCBIN "gfx/pokemon/ferroseed/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ferroseed/shiny.pal"
INCBIN "gfx/pokemon/ferrothorn/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ferrothorn/shiny.pal"
INCBIN "gfx/pokemon/heracross/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/heracross/shiny.pal"
INCBIN "gfx/pokemon/pinsir/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/pinsir/shiny.pal"
INCBIN "gfx/pokemon/budew/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/budew/shiny.pal"
INCBIN "gfx/pokemon/roselia/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/roselia/shiny.pal"
INCBIN "gfx/pokemon/roserade/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/roserade/shiny.pal"
INCBIN "gfx/pokemon/abra/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/abra/shiny.pal"
INCBIN "gfx/pokemon/kadabra/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/kadabra/shiny.pal"
INCBIN "gfx/pokemon/alakazam/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/alakazam/shiny.pal"
INCBIN "gfx/pokemon/meowth/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/meowth/shiny.pal"
INCBIN "gfx/pokemon/persian/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/persian/shiny.pal"
INCBIN "gfx/pokemon/skitty/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/skitty/shiny.pal"
INCBIN "gfx/pokemon/delcatty/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/delcatty/shiny.pal"
INCBIN "gfx/pokemon/snubbull/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/snubbull/shiny.pal"
INCBIN "gfx/pokemon/granbull/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/granbull/shiny.pal"
INCBIN "gfx/pokemon/drowzee/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/drowzee/shiny.pal"
INCBIN "gfx/pokemon/hypno/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/hypno/shiny.pal"
INCBIN "gfx/pokemon/mr_mime/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/mr_mime/shiny.pal"
INCBIN "gfx/pokemon/vulpix/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/vulpix/shiny.pal"
INCBIN "gfx/pokemon/ninetales/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ninetales/shiny.pal"
INCBIN "gfx/pokemon/vulpix_a/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/vulpix_a/shiny.pal"
INCBIN "gfx/pokemon/ninetales_a/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ninetales_a/shiny.pal"
INCBIN "gfx/pokemon/bulbasaur/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/bulbasaur/shiny.pal"
INCBIN "gfx/pokemon/ivysaur/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ivysaur/shiny.pal"
INCBIN "gfx/pokemon/venusaur/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/venusaur/shiny.pal"
INCBIN "gfx/pokemon/bonsly/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/bonsly/shiny.pal"
INCBIN "gfx/pokemon/sudowoodo/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/sudowoodo/shiny.pal"
INCBIN "gfx/pokemon/koffing/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/koffing/shiny.pal"
INCBIN "gfx/pokemon/weezing/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/weezing/shiny.pal"
INCBIN "gfx/pokemon/grimer/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/grimer/shiny.pal"
INCBIN "gfx/pokemon/muk/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/muk/shiny.pal"
INCBIN "gfx/pokemon/magby/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/magby/shiny.pal"
INCBIN "gfx/pokemon/magmar/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/magmar/shiny.pal"
INCBIN "gfx/pokemon/magmortar/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/magmortar/shiny.pal"
INCBIN "gfx/pokemon/sableye/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/sableye/shiny.pal"
INCBIN "gfx/pokemon/charmander/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/charmander/shiny.pal"
INCBIN "gfx/pokemon/charmeleon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/charmeleon/shiny.pal"
INCBIN "gfx/pokemon/charizard/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/charizard/shiny.pal"
INCBIN "gfx/pokemon/miltank/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/miltank/shiny.pal"
INCBIN "gfx/pokemon/tauros/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/tauros/shiny.pal"
INCBIN "gfx/pokemon/torchic/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/torchic/shiny.pal"
INCBIN "gfx/pokemon/combusken/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/combusken/shiny.pal"
INCBIN "gfx/pokemon/blaziken/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/blaziken/shiny.pal"
INCBIN "gfx/pokemon/lapras/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/lapras/shiny.pal"
INCBIN "gfx/pokemon/shellder/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/shellder/shiny.pal"
INCBIN "gfx/pokemon/cloyster/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/cloyster/shiny.pal"
INCBIN "gfx/pokemon/staryu/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/staryu/shiny.pal"
INCBIN "gfx/pokemon/starmie/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/starmie/shiny.pal"
INCBIN "gfx/pokemon/vikavolt/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/vikavolt/shiny.pal"
INCBIN "gfx/pokemon/elekid/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/elekid/shiny.pal"
INCBIN "gfx/pokemon/electabuzz/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/electabuzz/shiny.pal"
INCBIN "gfx/pokemon/electivire/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/electivire/shiny.pal"
INCBIN "gfx/pokemon/duskull/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/duskull/shiny.pal"
INCBIN "gfx/pokemon/dusclops/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/dusclops/shiny.pal"
INCBIN "gfx/pokemon/dusknoir/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/dusknoir/shiny.pal"
INCBIN "gfx/pokemon/magnemite/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/magnemite/shiny.pal"
INCBIN "gfx/pokemon/magneton/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/magneton/shiny.pal"
INCBIN "gfx/pokemon/magnezone/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/magnezone/shiny.pal"
INCBIN "gfx/pokemon/tynamo/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/tynamo/shiny.pal"
INCBIN "gfx/pokemon/eelektrik/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/eelektrik/shiny.pal"
INCBIN "gfx/pokemon/eelektross/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/eelektross/shiny.pal"
INCBIN "gfx/pokemon/shuckle/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/shuckle/shiny.pal"
INCBIN "gfx/pokemon/corsola/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/corsola/shiny.pal"
INCBIN "gfx/pokemon/chinchou/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/chinchou/shiny.pal"
INCBIN "gfx/pokemon/lanturn/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/lanturn/shiny.pal"
INCBIN "gfx/pokemon/tentacool/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/tentacool/shiny.pal"
INCBIN "gfx/pokemon/tentacruel/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/tentacruel/shiny.pal"
INCBIN "gfx/pokemon/mareanie/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/mareanie/shiny.pal"
INCBIN "gfx/pokemon/toxapex/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/toxapex/shiny.pal"
INCBIN "gfx/pokemon/horsea/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/horsea/shiny.pal"
INCBIN "gfx/pokemon/seadra/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/seadra/shiny.pal"
INCBIN "gfx/pokemon/kingdra/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/kingdra/shiny.pal"
INCBIN "gfx/pokemon/dhelmise/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/dhelmise/shiny.pal"
INCBIN "gfx/pokemon/dragalge/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/dragalge/shiny.pal"
INCBIN "gfx/pokemon/clauncher/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/clauncher/shiny.pal"
INCBIN "gfx/pokemon/clawitzer/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/clawitzer/shiny.pal"
INCBIN "gfx/pokemon/cleffa/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/cleffa/shiny.pal"
INCBIN "gfx/pokemon/clefairy/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/clefairy/shiny.pal"
INCBIN "gfx/pokemon/clefable/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/clefable/shiny.pal"
INCBIN "gfx/pokemon/solrock/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/solrock/shiny.pal"
INCBIN "gfx/pokemon/lunatone/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/lunatone/shiny.pal"
INCBIN "gfx/pokemon/roggenrola/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/roggenrola/shiny.pal"
INCBIN "gfx/pokemon/boldore/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/boldore/shiny.pal"
INCBIN "gfx/pokemon/gigalith/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/gigalith/shiny.pal"
INCBIN "gfx/pokemon/squirtle/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/squirtle/shiny.pal"
INCBIN "gfx/pokemon/wartortle/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/wartortle/shiny.pal"
INCBIN "gfx/pokemon/blastoise/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/blastoise/shiny.pal"
INCBIN "gfx/pokemon/murkrow/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/murkrow/shiny.pal"
INCBIN "gfx/pokemon/honchkrow/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/honchkrow/shiny.pal"
INCBIN "gfx/pokemon/natu/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/natu/shiny.pal"
INCBIN "gfx/pokemon/xatu/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/xatu/shiny.pal"
INCBIN "gfx/pokemon/mudkip/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/mudkip/shiny.pal"
INCBIN "gfx/pokemon/marshtomp/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/marshtomp/shiny.pal"
INCBIN "gfx/pokemon/swampert/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/swampert/shiny.pal"
INCBIN "gfx/pokemon/hoppip/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/hoppip/shiny.pal"
INCBIN "gfx/pokemon/skiploom/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/skiploom/shiny.pal"
INCBIN "gfx/pokemon/jumpluff/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/jumpluff/shiny.pal"
INCBIN "gfx/pokemon/snover/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/snover/shiny.pal"
INCBIN "gfx/pokemon/abomasnow/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/abomasnow/shiny.pal"
INCBIN "gfx/pokemon/treecko/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/treecko/shiny.pal"
INCBIN "gfx/pokemon/grovyle/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/grovyle/shiny.pal"
INCBIN "gfx/pokemon/sceptile/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/sceptile/shiny.pal"
INCBIN "gfx/pokemon/delibird/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/delibird/shiny.pal"
INCBIN "gfx/pokemon/smoochum/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/smoochum/shiny.pal"
INCBIN "gfx/pokemon/jynx/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/jynx/shiny.pal"
INCBIN "gfx/pokemon/snorunt/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/snorunt/shiny.pal"
INCBIN "gfx/pokemon/glalie/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/glalie/shiny.pal"
INCBIN "gfx/pokemon/froslass/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/froslass/shiny.pal"
INCBIN "gfx/pokemon/swinub/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/swinub/shiny.pal"
INCBIN "gfx/pokemon/piloswine/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/piloswine/shiny.pal"
INCBIN "gfx/pokemon/mamoswine/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/mamoswine/shiny.pal"
INCBIN "gfx/pokemon/sneasel/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/sneasel/shiny.pal"
INCBIN "gfx/pokemon/weavile/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/weavile/shiny.pal"
INCBIN "gfx/pokemon/sneasel_h/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/sneasel_h/shiny.pal"
INCBIN "gfx/pokemon/sneasler/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/sneasler/shiny.pal"
INCBIN "gfx/pokemon/crabrawler/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/crabrawler/shiny.pal"
INCBIN "gfx/pokemon/crabominable/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/crabominable/shiny.pal"
INCBIN "gfx/pokemon/dondozo/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/dondozo/shiny.pal"
INCBIN "gfx/pokemon/cyclizar/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/cyclizar/shiny.pal"
INCBIN "gfx/pokemon/skarmory/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/skarmory/shiny.pal"
INCBIN "gfx/pokemon/turtwig/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/turtwig/shiny.pal"
INCBIN "gfx/pokemon/grotle/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/grotle/shiny.pal"
INCBIN "gfx/pokemon/torterra/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/torterra/shiny.pal"
INCBIN "gfx/pokemon/chimchar/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/chimchar/shiny.pal"
INCBIN "gfx/pokemon/monferno/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/monferno/shiny.pal"
INCBIN "gfx/pokemon/infernape/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/infernape/shiny.pal"
INCBIN "gfx/pokemon/piplup/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/piplup/shiny.pal"
INCBIN "gfx/pokemon/prinplup/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/prinplup/shiny.pal"
INCBIN "gfx/pokemon/empoleon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/empoleon/shiny.pal"
INCBIN "gfx/pokemon/litwick/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/litwick/shiny.pal"
INCBIN "gfx/pokemon/lampent/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/lampent/shiny.pal"
INCBIN "gfx/pokemon/chandelure/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/chandelure/shiny.pal"
INCBIN "gfx/pokemon/mimikyu/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/mimikyu/shiny.pal"
INCBIN "gfx/pokemon/diglett_a/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/diglett_a/shiny.pal"
INCBIN "gfx/pokemon/dugtrio_a/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/dugtrio_a/shiny.pal"
INCBIN "gfx/pokemon/geodude_a/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/geodude_a/shiny.pal"
INCBIN "gfx/pokemon/graveler_a/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/graveler_a/shiny.pal"
INCBIN "gfx/pokemon/golem_a/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/golem_a/shiny.pal"
INCBIN "gfx/pokemon/voltorb_h/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/voltorb_h/shiny.pal"
INCBIN "gfx/pokemon/electrode_h/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/electrode_h/shiny.pal"
INCBIN "gfx/pokemon/growlithe_h/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/growlithe_h/shiny.pal"
INCBIN "gfx/pokemon/arcanine_h/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/arcanine_h/shiny.pal"
INCBIN "gfx/pokemon/exeggcute/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/exeggcute/shiny.pal"
INCBIN "gfx/pokemon/exeggutor/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/exeggutor/shiny.pal"
INCBIN "gfx/pokemon/nidoran_f/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/nidoran_f/shiny.pal"
INCBIN "gfx/pokemon/nidorina/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/nidorina/shiny.pal"
INCBIN "gfx/pokemon/nidoqueen/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/nidoqueen/shiny.pal"
INCBIN "gfx/pokemon/nidoran_m/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/nidoran_m/shiny.pal"
INCBIN "gfx/pokemon/nidorino/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/nidorino/shiny.pal"
INCBIN "gfx/pokemon/nidoking/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/nidoking/shiny.pal"
INCBIN "gfx/pokemon/riolu/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/riolu/shiny.pal"
INCBIN "gfx/pokemon/lucario/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/lucario/shiny.pal"
INCBIN "gfx/pokemon/aron/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/aron/shiny.pal"
INCBIN "gfx/pokemon/lairon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/lairon/shiny.pal"
INCBIN "gfx/pokemon/aggron/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/aggron/shiny.pal"
INCBIN "gfx/pokemon/aegislash/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/aegislash/shiny.pal"
INCBIN "gfx/pokemon/misdreavus/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/misdreavus/shiny.pal"
INCBIN "gfx/pokemon/mismagius/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/mismagius/shiny.pal"
INCBIN "gfx/pokemon/happiny/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/happiny/shiny.pal"
INCBIN "gfx/pokemon/chansey/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/chansey/shiny.pal"
INCBIN "gfx/pokemon/blissey/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/blissey/shiny.pal"
INCBIN "gfx/pokemon/rowlet/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/rowlet/shiny.pal"
INCBIN "gfx/pokemon/dartrix/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/dartrix/shiny.pal"
INCBIN "gfx/pokemon/decidueye/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/decidueye/shiny.pal"
INCBIN "gfx/pokemon/litten/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/litten/shiny.pal"
INCBIN "gfx/pokemon/torracat/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/torracat/shiny.pal"
INCBIN "gfx/pokemon/incineroar/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/incineroar/shiny.pal"
INCBIN "gfx/pokemon/popplio/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/popplio/shiny.pal"
INCBIN "gfx/pokemon/brionne/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/brionne/shiny.pal"
INCBIN "gfx/pokemon/primarina/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/primarina/shiny.pal"
INCBIN "gfx/pokemon/whismur/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/whismur/shiny.pal"
INCBIN "gfx/pokemon/loudred/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/loudred/shiny.pal"
INCBIN "gfx/pokemon/exploud/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/exploud/shiny.pal"
INCBIN "gfx/pokemon/munchlax/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/munchlax/shiny.pal"
INCBIN "gfx/pokemon/snorlax/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/snorlax/shiny.pal"
INCBIN "gfx/pokemon/axew/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/axew/shiny.pal"
INCBIN "gfx/pokemon/fraxure/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/fraxure/shiny.pal"
INCBIN "gfx/pokemon/haxorus/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/haxorus/shiny.pal"
INCBIN "gfx/pokemon/dratini/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/dratini/shiny.pal"
INCBIN "gfx/pokemon/dragonair/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/dragonair/shiny.pal"
INCBIN "gfx/pokemon/dragonite/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/dragonite/shiny.pal"
INCBIN "gfx/pokemon/larvitar/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/larvitar/shiny.pal"
INCBIN "gfx/pokemon/pupitar/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/pupitar/shiny.pal"
INCBIN "gfx/pokemon/tyranitar/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/tyranitar/shiny.pal"
INCBIN "gfx/pokemon/bagon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/bagon/shiny.pal"
INCBIN "gfx/pokemon/shelgon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/shelgon/shiny.pal"
INCBIN "gfx/pokemon/salamence/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/salamence/shiny.pal"
INCBIN "gfx/pokemon/beldum/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/beldum/shiny.pal"
INCBIN "gfx/pokemon/metang/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/metang/shiny.pal"
INCBIN "gfx/pokemon/metagross/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/metagross/shiny.pal"
INCBIN "gfx/pokemon/deino/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/deino/shiny.pal"
INCBIN "gfx/pokemon/zweilous/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/zweilous/shiny.pal"
INCBIN "gfx/pokemon/hydreigon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/hydreigon/shiny.pal"
INCBIN "gfx/pokemon/goomy/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/goomy/shiny.pal"
INCBIN "gfx/pokemon/sliggoo/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/sliggoo/shiny.pal"
INCBIN "gfx/pokemon/goodra/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/goodra/shiny.pal"
INCBIN "gfx/pokemon/dreepy/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/dreepy/shiny.pal"
INCBIN "gfx/pokemon/drakloak/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/drakloak/shiny.pal"
INCBIN "gfx/pokemon/dragapult/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/dragapult/shiny.pal"
INCBIN "gfx/pokemon/baxcalibur/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/baxcalibur/shiny.pal"
INCBIN "gfx/pokemon/porygon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/porygon/shiny.pal"
INCBIN "gfx/pokemon/porygon2/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/porygon2/shiny.pal"
INCBIN "gfx/pokemon/porygonz/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/porygonz/shiny.pal"
INCBIN "gfx/pokemon/omanyte/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/omanyte/shiny.pal"
INCBIN "gfx/pokemon/omastar/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/omastar/shiny.pal"
INCBIN "gfx/pokemon/lileep/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/lileep/shiny.pal"
INCBIN "gfx/pokemon/cradily/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/cradily/shiny.pal"
INCBIN "gfx/pokemon/amaura/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/amaura/shiny.pal"
INCBIN "gfx/pokemon/aurorus/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/aurorus/shiny.pal"
INCBIN "gfx/pokemon/aerodactyl/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/aerodactyl/shiny.pal"
INCBIN "gfx/pokemon/duraludon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/duraludon/shiny.pal"
INCBIN "gfx/pokemon/rotom/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/rotom/shiny.pal"
INCBIN "gfx/pokemon/absol/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/absol/shiny.pal"
INCBIN "gfx/pokemon/gholdengo/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/gholdengo/shiny.pal"
INCBIN "gfx/pokemon/volcanion/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/volcanion/shiny.pal"
INCBIN "gfx/pokemon/darkrai/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/darkrai/shiny.pal"
INCBIN "gfx/pokemon/melmetal/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/melmetal/shiny.pal"
INCBIN "gfx/pokemon/articuno/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/articuno/shiny.pal"
INCBIN "gfx/pokemon/zapdos/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/zapdos/shiny.pal"
INCBIN "gfx/pokemon/moltres/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/moltres/shiny.pal"
INCBIN "gfx/pokemon/lugia/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/lugia/shiny.pal"
INCBIN "gfx/pokemon/raikou/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/raikou/shiny.pal"
INCBIN "gfx/pokemon/entei/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/entei/shiny.pal"
INCBIN "gfx/pokemon/suicune/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/suicune/shiny.pal"
INCBIN "gfx/pokemon/ho_oh/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ho_oh/shiny.pal"
INCBIN "gfx/pokemon/latias/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/latias/shiny.pal"
INCBIN "gfx/pokemon/latios/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/latios/shiny.pal"
INCBIN "gfx/pokemon/kyogre/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/kyogre/shiny.pal"
INCBIN "gfx/pokemon/groudon/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/groudon/shiny.pal"
INCBIN "gfx/pokemon/rayquaza/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/rayquaza/shiny.pal"
INCBIN "gfx/pokemon/regirock/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/regirock/shiny.pal"
INCBIN "gfx/pokemon/regice/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/regice/shiny.pal"
INCBIN "gfx/pokemon/registeel/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/registeel/shiny.pal"
INCBIN "gfx/pokemon/regieleki/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/regieleki/shiny.pal"
INCBIN "gfx/pokemon/regidrago/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/regidrago/shiny.pal"
INCBIN "gfx/pokemon/regigigas/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/regigigas/shiny.pal"
INCLUDE "gfx/pokemon/unown/normal.pal" ; not front.gbcpal
INCLUDE "gfx/pokemon/unown/shiny.pal"
INCBIN "gfx/pokemon/nown/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/nown/shiny.pal"
INCBIN "gfx/pokemon/jirachi/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/jirachi/shiny.pal"
INCBIN "gfx/pokemon/celebi/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/celebi/shiny.pal"
INCBIN "gfx/pokemon/ditto/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/ditto/shiny.pal"
INCBIN "gfx/pokemon/mew/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/mew/shiny.pal"
INCBIN "gfx/pokemon/mewtwo/front.gbcpal", middle_colors
INCLUDE "gfx/pokemon/mewtwo/shiny.pal"
	assert_table_length NUM_POKEMON + 1

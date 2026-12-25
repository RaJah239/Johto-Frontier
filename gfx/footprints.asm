; Footprints are 2x2 tiles each, but are stored as a 16x64-tile image
; (32 rows of 8 footprints per row).
; That means there's a row of the top two tiles for eight footprints,
; then a row of the bottom two tiles for those eight footprints.
; EGG (-2), the -1 list end and index 0 read the entries above the table (see GetIndexedTableEntry)
 INCBIN "gfx/footprints/blank.1bpp" ; EGG
 INCBIN "gfx/footprints/blank.1bpp" ; -1
 INCBIN "gfx/footprints/blank.1bpp" ; 0
Footprints:
; Entries correspond to Pokémon species (16-bit indexes), 4 tiles apiece
	table_width LEN_1BPP_TILE * 4, Footprints

 INCBIN "gfx/footprints/cyndaquil.1bpp" ; CYNDAQUIL
 INCBIN "gfx/footprints/quilava.1bpp"
 INCBIN "gfx/footprints/typhlosion.1bpp"
 INCBIN "gfx/footprints/typhlosion_h.1bpp" ; TYPHLOSION_H
 INCBIN "gfx/footprints/totodile.1bpp" ; TOTODILE
 INCBIN "gfx/footprints/croconaw.1bpp" 
 INCBIN "gfx/footprints/feraligatr.1bpp"
 INCBIN "gfx/footprints/chikorita.1bpp" ; CHIKORITA
 INCBIN "gfx/footprints/bayleef.1bpp"
 INCBIN "gfx/footprints/meganium.1bpp"
 INCBIN "gfx/footprints/togepi.1bpp"
 INCBIN "gfx/footprints/togetic.1bpp"
 INCBIN "gfx/footprints/togekiss.1bpp"
 INCBIN "gfx/footprints/pichu.1bpp" ; PICHU
 INCBIN "gfx/footprints/pikachu.1bpp" 
 INCBIN "gfx/footprints/raichu.1bpp"
 INCBIN "gfx/footprints/eevee.1bpp"
 INCBIN "gfx/footprints/espeon.1bpp"
 INCBIN "gfx/footprints/flareon.1bpp"
 INCBIN "gfx/footprints/glaceon.1bpp" ; GLACEON
 INCBIN "gfx/footprints/jolteon.1bpp"
 INCBIN "gfx/footprints/leafeon.1bpp" ; LEAFEON
 INCBIN "gfx/footprints/sylveon.1bpp"
 INCBIN "gfx/footprints/umbreon.1bpp"
 INCBIN "gfx/footprints/vaporeon.1bpp"
 INCBIN "gfx/footprints/ralts.1bpp" ; RALTS
 INCBIN "gfx/footprints/kirlia.1bpp"
 INCBIN "gfx/footprints/gardevoir.1bpp"
 INCBIN "gfx/footprints/gallade.1bpp"
 INCBIN "gfx/footprints/wurmple.1bpp"
 INCBIN "gfx/footprints/blank.1bpp" ; SILCOON
 INCBIN "gfx/footprints/beautifly.1bpp"
 INCBIN "gfx/footprints/blank.1bpp" ; CASCOON
 INCBIN "gfx/footprints/dustox.1bpp"  
 INCBIN "gfx/footprints/buneary.1bpp"
 INCBIN "gfx/footprints/lopunny.1bpp"
 INCBIN "gfx/footprints/joltik.1bpp" 
 INCBIN "gfx/footprints/galvantula.1bpp"
 INCBIN "gfx/footprints/helioptile.1bpp" ; HELIOPTILE
 INCBIN "gfx/footprints/heliolisk.1bpp" ; HELIOLISK
 INCBIN "gfx/footprints/pidgey.1bpp" ; PIDGEY
 INCBIN "gfx/footprints/pidgeotto.1bpp"
 INCBIN "gfx/footprints/pidgeot.1bpp" 
 INCBIN "gfx/footprints/spinarak.1bpp"
 INCBIN "gfx/footprints/ariados.1bpp" 
 INCBIN "gfx/footprints/hoothoot.1bpp"
 INCBIN "gfx/footprints/noctowl.1bpp"
 INCBIN "gfx/footprints/zubat.1bpp" ; ZUBAT
 INCBIN "gfx/footprints/golbat.1bpp" 
 INCBIN "gfx/footprints/blank.1bpp" ; CROBAT
 INCBIN "gfx/footprints/phanpy.1bpp"  
 INCBIN "gfx/footprints/donphan.1bpp"  
 INCBIN "gfx/footprints/dot.1bpp" ; BALTOY
 INCBIN "gfx/footprints/claydol.1bpp"
 INCBIN "gfx/footprints/blank.1bpp" ; BRONZOR
 INCBIN "gfx/footprints/blank.1bpp" ; BRONZONG
 INCBIN "gfx/footprints/bellsprout.1bpp"
 INCBIN "gfx/footprints/blank.1bpp" ; WEEPINBELL
 INCBIN "gfx/footprints/blank.1bpp" ; VICTREEBEL
 INCBIN "gfx/footprints/mareep.1bpp" ; MAREEP
 INCBIN "gfx/footprints/flaaffy.1bpp"
 INCBIN "gfx/footprints/ampharos.1bpp"
 INCBIN "gfx/footprints/electrike.1bpp" ; ELECTRIKE
 INCBIN "gfx/footprints/manectric.1bpp" ; MANECTRIC
 INCBIN "gfx/footprints/shinx.1bpp" ; SHINX
 INCBIN "gfx/footprints/luxio.1bpp" ; LUXIO
 INCBIN "gfx/footprints/luxray.1bpp" ; LUXRAY
 INCBIN "gfx/footprints/azurill.1bpp" ; AZURILL
 INCBIN "gfx/footprints/marill.1bpp"
 INCBIN "gfx/footprints/azumarill.1bpp" 
 INCBIN "gfx/footprints/poliwag.1bpp" ; POLIWAG
 INCBIN "gfx/footprints/poliwhirl.1bpp" ; POLIWHIRL
 INCBIN "gfx/footprints/poliwrath.1bpp" ; POLIWRATH
 INCBIN "gfx/footprints/politoed.1bpp" ; POLITOED
 INCBIN "gfx/footprints/lotad.1bpp" ; LOTAD
 INCBIN "gfx/footprints/lombre.1bpp" ; LOMBRE
 INCBIN "gfx/footprints/ludicolo.1bpp" ; LUDICOLO
 INCBIN "gfx/footprints/drilbur.1bpp"
 INCBIN "gfx/footprints/excadrill.1bpp"
 INCBIN "gfx/footprints/sandile.1bpp" ; SANDILE
 INCBIN "gfx/footprints/krokorok.1bpp" ; KROKOROK
 INCBIN "gfx/footprints/krookodile.1bpp" ; KROOKODILE
 INCBIN "gfx/footprints/orthworm.1bpp" ; ORTHWORM
 INCBIN "gfx/footprints/teddiursa.1bpp"
 INCBIN "gfx/footprints/ursaring.1bpp" 
 INCBIN "gfx/footprints/ursaluna.1bpp" ; URSALUNA
 INCBIN "gfx/footprints/ursaluna.1bpp" ; URSALUNA_B
 INCBIN "gfx/footprints/mawile.1bpp" ; MAWILE
 INCBIN "gfx/footprints/solosis.1bpp" ; SOLOSIS
 INCBIN "gfx/footprints/rhyhorn.1bpp" ; RHYHORN
 INCBIN "gfx/footprints/rhydon.1bpp"
 INCBIN "gfx/footprints/rhyperior.1bpp" ; RHYPERIOR
 INCBIN "gfx/footprints/duosion.1bpp" ; DUOSION
 INCBIN "gfx/footprints/reuniclus.1bpp" ; REUNICLUS
 INCBIN "gfx/footprints/gastly.1bpp" ; GASTLY
 INCBIN "gfx/footprints/blank.1bpp" ; HAUNTER
 INCBIN "gfx/footprints/gengar.1bpp"
 INCBIN "gfx/footprints/smeargle.1bpp" 
 INCBIN "gfx/footprints/cottonee.1bpp" ; COTTONEE
 INCBIN "gfx/footprints/whimsicott.1bpp" ; WHIMSICOTT
 INCBIN "gfx/footprints/swablu.1bpp" 
 INCBIN "gfx/footprints/altaria.1bpp" 
 INCBIN "gfx/footprints/yanma.1bpp"  
 INCBIN "gfx/footprints/yanmega.1bpp"
 INCBIN "gfx/footprints/surskit.1bpp" ; SURSKIT
 INCBIN "gfx/footprints/masquerain.1bpp" ; MASQUERAIN
 INCBIN "gfx/footprints/skorupi_line.1bpp" 
 INCBIN "gfx/footprints/skorupi_line.1bpp" ; DRAPION
 INCBIN "gfx/footprints/croagunk.1bpp" ; CROAGUNK
 INCBIN "gfx/footprints/toxicroak.1bpp" ; TOXICROAK
 INCBIN "gfx/footprints/wooper.1bpp"  
 INCBIN "gfx/footprints/quagsire.1bpp"  
 INCBIN "gfx/footprints/houndour.1bpp"
 INCBIN "gfx/footprints/houndoom.1bpp"
 INCBIN "gfx/footprints/blank.1bpp" ; MAGIKARP
 INCBIN "gfx/footprints/blank.1bpp" ; GYARADOS
 INCBIN "gfx/footprints/blank.1bpp" ; FEEBAS
 INCBIN "gfx/footprints/blank.1bpp" ; MILOTIC
 INCBIN "gfx/footprints/wailmer.1bpp" ; WAILMER
 INCBIN "gfx/footprints/wailord.1bpp" ; WAILORD
 INCBIN "gfx/footprints/gligar.1bpp"  
 INCBIN "gfx/footprints/gliscor.1bpp"
 INCBIN "gfx/footprints/machop.1bpp" ; MACHOP
 INCBIN "gfx/footprints/machoke.1bpp" ; MACHOKE
 INCBIN "gfx/footprints/machamp.1bpp" ; MACHAMP
 INCBIN "gfx/footprints/makuhita.1bpp" ; MAKUHITA
 INCBIN "gfx/footprints/hariyama.1bpp" ; HARIYAMA
 INCBIN "gfx/footprints/gible.1bpp" ; GIBLE
 INCBIN "gfx/footprints/gabite.1bpp"
 INCBIN "gfx/footprints/garchomp.1bpp"
 INCBIN "gfx/footprints/trapinch.1bpp" ; TRAPINCH
 INCBIN "gfx/footprints/vibrava.1bpp" ; VIBRAVA
 INCBIN "gfx/footprints/flygon.1bpp" ; FLYGON
 INCBIN "gfx/footprints/blank.1bpp" ; ONIX
 INCBIN "gfx/footprints/blank.1bpp" ; STEELIX
 INCBIN "gfx/footprints/spearow.1bpp" ; SPEAROW
 INCBIN "gfx/footprints/fearow.1bpp" ; FEAROW
 INCBIN "gfx/footprints/doduo.1bpp"
 INCBIN "gfx/footprints/dodrio.1bpp"
 INCBIN "gfx/footprints/ponyta.1bpp"
 INCBIN "gfx/footprints/rapidash.1bpp"  
 INCBIN "gfx/footprints/ponyta_g.1bpp" ; PONYTA_G
 INCBIN "gfx/footprints/rapidash_g.1bpp" ; RAPIDASH_G
 INCBIN "gfx/footprints/slowpoke.1bpp"
 INCBIN "gfx/footprints/slowbro.1bpp" 
 INCBIN "gfx/footprints/slowking.1bpp" ; SLOWKING
 INCBIN "gfx/footprints/slowpoke_g.1bpp" ; SLOWPOKE_G
 INCBIN "gfx/footprints/slowbro_g.1bpp" ; SLOWBRO_G
 INCBIN "gfx/footprints/slowking_g.1bpp" ; SLOWKING_G
 INCBIN "gfx/footprints/shroomish.1bpp"
 INCBIN "gfx/footprints/breloom.1bpp" 
 INCBIN "gfx/footprints/tangela.1bpp" ; TANGELA
 INCBIN "gfx/footprints/tangrowth.1bpp" ; TANGROWTH
 INCBIN "gfx/footprints/foongus.1bpp" ; FOONGUS
 INCBIN "gfx/footprints/amoonguss.1bpp" ; AMOONGUSS
 INCBIN "gfx/footprints/venipede.1bpp"
 INCBIN "gfx/footprints/blank.1bpp" ; WHIRLIPEDE
 INCBIN "gfx/footprints/scolipede.1bpp"
 INCBIN "gfx/footprints/larvesta.1bpp" 
 INCBIN "gfx/footprints/blank.1bpp" ; VOLCARONA
 INCBIN "gfx/footprints/scyther.1bpp"
 INCBIN "gfx/footprints/scizor.1bpp"
 INCBIN "gfx/footprints/kleavor.1bpp" 
 INCBIN "gfx/footprints/karrablast.1bpp" ; KARRABLAST
 INCBIN "gfx/footprints/escavalier.1bpp" ; ESCAVALIER
 INCBIN "gfx/footprints/shelmet.1bpp" ; SHELMET
 INCBIN "gfx/footprints/accelgor.1bpp" ; ACCELGOR
 INCBIN "gfx/footprints/mankey.1bpp"
 INCBIN "gfx/footprints/primeape.1bpp"
 INCBIN "gfx/footprints/annihilape.1bpp"  
 INCBIN "gfx/footprints/blank.1bpp" ; FERROSEED
 INCBIN "gfx/footprints/ferrothorn.1bpp"
 INCBIN "gfx/footprints/heracross.1bpp" 
 INCBIN "gfx/footprints/pinsir.1bpp" ; PINSIR
 INCBIN "gfx/footprints/budew.1bpp" ; BUDEW
 INCBIN "gfx/footprints/roselia.1bpp" ; ROSELIA
 INCBIN "gfx/footprints/roserade.1bpp" ; ROSERADE
 INCBIN "gfx/footprints/abra.1bpp" ; ABRA
 INCBIN "gfx/footprints/kadabra.1bpp" ; KADABRA
 INCBIN "gfx/footprints/alakazam.1bpp" ; ALAKAZAM
 INCBIN "gfx/footprints/meowth.1bpp"
 INCBIN "gfx/footprints/persian.1bpp"
 INCBIN "gfx/footprints/skitty.1bpp" ; SKITTY
 INCBIN "gfx/footprints/delcatty.1bpp" ; DELCATTY
 INCBIN "gfx/footprints/snubbull.1bpp" 
 INCBIN "gfx/footprints/granbull.1bpp"
 INCBIN "gfx/footprints/drowzee.1bpp"  
 INCBIN "gfx/footprints/hypno.1bpp"
 INCBIN "gfx/footprints/mr_mime.1bpp" 
 INCBIN "gfx/footprints/vulpix.1bpp" ; VULPIX
 INCBIN "gfx/footprints/ninetales.1bpp" ; NINETALES
 INCBIN "gfx/footprints/vulpix_a.1bpp" ; VULPIX_A
 INCBIN "gfx/footprints/ninetales_a.1bpp" ; NINETALES_A
 INCBIN "gfx/footprints/bulbasaur.1bpp" ; BULBASAUR
 INCBIN "gfx/footprints/ivysaur.1bpp" ; IVYSAUR
 INCBIN "gfx/footprints/venusaur.1bpp" ; VENUSAUR
 INCBIN "gfx/footprints/bonsly.1bpp" ; BONSLY
 INCBIN "gfx/footprints/sudowoodo.1bpp"  
 INCBIN "gfx/footprints/blank.1bpp" ; KOFFING
 INCBIN "gfx/footprints/blank.1bpp" ; WEEZING
 INCBIN "gfx/footprints/blank.1bpp" ; GRIMER
 INCBIN "gfx/footprints/blank.1bpp" ; MUK
 INCBIN "gfx/footprints/magby.1bpp" ; MAGBY
 INCBIN "gfx/footprints/blank.1bpp" ; MAGMAR
 INCBIN "gfx/footprints/magmortar.1bpp" ; MAGMORTAR
 INCBIN "gfx/footprints/sableye.1bpp" ; SABLEYE
 INCBIN "gfx/footprints/charmander.1bpp" ; CHARMANDER
 INCBIN "gfx/footprints/charmeleon.1bpp"
 INCBIN "gfx/footprints/charizard.1bpp"
 INCBIN "gfx/footprints/miltank.1bpp"  
 INCBIN "gfx/footprints/tauros.1bpp" 
 INCBIN "gfx/footprints/torchic.1bpp" ; TORCHIC
 INCBIN "gfx/footprints/combusken.1bpp"
 INCBIN "gfx/footprints/blaziken.1bpp"
 INCBIN "gfx/footprints/blank.1bpp" ; LAPRAS
 INCBIN "gfx/footprints/shellder.1bpp" ; SHELLDER
 INCBIN "gfx/footprints/cloyster.1bpp" ; CLOYSTER
 INCBIN "gfx/footprints/dot.1bpp"  
 INCBIN "gfx/footprints/dot.1bpp" ; STARMIE
 INCBIN "gfx/footprints/vikavolt.1bpp" ; VIKAVOLT
 INCBIN "gfx/footprints/elekid.1bpp" ; ELEKID
 INCBIN "gfx/footprints/electabuzz.1bpp"
 INCBIN "gfx/footprints/electivire.1bpp" ; ELECTIVIRE
 INCBIN "gfx/footprints/duskull.1bpp" ; DUSKULL
 INCBIN "gfx/footprints/dusclops.1bpp" ; DUSCLOPS
 INCBIN "gfx/footprints/dusknoir.1bpp" ; DUSKNOIR
 INCBIN "gfx/footprints/magnemite.1bpp" ; MAGNEMITE
 INCBIN "gfx/footprints/magneton.1bpp" 
 INCBIN "gfx/footprints/magneton.1bpp" ; MAGNEZONE
 INCBIN "gfx/footprints/tynamo.1bpp" ; TYNAMO
 INCBIN "gfx/footprints/eelektrik.1bpp" ; EELEKTRIK
 INCBIN "gfx/footprints/eelektross.1bpp" ; EELEKTROSS
 INCBIN "gfx/footprints/shuckle.1bpp"
 INCBIN "gfx/footprints/corsola.1bpp"  
 INCBIN "gfx/footprints/blank.1bpp" ; CHINCHOU
 INCBIN "gfx/footprints/blank.1bpp" ; LANTURN
 INCBIN "gfx/footprints/blank.1bpp" ; TENTACOOL
 INCBIN "gfx/footprints/blank.1bpp" ; TENTACRUEL
 INCBIN "gfx/footprints/mareanie.1bpp" ; MAREANIE
 INCBIN "gfx/footprints/toxapex.1bpp" ; TOXAPEX
 INCBIN "gfx/footprints/horsea.1bpp" ; HORSEA
 INCBIN "gfx/footprints/blank.1bpp" ; SEADRA
 INCBIN "gfx/footprints/blank.1bpp" ; KINGDRA
 INCBIN "gfx/footprints/dhelmise.1bpp" ; DHELMISE
 INCBIN "gfx/footprints/dragalge.1bpp" ; DRAGALGE
 INCBIN "gfx/footprints/clauncher.1bpp" ; CLAUNCHER
 INCBIN "gfx/footprints/clawitzer.1bpp" ; CLAWITZER
 INCBIN "gfx/footprints/cleffa.1bpp" ; CLEFFA
 INCBIN "gfx/footprints/clefairy.1bpp" 
 INCBIN "gfx/footprints/clefable.1bpp"
 INCBIN "gfx/footprints/blank.1bpp" ; SOLROCK
 INCBIN "gfx/footprints/blank.1bpp" ; LUNATONE
 INCBIN "gfx/footprints/roggenrola.1bpp" ; ROGGENROLA
 INCBIN "gfx/footprints/boldore.1bpp" ; BOLDORE
 INCBIN "gfx/footprints/gigalith.1bpp" ; GIGALITH
 INCBIN "gfx/footprints/squirtle.1bpp" ; SQUIRTLE
 INCBIN "gfx/footprints/wartortle.1bpp"
 INCBIN "gfx/footprints/blastoise.1bpp"
 INCBIN "gfx/footprints/murkrow.1bpp" ; MURKROW
 INCBIN "gfx/footprints/honchkrow.1bpp" ; HONCHKROW
 INCBIN "gfx/footprints/natu.1bpp" ; NATU
 INCBIN "gfx/footprints/xatu.1bpp" ; XATU
 INCBIN "gfx/footprints/mudkip.1bpp" ; MUDKIP
 INCBIN "gfx/footprints/marshtomp.1bpp" ; MARSHTOMP
 INCBIN "gfx/footprints/swampert.1bpp" ; SWAMPERT
 INCBIN "gfx/footprints/hoppip.1bpp" ; HOPPIP
 INCBIN "gfx/footprints/skiploom.1bpp" ; SKIPLOOM
 INCBIN "gfx/footprints/jumpluff.1bpp" ; JUMPLUFF
 INCBIN "gfx/footprints/snover.1bpp"  
 INCBIN "gfx/footprints/abomasnow.1bpp"
 INCBIN "gfx/footprints/treecko.1bpp" ; TREECKO
 INCBIN "gfx/footprints/grovyle.1bpp" ; GROVYLE
 INCBIN "gfx/footprints/sceptile.1bpp" ; SCEPTILE
 INCBIN "gfx/footprints/delibird.1bpp"
 INCBIN "gfx/footprints/smoochum.1bpp" ; SMOOCHUM
 INCBIN "gfx/footprints/blank.1bpp" ; JYNX
 INCBIN "gfx/footprints/snorunt.1bpp"  
 INCBIN "gfx/footprints/blank.1bpp" ; GLALIE
 INCBIN "gfx/footprints/blank.1bpp" ; FROSLASS
 INCBIN "gfx/footprints/swinub.1bpp" ; SWINUB
 INCBIN "gfx/footprints/piloswine.1bpp"
 INCBIN "gfx/footprints/mamoswine.1bpp"
 INCBIN "gfx/footprints/sneasel.1bpp" 
 INCBIN "gfx/footprints/weavile.1bpp" 
 INCBIN "gfx/footprints/sneasel_h.1bpp" ; SNEASEL_H
 INCBIN "gfx/footprints/sneasler.1bpp"
 INCBIN "gfx/footprints/crabrawler.1bpp" ; CRABRAWLER
 INCBIN "gfx/footprints/crabominable.1bpp" ; CRABOMINABLE
 INCBIN "gfx/footprints/dondozo.1bpp" ; DONDOZO
 INCBIN "gfx/footprints/cyclizar.1bpp" ; CYCLIZAR
 INCBIN "gfx/footprints/skarmory.1bpp"
 INCBIN "gfx/footprints/turtwig.1bpp" ; TURTWIG
 INCBIN "gfx/footprints/grotle.1bpp" ; GROTLE
 INCBIN "gfx/footprints/torterra.1bpp"
 INCBIN "gfx/footprints/chimchar.1bpp" ; CHIMCHAR
 INCBIN "gfx/footprints/monferno.1bpp" ; MONFERNO
 INCBIN "gfx/footprints/infernape.1bpp" ; INFERNAPE
 INCBIN "gfx/footprints/piplup.1bpp" ; PIPLUP
 INCBIN "gfx/footprints/prinplup.1bpp" ; PRINPLUP
 INCBIN "gfx/footprints/empoleon.1bpp" ; EMPOLEON
 INCBIN "gfx/footprints/litwick.1bpp" ; LITWICK
 INCBIN "gfx/footprints/lampent.1bpp" ; LAMPENT
 INCBIN "gfx/footprints/blank.1bpp" ; CHANDELURE
 INCBIN "gfx/footprints/mimikyu.1bpp" ; MIMIKYU
 INCBIN "gfx/footprints/diglett_a.1bpp" ; DIGLETT_A
 INCBIN "gfx/footprints/dugtrio_a.1bpp" ; DUGTRIO_A
 INCBIN "gfx/footprints/geodude_a.1bpp" ; GEODUDE_A
 INCBIN "gfx/footprints/graveler_a.1bpp" ; GRAVELER_A
 INCBIN "gfx/footprints/golem_a.1bpp" ; GOLEM_A
 INCBIN "gfx/footprints/voltorb_h.1bpp" ; VOLTORB_H
 INCBIN "gfx/footprints/electrode_h.1bpp" ; ELECTRODE_H
 INCBIN "gfx/footprints/growlithe_h.1bpp" ; GROWLITHE_H
 INCBIN "gfx/footprints/arcanine_h.1bpp" ; ARCANINE_H
 INCBIN "gfx/footprints/exeggcute.1bpp" ; EXEGGCUTE
 INCBIN "gfx/footprints/exeggutor.1bpp" ; EXEGGUTOR
 INCBIN "gfx/footprints/nidoran_f.1bpp" ; NIDORAN_F
 INCBIN "gfx/footprints/nidorina.1bpp" ; NIDORINA
 INCBIN "gfx/footprints/nidoqueen.1bpp" ; NIDOQUEEN
 INCBIN "gfx/footprints/nidoran_m.1bpp" ; NIDORAN_M
 INCBIN "gfx/footprints/nidorino.1bpp" ; NIDORINO
 INCBIN "gfx/footprints/nidoking.1bpp" ; NIDOKING
 INCBIN "gfx/footprints/riolu.1bpp" ; RIOLU
 INCBIN "gfx/footprints/lucario.1bpp"
 INCBIN "gfx/footprints/aron.1bpp" ; ARON
 INCBIN "gfx/footprints/lairon.1bpp" ; LAIRON
 INCBIN "gfx/footprints/aggron.1bpp"
 INCBIN "gfx/footprints/blank.1bpp" ; AEGISLASH
 INCBIN "gfx/footprints/blank.1bpp" ; MISDREAVUS
 INCBIN "gfx/footprints/blank.1bpp" ; MISMAGIUS
 INCBIN "gfx/footprints/happiny.1bpp" ; HAPPINY
 INCBIN "gfx/footprints/chansey.1bpp"  
 INCBIN "gfx/footprints/blissey.1bpp" 
 INCBIN "gfx/footprints/rowlet.1bpp" ; ROWLET
 INCBIN "gfx/footprints/dartrix.1bpp" ; DARTRIX
 INCBIN "gfx/footprints/decidueye.1bpp" ; DECIDUEYE
 INCBIN "gfx/footprints/litten.1bpp" ; LITTEN
 INCBIN "gfx/footprints/torracat.1bpp" ; TORRACAT
 INCBIN "gfx/footprints/incineroar.1bpp" ; INCINEROAR
 INCBIN "gfx/footprints/popplio.1bpp" ; POPPLIO
 INCBIN "gfx/footprints/brionne.1bpp" ; BRIONNE
 INCBIN "gfx/footprints/primarina.1bpp" ; PRIMARINA
 INCBIN "gfx/footprints/whismur.1bpp" ; WHISMUR
 INCBIN "gfx/footprints/loudred.1bpp" ; LOUDRED
 INCBIN "gfx/footprints/exploud.1bpp" ; EXPLOUD
 INCBIN "gfx/footprints/munchlax.1bpp" ; MUNCHLAX
 INCBIN "gfx/footprints/snorlax.1bpp" 
 INCBIN "gfx/footprints/axew.1bpp" ; AXEW
 INCBIN "gfx/footprints/fraxure.1bpp" ; FRAXURE
 INCBIN "gfx/footprints/haxorus.1bpp"
 INCBIN "gfx/footprints/dratini.1bpp" ; DRATINI
 INCBIN "gfx/footprints/dragonair.1bpp" ; DRAGONAIR
 INCBIN "gfx/footprints/dragonite.1bpp" ; DRAGONITE
 INCBIN "gfx/footprints/larvitar.1bpp" ; LARVITAR
 INCBIN "gfx/footprints/pupitar.1bpp" ; PUPITAR
 INCBIN "gfx/footprints/tyranitar.1bpp"
 INCBIN "gfx/footprints/bagon.1bpp" ; BAGON
 INCBIN "gfx/footprints/shelgon.1bpp" ; SHELGON
 INCBIN "gfx/footprints/salamence.1bpp"
 INCBIN "gfx/footprints/beldum.1bpp" ; BELDUM
 INCBIN "gfx/footprints/metang.1bpp" ; METANG
 INCBIN "gfx/footprints/metagross.1bpp"
 INCBIN "gfx/footprints/deino.1bpp" ; DEINO
 INCBIN "gfx/footprints/zweilous.1bpp" ; ZWEILOUS
 INCBIN "gfx/footprints/hydreigon.1bpp" ; HYDREIGON
 INCBIN "gfx/footprints/goomy.1bpp" ; GOOMY
 INCBIN "gfx/footprints/sliggoo.1bpp" ; SLIGGOO
 INCBIN "gfx/footprints/goodra.1bpp" ; GOODRA
 INCBIN "gfx/footprints/dreepy.1bpp" ; DREEPY
 INCBIN "gfx/footprints/drakloak.1bpp" ; DRAKLOAK
 INCBIN "gfx/footprints/dragapult.1bpp" ; DRAGAPULT
 INCBIN "gfx/footprints/baxcalibur.1bpp" ; BAXCALIBUR
 INCBIN "gfx/footprints/porygon.1bpp" 
 INCBIN "gfx/footprints/porygon2.1bpp"
 INCBIN "gfx/footprints/porygonz.1bpp"
 INCBIN "gfx/footprints/omanyte.1bpp"
 INCBIN "gfx/footprints/omastar.1bpp"
 INCBIN "gfx/footprints/lileep.1bpp"
 INCBIN "gfx/footprints/cradily.1bpp"
 INCBIN "gfx/footprints/amaura.1bpp" ; AMAURA
 INCBIN "gfx/footprints/aurorus.1bpp" ; AURORUS
 INCBIN "gfx/footprints/aerodactyl.1bpp"
 INCBIN "gfx/footprints/duraludon.1bpp"
 INCBIN "gfx/footprints/blank.1bpp" ; ROTOM
 INCBIN "gfx/footprints/absol.1bpp" 
 INCBIN "gfx/footprints/gholdengo.1bpp"
 INCBIN "gfx/footprints/volcanion.1bpp" ; VOLCANION
 INCBIN "gfx/footprints/darkrai.1bpp"
 INCBIN "gfx/footprints/melmetal.1bpp" ; MELMETAL
 INCBIN "gfx/footprints/articuno.1bpp"
 INCBIN "gfx/footprints/zapdos.1bpp"  
 INCBIN "gfx/footprints/moltres.1bpp"
 INCBIN "gfx/footprints/lugia.1bpp"  
 INCBIN "gfx/footprints/raikou.1bpp" 
 INCBIN "gfx/footprints/entei.1bpp"
 INCBIN "gfx/footprints/suicune.1bpp"
 INCBIN "gfx/footprints/ho_oh.1bpp"  
 INCBIN "gfx/footprints/latias.1bpp" ; LATIAS
 INCBIN "gfx/footprints/latios.1bpp" ; LATIOS
 INCBIN "gfx/footprints/kyogre.1bpp" ; KYOGRE
 INCBIN "gfx/footprints/groudon.1bpp" ; GROUDON
 INCBIN "gfx/footprints/rayquaza.1bpp" ; RAYQUAZA
 INCBIN "gfx/footprints/regirock.1bpp" ; REGIROCK
 INCBIN "gfx/footprints/regice.1bpp" ; REGICE
 INCBIN "gfx/footprints/registeel.1bpp" ; REGISTEEL
 INCBIN "gfx/footprints/regieleki.1bpp" ; REGIELEKI
 INCBIN "gfx/footprints/regidrago.1bpp" ; REGIDRAGO
 INCBIN "gfx/footprints/regigigas.1bpp" ; REGIGIGAS
 INCBIN "gfx/footprints/blank.1bpp" ; UNOWN
 INCBIN "gfx/footprints/blank.1bpp" ; NOWN 
 INCBIN "gfx/footprints/jirachi.1bpp"
 INCBIN "gfx/footprints/celebi.1bpp"  
 INCBIN "gfx/footprints/blank.1bpp" ; DITTO
 INCBIN "gfx/footprints/mew.1bpp"  
 INCBIN "gfx/footprints/mewtwo.1bpp"
 	assert_table_length NUM_POKEMON

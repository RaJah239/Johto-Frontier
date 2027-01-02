roms := \
	johtofrontier.gbc \
	johtofrontier_debug.gbc

rom_obj := \
	audio.o \
	home.o \
	main.o \
	ram.o \
	data/text/common.o \
	data/maps/map_data.o \
	data/pokemon/dex_entries.o \
	data/pokemon/egg_moves.o \
	data/pokemon/evos_attacks.o \
	engine/movie/credits.o \
	engine/overworld/events.o \
	gfx/followers.o \
	gfx/icons.o \
	gfx/minis_icons.o \
	gfx/misc.o \
	gfx/pics.o \
	gfx/sprites.o \
	gfx/tilesets.o \

johtofrontier_obj       := $(rom_obj:.o=.o)
johtofrontier_debug_obj := $(rom_obj:.o=_debug.o)


### Build tools

ifeq (,$(shell which sha1sum))
SHA1 := shasum
else
SHA1 := sha1sum
endif

RGBDS ?=
RGBASM  ?= $(RGBDS)rgbasm
RGBFIX  ?= $(RGBDS)rgbfix
RGBGFX  ?= $(RGBDS)rgbgfx
RGBLINK ?= $(RGBDS)rgblink


### Build targets

.SUFFIXES:
.PHONY: all crystal clean tidy compare tools test test-battle test-regression test-tools
.SECONDEXPANSION:
.PRECIOUS:
.SECONDARY:

all: crystal
crystal:         johtofrontier.gbc
d:               johtofrontier_debug.gbc

clean: tidy
	find gfx \
	     \( -name "*.[12]bpp" \
	        -o -name "*.lz" \
	        -o -name "*.gbcpal" \) \
	     -delete
	find gfx/pokemon -mindepth 1 \
	     ! -path "gfx/pokemon/unown/*" \
	     \( -name "bitmask.asm" \
	        -o -name "frames.asm" \
	        -o -name "front.animated.tilemap" \
	        -o -name "front.dimensions" \) \
	     -delete

tidy:
	$(RM) $(roms) \
	      $(roms:.gbc=.sym) \
	      $(roms:.gbc=.map) \
	      $(johtofrontier_obj) \
	      $(johtofrontier_debug_obj) \
	      rgbdscheck.o
	$(MAKE) clean -C tools/

compare: $(roms)
	@$(SHA1) -c roms.sha1

tools:
	$(MAKE) -C tools/

TEST_PYTHON ?= .venv/bin/python
# pytest-xdist workers for make test (each file stays on one worker, so its
# module fixtures run once); TEST_JOBS=0 runs serially
TEST_JOBS ?= auto

test: johtofrontier.gbc johtofrontier_debug.gbc
	$(TEST_PYTHON) tests/emulator/probe.py
	$(TEST_PYTHON) -m pytest -q -n $(TEST_JOBS) --dist loadfile tests/emulator

# the battle engine's tests: run after battle engine edits instead of make test
# (loadgroup: each file on one worker, but test_battle.py spread over all of
# them; tests/emulator/conftest.py)
BATTLE_TESTS = test_engine_audit test_battle_fixes test_battle test_battle_audit test_hit_cues test_ultimate test_ai_budget

test-battle: johtofrontier.gbc
	$(TEST_PYTHON) tests/emulator/probe.py
	$(TEST_PYTHON) -m pytest -q -n $(TEST_JOBS) --dist loadgroup $(BATTLE_TESTS:%=tests/emulator/%.py)

test-regression: johtofrontier.gbc
	$(TEST_PYTHON) tests/emulator/probe.py
	$(TEST_PYTHON) -m pytest -q tests/emulator/test_save_reload.py tests/emulator/test_clock_separation.py tests/emulator/test_cooldowns.py tests/emulator/test_cooldown_events.py tests/emulator/test_regrow.py tests/emulator/test_battle.py tests/emulator/test_auto_wild.py tests/emulator/test_ow_turbo_a.py tests/emulator/test_battle_tint.py tests/emulator/test_party_icons.py tests/emulator/test_custom_teams.py tests/emulator/test_move_dex.py tests/emulator/test_dex_options.py tests/emulator/test_mods.py tests/emulator/test_debug_menu.py tests/emulator/test_shiny.py tests/emulator/test_hidden_power.py tests/emulator/test_dex_tracker.py tests/emulator/test_start_menu_daytime.py tests/emulator/test_follower_palette.py tests/emulator/test_caught_level.py tests/emulator/test_mystery_gift.py tests/emulator/test_fishing_item.py tests/emulator/test_wild_area_special_moves.py tests/emulator/test_hit_cues.py tests/emulator/test_ultimate.py tests/emulator/test_evo_spotlight.py

test-tools:
	$(TEST_PYTHON) tools/test_content_tools.py

.PHONY: benchmark
BENCHMARK_ARGS ?= --repeats 5
benchmark: johtofrontier.gbc
	$(TEST_PYTHON) tests/emulator/probe.py
	$(TEST_PYTHON) tools/benchmark.py $(BENCHMARK_ARGS)

.PHONY: benchmark-pc
benchmark-pc: johtofrontier.gbc
	$(TEST_PYTHON) tests/emulator/probe.py
	$(TEST_PYTHON) -m pytest -q tests/emulator/test_pc_box_switch.py
	$(TEST_PYTHON) tools/benchmark_pc.py $(BENCHMARK_ARGS)

.PHONY: benchmark-tileset
benchmark-tileset: johtofrontier.gbc
	$(TEST_PYTHON) tests/emulator/probe.py
	$(TEST_PYTHON) -m pytest -q tests/emulator/test_tileset_gfx.py
	$(TEST_PYTHON) tools/benchmark_tileset.py $(BENCHMARK_ARGS)

.PHONY: benchmark-step
benchmark-step: johtofrontier.gbc
	$(TEST_PYTHON) tests/emulator/probe.py
	$(TEST_PYTHON) -m pytest -q tests/emulator/test_map_streaming.py
	$(TEST_PYTHON) tools/benchmark_step.py $(BENCHMARK_ARGS)

all:
	tools/free_space.awk BANK=all johtofrontier.map

d:
	tools/free_space.awk BANK=all johtofrontier_debug.map

RGBASMFLAGS = -Q8 -P includes.asm -Weverything -Wnumeric-string=2 -Wtruncation=1
# Create a sym/map for debug purposes if `make` run with `DEBUG=1`
ifeq ($(DEBUG),1)
RGBASMFLAGS += -E
endif

$(johtofrontier_obj):         RGBASMFLAGS +=
$(johtofrontier_debug_obj):   RGBASMFLAGS += -D _DEBUG

rgbdscheck.o: rgbdscheck.asm
	$(RGBASM) -o $@ $<

# Build tools when building the rom.
# This has to happen before the rules are processed, since that's when scan_includes is run.
ifeq (,$(filter clean tidy tools,$(MAKECMDGOALS)))

$(info $(shell $(MAKE) -C tools))

PYTHON ?= python3
ABILITY_DATA_FILES := $(wildcard data/abilities/*/*_mons.asm)
constants/ability_constants.asm data/abilities/species_abilities.asm: tools/ability_table.py constants/pokemon_constants.asm $(ABILITY_DATA_FILES)
	$(PYTHON) tools/ability_table.py

# The dep rules have to be explicit or else missing files won't be reported.
# As a side effect, they're evaluated immediately instead of when the rule is invoked.
# It doesn't look like $(shell) can be deferred so there might not be a better way.
preinclude_deps := includes.asm $(shell tools/scan_includes includes.asm)
define DEP
$1: $2 $$(shell tools/scan_includes $2) $(preinclude_deps) | rgbdscheck.o
	$$(RGBASM) $$(RGBASMFLAGS) -o $$@ $$<
endef

# Dependencies for shared objects objects
$(foreach obj, $(johtofrontier_obj), $(eval $(call DEP,$(obj),$(obj:.o=.asm))))
$(foreach obj, $(johtofrontier_debug_obj), $(eval $(call DEP,$(obj),$(obj:_debug.o=.asm))))

# Dependencies for VC files that need to run scan_includes
%.constants.sym: %.constants.asm $(shell tools/scan_includes %.constants.asm) $(preinclude_deps) | rgbdscheck.o
	$(RGBASM) $(RGBASMFLAGS) $< > $@

endif


johtofrontier_opt         = -Cjv -t PM_CRYSTAL -i BYTE -n 0 -k 01 -l 0x33 -m 0x10 -r 5 -p 0
johtofrontier_debug_opt   = -Cjv -t PM_CRYSTAL -i BYTE -n 0 -k 01 -l 0x33 -m 0x10 -r 5 -p 0

%.gbc: $$(%_obj) layout.link
	$(RGBLINK) -n $*.sym -m $*.map -l layout.link -o $@ $(filter %.o,$^)
	$(RGBFIX) $($*_opt) $@


### LZ compression rules

%.lz: % tools/lzpcompress
	tools/lzpcompress $(LZFLAGS) -- $< $@


### Pokemon pic animation rules

gfx/pokemon/%/front.animated.2bpp: gfx/pokemon/%/front.2bpp gfx/pokemon/%/front.dimensions
	tools/pokemon_animation_graphics -o $@ $^
gfx/pokemon/%/front.animated.tilemap: gfx/pokemon/%/front.2bpp gfx/pokemon/%/front.dimensions
	tools/pokemon_animation_graphics -t $@ $^
gfx/pokemon/%/bitmask.asm: gfx/pokemon/%/front.animated.tilemap gfx/pokemon/%/front.dimensions
	tools/pokemon_animation -b $^ > $@
gfx/pokemon/%/frames.asm: gfx/pokemon/%/front.animated.tilemap gfx/pokemon/%/front.dimensions
	tools/pokemon_animation -f $^ > $@

### Follower sprite rules

# Compress each follower's sprite and mask together.
gfx/followers/%_masked.2bpp: gfx/followers/%.2bpp gfx/followers/%_mask.2bpp
	cat $^ > $@


### Misc file-specific graphics rules

gfx/stats/follower.2bpp: rgbgfx += -c embedded

gfx/pokemon/%/back.2bpp: rgbgfx += -Z -c embedded
gfx/pokemon/%/front.2bpp: rgbgfx += -c embedded

gfx/trainers/%.2bpp: rgbgfx += -Z -c embedded

gfx/pokemon/egg/unused_front.2bpp: rgbgfx += -Z

gfx/new_game/shrink1.2bpp: rgbgfx += -Z
gfx/new_game/shrink2.2bpp: rgbgfx += -Z

gfx/mail/dragonite.1bpp: tools/gfx += --remove-whitespace
gfx/mail/large_note.1bpp: tools/gfx += --remove-whitespace
gfx/mail/surf_mail_border.1bpp: tools/gfx += --remove-whitespace
gfx/mail/flower_mail_border.1bpp: tools/gfx += --remove-whitespace
gfx/mail/litebluemail_border.1bpp: tools/gfx += --remove-whitespace

gfx/evo/bubble.2bpp: tools/gfx += --trim-whitespace

gfx/pokedex/pokedex.2bpp: tools/gfx += --trim-whitespace
gfx/pokedex/question_mark.2bpp: rgbgfx += -Z
gfx/pokedex/slowpoke.2bpp: tools/gfx += --trim-whitespace

gfx/pokegear/pokegear.2bpp: rgbgfx += -x1
gfx/pokegear/pokegear_sprites.2bpp: tools/gfx += --trim-whitespace

gfx/title/crystal.2bpp: tools/gfx += --interleave --png=$<
gfx/title/logo.2bpp: rgbgfx += -x 4

gfx/trade/ball.2bpp: tools/gfx += --remove-whitespace
gfx/trade/game_boy.2bpp: tools/gfx += --remove-duplicates --preserve=0x23,0x27
gfx/trade/game_boy_cable.2bpp: gfx/trade/game_boy.2bpp gfx/trade/link_cable.2bpp ; cat $^ > $@

gfx/pc/obj.2bpp: gfx/pc/modes.2bpp gfx/pc/packs.2bpp ; cat $^ > $@

gfx/slots/slots_1.2bpp: tools/gfx += --trim-whitespace
gfx/slots/slots_2.2bpp: tools/gfx += --interleave --png=$<
gfx/slots/slots_3.2bpp: tools/gfx += --interleave --png=$< --remove-duplicates --keep-whitespace --remove-xflip

gfx/card_flip/card_flip_1.2bpp: tools/gfx += --trim-whitespace
gfx/card_flip/card_flip_2.2bpp: tools/gfx += --remove-whitespace

gfx/mystery_gift/mystery_gift.2bpp: tools/gfx += --trim-whitespace

gfx/battle_anims/angels.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/beam.2bpp: tools/gfx += --remove-xflip --remove-yflip --remove-whitespace
gfx/battle_anims/bubble.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/bubble_sour.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/charge.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/egg.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/explosion.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/glow.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/hearts.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/hit2.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/hit3.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/horn.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/lightning.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/noise.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/reflect.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/rings.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/rocks.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/safari_rocks.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/skyattack.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/smokepuff.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/stars.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/status.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/trickroom.2bpp: tools/gfx += --trim-whitespace

gfx/player/chris.2bpp: rgbgfx += -Z
gfx/player/chris_back.2bpp: rgbgfx += -Z
gfx/player/kris.2bpp: rgbgfx += -Z
gfx/player/kris_back.2bpp: rgbgfx += -Z

gfx/trainer_card/chris_card.2bpp: rgbgfx += -Z
gfx/trainer_card/kris_card.2bpp: rgbgfx += -Z
gfx/trainer_card/leaders.2bpp: tools/gfx += --trim-whitespace
gfx/trainer_card/stars.2bpp: rgbgfx += -c '\#ffffff,\#aaaaaa,\#555555,\#000000'

gfx/overworld/chris_fish.2bpp: tools/gfx += --trim-whitespace
gfx/overworld/kris_fish.2bpp: tools/gfx += --trim-whitespace

gfx/sprites/big_onix.2bpp: tools/gfx += --remove-whitespace --remove-xflip

gfx/battle/dude.2bpp: rgbgfx += -Z

# Preserve each stat icon's fill color index in their shared palette.
gfx/battle/move_stat_badges.2bpp: rgbgfx += -c embedded

gfx/battle/vs.2bpp: rgbgfx += -c '\#ffffff,\#aaaaaa,\#555555,\#000000'
gfx/battle/vs.2bpp: tools/gfx += --interleave --png=$<

gfx/type_chart/bg.2bpp: tools/gfx += --remove-duplicates --remove-xflip --remove-yflip
gfx/type_chart/bg0.2bpp: gfx/type_chart/bg.2bpp.vram1p gfx/type_chart/bg.2bpp.vram0p ; cat $^ > $@
gfx/type_chart/ob.2bpp: tools/gfx += --interleave --png=$<

### Catch-all graphics rules

%.2bpp: %.png
	$(RGBGFX) $(rgbgfx) -o $@ $<
	$(if $(tools/gfx),\
		tools/gfx $(tools/gfx) -o $@ $@)

%.1bpp: %.png
	$(RGBGFX) $(rgbgfx) -d1 -o $@ $<
	$(if $(tools/gfx),\
		tools/gfx $(tools/gfx) -d1 -o $@ $@)

%.gbcpal: %.png
	$(RGBGFX) -c embedded -p $@ $<

%.2bpp.vram0p: %.2bpp
	tools/sub_2bpp.sh $< 127 > $@

%.2bpp.vram1p: %.2bpp
	tools/sub_2bpp.sh $< 127 128 > $@

%.2bpp.vram2p: %.2bpp
	tools/sub_2bpp.sh $< 255 128 > $@

%.dimensions: %.png
	tools/png_dimensions $< $@

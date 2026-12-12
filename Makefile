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

# The normal builds use dynamic species handles (DYNAMIC_SPECIES) and live move
# handles (DYNAMIC_MOVES).
johtofrontier_obj       := $(rom_obj:.o=.o)
johtofrontier_debug_obj := $(rom_obj:.o=_debug.o)
# Test-only builds: the dynamic build with synthetic species words 254..260
# (SPECIES_FIXTURES), and the former static-ID build, kept as a behaviour
# baseline. Neither is a product.
johtofrontier_fixtures_obj := $(rom_obj:.o=_fixtures.o)
johtofrontier_static_obj   := $(rom_obj:.o=_static.o)
# Fixtures plus live move handles: the extended-move test build (synthetic words
# 254..260 for species and moves). Never shipped.
johtofrontier_movedev_obj  := $(rom_obj:.o=_movedev.o)
# The approved pre-activation production (dynamic species, static move bytes), kept as
# the static-move baseline for comparison. Never shipped.
johtofrontier_staticmoves_obj := $(rom_obj:.o=_staticmoves.o)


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
.PHONY: all crystal clean tidy compare tools test test-regression test-tools
.SECONDEXPANSION:
.PRECIOUS:
.SECONDARY:

all: crystal
crystal:         johtofrontier.gbc
d:               johtofrontier_debug.gbc
fixtures:        johtofrontier_fixtures.gbc
static:          johtofrontier_static.gbc
movedev:         johtofrontier_movedev.gbc
staticmoves:     johtofrontier_staticmoves.gbc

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
	      $(johtofrontier_fixtures_obj) $(johtofrontier_static_obj) $(johtofrontier_movedev_obj) $(johtofrontier_staticmoves_obj) \
	      johtofrontier_movedev.gbc johtofrontier_movedev.sym johtofrontier_movedev.map \
	      johtofrontier_staticmoves.gbc johtofrontier_staticmoves.sym johtofrontier_staticmoves.map \
	      johtofrontier_fixtures.gbc johtofrontier_fixtures.sym johtofrontier_fixtures.map \
	      johtofrontier_static.gbc johtofrontier_static.sym johtofrontier_static.map \
	      tests/storage/ram.o tests/storage/driver.o \
	      tests/storage/base_data.o \
	      tests/storage/storage.gbc tests/storage/storage.sym tests/storage/storage.map \
	      rgbdscheck.o
	$(RM) -r .build-flags
	$(MAKE) clean -C tools/

compare: $(roms)
	@$(SHA1) -c roms.sha1

tools:
	$(MAKE) -C tools/

TEST_PYTHON ?= .venv/bin/python

# Standalone disposable cartridge: no legacy code or SRAM object is linked.
.PHONY: storage-test
storage-test: johtofrontier.gbc tests/storage/storage.gbc
	$(TEST_PYTHON) -m pytest -q tests/emulator/test_storage_images.py

tests/storage/ram.o: ram/storage_test.asm ram/storage_images.asm ram/wram.asm ram/vram.asm ram/hram.asm
	$(RGBASM) $(RGBASMFLAGS) -o $@ $<

tests/storage/ram.o tests/storage/driver.o tests/storage/base_data.o: $$(preinclude_deps) | rgbdscheck.o

tests/storage/driver.o: tests/storage/driver.asm $$(shell tools/scan_includes tests/storage/driver.asm)
	$(RGBASM) $(RGBASMFLAGS) -o $@ $<

tests/storage/base_data.o: tests/storage/base_data.asm $$(shell tools/scan_includes tests/storage/base_data.asm)
	$(RGBASM) $(RGBASMFLAGS) -o $@ $<

tests/storage/storage.gbc: tests/storage/ram.o tests/storage/driver.o tests/storage/base_data.o tests/storage/layout.link
	$(RGBLINK) -n $(@:.gbc=.sym) -m $(@:.gbc=.map) -l tests/storage/layout.link -o $@ tests/storage/ram.o tests/storage/driver.o tests/storage/base_data.o
	$(RGBFIX) -Cjv -t JF_STORAGE_TEST -m 0x10 -r 3 -p 0 $@

# Isolated Candidate D (S2b+) experimental storage prototype cartridge.
.PHONY: storage-s3-test
storage-s3-test: tests/storage/storage_v2.gbc tests/storage/storage_v2_game.gbc
	$(TEST_PYTHON) -m pytest -q tests/emulator/test_s3_core_overlay.py tests/emulator/test_s3_game_owner.py tests/emulator/test_s3_tf_overlay.py tests/emulator/test_s3_reward_recovery.py tests/emulator/test_s3_factory_owner.py tests/emulator/test_s3_palette_owner.py tests/emulator/test_s3_scoped_core.py tests/emulator/test_s3_hall_owner.py tests/emulator/test_s3_core_extras.py tests/emulator/test_s3_options_integrity.py tests/emulator/test_s3_header_integrity.py tests/emulator/test_s3_options_owner.py

tests/storage/driver_v2_game.o: tests/storage/driver_v2_game.asm $$(shell tools/scan_includes tests/storage/driver_v2_game.asm) $$(preinclude_deps) | rgbdscheck.o
	$(RGBASM) $(RGBASMFLAGS) -o $@ $<

tests/storage/storage_v2_game.gbc: tests/storage/ram_v2.o tests/storage/driver_v2_game.o tests/storage/base_data.o
	$(RGBLINK) -n tests/storage/storage_v2_game.sym -m tests/storage/storage_v2_game.map -l tests/storage/layout.link -o $@ $^
	$(RGBFIX) -Cjv -t JF_STORAGE_V2 -m 0x10 -r 3 -p 0 $@

.PHONY: storage-v2-test
storage-v2-test: tests/storage/storage.gbc tests/storage/storage_v2.gbc
	$(TEST_PYTHON) -m pytest -q tests/emulator/test_s2a_packed45.py tests/emulator/test_s2b_layout_pools.py tests/emulator/test_s2c_alloc_cow.py tests/emulator/test_s2c_r_verify.py tests/emulator/test_s2d_18box_pc.py tests/emulator/test_s2e_domains_2pc.py tests/emulator/test_s2e_r_verify.py tests/emulator/test_s2f_pool_crc_parity.py tests/emulator/test_s2f_r_verify.py tests/emulator/test_s2fr_review_added_record.py tests/emulator/test_s2g_crc32.py tests/emulator/test_s2g_body.py

tests/storage/ram_v2.o: tests/storage/ram_v2.asm ram/storage_v2_layout.asm ram/wram.asm ram/vram.asm ram/hram.asm $$(preinclude_deps) | rgbdscheck.o
	$(RGBASM) $(RGBASMFLAGS) -o $@ $<

tests/storage/driver_v2.o: tests/storage/driver_v2.asm $$(shell tools/scan_includes tests/storage/driver_v2.asm) $$(preinclude_deps) | rgbdscheck.o
	$(RGBASM) $(RGBASMFLAGS) -o $@ $<

tests/storage/storage_v2.gbc: tests/storage/ram_v2.o tests/storage/driver_v2.o tests/storage/base_data.o tests/storage/layout.link
	$(RGBLINK) -n $(@:.gbc=.sym) -m $(@:.gbc=.map) -l tests/storage/layout.link -o $@ tests/storage/ram_v2.o tests/storage/driver_v2.o tests/storage/base_data.o
	$(RGBFIX) -Cjv -t JF_STORAGE_V2 -m 0x10 -r 3 -p 0 $@

test: johtofrontier.gbc
	$(TEST_PYTHON) tests/emulator/probe.py
	$(TEST_PYTHON) -m pytest -q tests/emulator/test_harness.py tests/emulator/test_smoke.py

test-regression: johtofrontier.gbc
	$(TEST_PYTHON) tests/emulator/probe.py
	$(TEST_PYTHON) -m pytest -q tests/emulator/test_save_reload.py tests/emulator/test_battle.py

.PHONY: test-migration
test-migration: johtofrontier.gbc baseline
	$(TEST_PYTHON) -m pytest -q \
		tests/emulator/test_m2a.py tests/emulator/test_m2b.py \
		tests/emulator/test_m3a.py tests/emulator/test_m3b_wild.py \
		tests/emulator/test_m3b_trainers.py tests/emulator/test_m3b_facilities.py \
		tests/emulator/test_m3b_evolutions.py tests/emulator/test_m3b_gifts.py \
		tests/emulator/test_m3b_remaining.py tests/emulator/test_m3c.py \
		tests/emulator/test_m3d2.py \
		tests/emulator/test_m3d3.py tests/emulator/test_m3d4a.py \
		tests/emulator/test_m3d4ar.py tests/emulator/test_m3d4b1.py \
		tests/emulator/test_m3d4b2.py tests/emulator/test_m3d4b3.py tests/emulator/test_m3d5.py \
		tests/emulator/test_m4.py tests/emulator/test_m5a.py tests/emulator/test_m5b.py \
		tests/emulator/test_m5c.py

# The approved static-move baseline that test_m5b compares against.
.PHONY: baseline
baseline:
	tools/build_baseline.sh

# Handle-aware move engine. test-moves runs it on the product build (static roster words,
# against the static-move baseline); test-movedev runs the extended-word cases on the
# fixtures build (synthetic words up to 4095).
.PHONY: test-moves test-movedev
test-moves: johtofrontier.gbc johtofrontier_staticmoves.gbc
	$(TEST_PYTHON) -m pytest -q tests/emulator/test_m5d3.py \
		tests/emulator/test_m5d1.py tests/emulator/test_m5d1_anim.py \
		tests/emulator/test_m5d1_battle.py tests/emulator/test_m5d2.py \
		tests/emulator/test_m5d2a.py tests/emulator/test_m5d2b.py tests/emulator/test_m5d2c.py

test-movedev: johtofrontier_staticmoves.gbc johtofrontier_movedev.gbc
	JF_ROM=johtofrontier_movedev.gbc $(TEST_PYTHON) -m pytest -q \
		tests/emulator/test_m5d1.py tests/emulator/test_m5d1_anim.py \
		tests/emulator/test_m5d1_battle.py tests/emulator/test_m5d2.py \
		tests/emulator/test_m5d2a.py tests/emulator/test_m5d2b.py tests/emulator/test_m5d2c.py

test-tools:
	$(TEST_PYTHON) tools/test_content_tools.py

.PHONY: benchmark
BENCHMARK_ARGS ?= --repeats 5
benchmark: johtofrontier.gbc
	$(TEST_PYTHON) tests/emulator/probe.py
	$(TEST_PYTHON) tools/benchmark.py $(BENCHMARK_ARGS)

all:
	tools/free_space.awk BANK=all johtofrontier.map

d:
	tools/free_space.awk BANK=all johtofrontier_debug.map

RGBASMFLAGS = -Q8 -P includes.asm -Weverything -Wnumeric-string=2 -Wtruncation=1
# Create a sym/map for debug purposes if `make` run with `DEBUG=1`
ifeq ($(DEBUG),1)
RGBASMFLAGS += -E
endif

# Each build's own assembler flags. The target-specific RGBASMFLAGS lines and the flag
# stamps below both read these, so a flag is defined once.
flags_product     := -D DYNAMIC_SPECIES -D DYNAMIC_MOVES
flags_debug       := -D _DEBUG -D DYNAMIC_SPECIES -D DYNAMIC_MOVES
flags_fixtures    := -D DYNAMIC_SPECIES -D SPECIES_FIXTURES
flags_static      :=
flags_movedev     := -D DYNAMIC_SPECIES -D SPECIES_FIXTURES -D DYNAMIC_MOVES
flags_staticmoves := -D DYNAMIC_SPECIES

$(johtofrontier_obj):          RGBASMFLAGS += $(flags_product)
$(johtofrontier_debug_obj):    RGBASMFLAGS += $(flags_debug)
$(johtofrontier_fixtures_obj): RGBASMFLAGS += $(flags_fixtures)
$(johtofrontier_static_obj):   RGBASMFLAGS += $(flags_static)
$(johtofrontier_movedev_obj):  RGBASMFLAGS += $(flags_movedev)
$(johtofrontier_staticmoves_obj): RGBASMFLAGS += $(flags_staticmoves)

rgbdscheck.o: rgbdscheck.asm
	$(RGBASM) -o $@ $<

# Build tools when building the rom.
# This has to happen before the rules are processed, since that's when scan_includes is run.
ifeq (,$(filter clean tidy tools,$(MAKECMDGOALS)))

$(info $(shell $(MAKE) -C tools))

# The dep rules have to be explicit or else missing files won't be reported.
# As a side effect, they're evaluated immediately instead of when the rule is invoked.
# It doesn't look like $(shell) can be deferred so there might not be a better way.
preinclude_deps := includes.asm $(shell tools/scan_includes includes.asm)
# $3 names the build's flag stamp: the objects are rebuilt when its assembler flags change.
define DEP
$1: $2 $$(shell tools/scan_includes $2) $(preinclude_deps) $(flagdir)/$3 | rgbdscheck.o
	$$(RGBASM) $$(RGBASMFLAGS) -o $$@ $$<
endef

# Flag stamps. A stamp is rewritten only when the flags it records differ, so a build is
# redone exactly when its own flags (or DEBUG=1) change. The flags are the same text the
# target-specific RGBASMFLAGS lines above give each build's objects.
flagdir := .build-flags
.PHONY: FORCE
FORCE:
define STAMP
$(flagdir)/$1: FORCE
	@mkdir -p $(flagdir)
	@printf '%s\n' '$$(RGBASMFLAGS) $2' | cmp -s - $$@ || printf '%s\n' '$$(RGBASMFLAGS) $2' > $$@
endef
$(eval $(call STAMP,product,$(flags_product)))
$(eval $(call STAMP,debug,$(flags_debug)))
$(eval $(call STAMP,fixtures,$(flags_fixtures)))
$(eval $(call STAMP,static,$(flags_static)))
$(eval $(call STAMP,movedev,$(flags_movedev)))
$(eval $(call STAMP,staticmoves,$(flags_staticmoves)))

# Dependencies for shared objects objects
$(foreach obj, $(johtofrontier_obj), $(eval $(call DEP,$(obj),$(obj:.o=.asm),product)))
$(foreach obj, $(johtofrontier_debug_obj), $(eval $(call DEP,$(obj),$(obj:_debug.o=.asm),debug)))
$(foreach obj, $(johtofrontier_fixtures_obj), $(eval $(call DEP,$(obj),$(obj:_fixtures.o=.asm),fixtures)))
$(foreach obj, $(johtofrontier_static_obj), $(eval $(call DEP,$(obj),$(obj:_static.o=.asm),static)))
$(foreach obj, $(johtofrontier_movedev_obj), $(eval $(call DEP,$(obj),$(obj:_movedev.o=.asm),movedev)))
$(foreach obj, $(johtofrontier_staticmoves_obj), $(eval $(call DEP,$(obj),$(obj:_staticmoves.o=.asm),staticmoves)))

# Dependencies for VC files that need to run scan_includes
%.constants.sym: %.constants.asm $(shell tools/scan_includes %.constants.asm) $(preinclude_deps) | rgbdscheck.o
	$(RGBASM) $(RGBASMFLAGS) $< > $@

endif


johtofrontier_opt         = -Cjv -t PM_CRYSTAL -i BYTE -n 0 -k 01 -l 0x33 -m 0x10 -r 3 -p 0
johtofrontier_fixtures_opt = -Cjv -t PM_CRYSTAL -i BYTE -n 0 -k 01 -l 0x33 -m 0x10 -r 3 -p 0
johtofrontier_movedev_opt = -Cjv -t PM_CRYSTAL -i BYTE -n 0 -k 01 -l 0x33 -m 0x10 -r 3 -p 0
johtofrontier_staticmoves_opt = -Cjv -t PM_CRYSTAL -i BYTE -n 0 -k 01 -l 0x33 -m 0x10 -r 3 -p 0
johtofrontier_static_opt  = -Cjv -t PM_CRYSTAL -i BYTE -n 0 -k 01 -l 0x33 -m 0x10 -r 3 -p 0
johtofrontier_debug_opt   = -Cjv -t PM_CRYSTAL -i BYTE -n 0 -k 01 -l 0x33 -m 0x10 -r 3 -p 0

%.gbc: $$(%_obj) layout.link
	$(RGBLINK) -n $*.sym -m $*.map -l layout.link -o $@ $(filter %.o,$^)
	$(RGBFIX) $($*_opt) $@
	tools/stadium $@


### LZ compression rules

%.lz: %
	tools/lzcomp $(LZFLAGS) -- $< $@


### Pokemon pic animation rules

gfx/pokemon/%/front.animated.2bpp: gfx/pokemon/%/front.2bpp gfx/pokemon/%/front.dimensions
	tools/pokemon_animation_graphics -o $@ $^
gfx/pokemon/%/front.animated.tilemap: gfx/pokemon/%/front.2bpp gfx/pokemon/%/front.dimensions
	tools/pokemon_animation_graphics -t $@ $^
gfx/pokemon/%/bitmask.asm: gfx/pokemon/%/front.animated.tilemap gfx/pokemon/%/front.dimensions
	tools/pokemon_animation -b $^ > $@
gfx/pokemon/%/frames.asm: gfx/pokemon/%/front.animated.tilemap gfx/pokemon/%/front.dimensions
	tools/pokemon_animation -f $^ > $@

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

gfx/battle_anims/angels.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/beam.2bpp: tools/gfx += --remove-xflip --remove-yflip --remove-whitespace
gfx/battle_anims/bubble.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/bubble_sour.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/charge.2bpp: tools/gfx += --trim-whitespace
gfx/battle_anims/egg.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/explosion.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/hit3.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/horn.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/lightning.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/misc.2bpp: tools/gfx += --remove-duplicates --remove-xflip
gfx/battle_anims/noise.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/objects.2bpp: tools/gfx += --remove-whitespace --remove-xflip
gfx/battle_anims/pokeball.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/pokeball_background.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/balls/great_ball.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/balls/ultra_ball.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/balls/master_ball.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/balls/level_ball.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/balls/lure_ball.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/balls/moon_ball.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/balls/friend_ball.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/balls/fast_ball.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/balls/heavy_ball.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/balls/love_ball.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/balls/premier_ball.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/balls/park_ball.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/balls/shiny_ball.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/balls/gauntlet_ball.2bpp: tools/gfx += --remove-xflip --keep-whitespace
gfx/battle_anims/reflect.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/rocks.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/skyattack.2bpp: tools/gfx += --remove-whitespace
gfx/battle_anims/status.2bpp: tools/gfx += --remove-whitespace

gfx/player/chris.2bpp: rgbgfx += -Z
gfx/player/chris_back.2bpp: rgbgfx += -Z
gfx/player/kris.2bpp: rgbgfx += -Z
gfx/player/kris_back.2bpp: rgbgfx += -Z

gfx/trainer_card/chris_card.2bpp: rgbgfx += -Z
gfx/trainer_card/kris_card.2bpp: rgbgfx += -Z
gfx/trainer_card/leaders.2bpp: tools/gfx += --trim-whitespace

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

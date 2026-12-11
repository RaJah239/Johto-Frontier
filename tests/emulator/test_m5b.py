"""M5b: move source records as words (learnsets, ...) and the Move Reminder list.

Production moves stay static. A word above NUM_ATTACKS must be parsed and
validated but refused at the static live boundary: never truncated, never
substituted, never published. Extended words exist only in the fixtures build.
"""
import json
import os
from pathlib import Path

import pytest

from harness import Game, HAS_FIXTURES, HAS_MOVES, TRANSLATE_MOVES, IS_DYNAMIC, live_species, reminder_ordinals
from opening import reach_town
from test_battle import call_rom_routine as _call
from test_dynamic import bind

# The approved baseline ROM is built by tools/build_baseline.sh (make baseline).
BASE_DIR = Path(os.environ.get('JF_BASELINE_DIR', Path(__file__).parents[2] / 'build/baseline'))
BASE = json.loads((Path(__file__).parent / 'fixtures/m3b_evos_baseline.json').read_text())
NUM_ATTACKS = 253
TACKLE, GROWL, LEER = 0xde, 0x53, 0x75


call = _call


def mcall(g, name, **kw):
    # The development move build acquires handles through the mainline gate.
    if HAS_MOVES:
        kw.setdefault('ie', 1)
    return _call(g, name, **kw)


def static_moves(g, raw):
    """Live move bytes as static words (handles resolve through the table)."""
    return [g._move_static(b) for b in raw] if HAS_MOVES else list(raw)


# The synthetic extended words are installed only in the fixture builds.
DEV_WORDS = HAS_MOVES and HAS_FIXTURES
needs_fixtures = pytest.mark.skipif(not HAS_FIXTURES, reason='needs the fixtures build')


@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()


def sp(g, static):
    """Live byte for a static species: a bound handle (60) on handle builds, the ID itself otherwise."""
    if not IS_DYNAMIC:
        return static
    bind(g, static, 60)
    return 60


def old_learnset(spec):
    """(level, move) pairs from a baseline record (byte pairs after the evolutions)."""
    raw = bytes.fromhex(spec['data'])
    i, out = spec['skip'], []
    while raw[i]:
        out.append((raw[i], raw[i + 1]))
        i += 2
    return out


def model_fill(pairs, level, known=()):
    """Crystal FillMoves with an empty skip flag: fill, else shift out the first."""
    moves = list(known) + [0] * (4 - len(known))
    for lv, mv in pairs:
        if lv > level:
            break
        if mv in moves:
            continue
        if 0 in moves:
            moves[moves.index(0)] = mv
        else:
            moves = moves[1:] + [mv]
    return moves


def fill(g, handle, level, dest=None):
    dest = dest or g.symbol('wStringBuffer2')[1]
    g.write('wStringBuffer2', bytes(4))
    g.write('wCurPartySpecies', bytes([handle]))
    g.write('wCurPartyLevel', bytes([level]))
    g.write('wSkipMovesBeforeLevelUp', b'\x00')
    g.write('wEvolutionOldSpecies', b'\x00')
    mcall(g, 'FillMoves', de=dest, wram_bank=1, frames=2000)
    return static_moves(g, g.read('wStringBuffer2', 4))


@pytest.mark.parametrize('level', [5, 100])
def test_fill_moves_matches_the_baseline_learnsets(town, level):
    with Game() as g:
        g.load_state(town)
        for index, spec in enumerate(BASE):
            static = index + 1
            if HAS_FIXTURES and static == 8:
                continue  # the fixtures build replaces record 8 (extended evolutions)
            h = sp(g, static)
            got = fill(g, h, level)
            assert got == model_fill(old_learnset(spec), level), (static, level)


@needs_fixtures
def test_fill_moves_skips_extended_words_without_truncating_or_losing_later_entries(town):
    """Fixture record 331: TACKLE, words 255, 256, 257, 512 and 4095 (skipped), GROWL, LEER."""
    with Game() as g:
        g.load_state(town)
        h = sp(g, 331)
        # The development build installs the fixture words: nothing is skipped,
        # the last four learned words remain, in order.
        assert fill(g, h, 20) == ([512, 4095, GROWL, LEER] if DEV_WORDS else [TACKLE, GROWL, LEER, 0])
        assert fill(g, h, 1) == [TACKLE, 0, 0, 0]


def remind(g, handle, level, known=()):
    """Run GetRemindableMoves on party member 0; returns the published byte list."""
    g.write('wCurPartyMon', b'\x00')
    g.write('wPartyMon1Species', bytes([handle]))
    g.write('wPartyMon1Level', bytes([level]))
    g.write('wPartyMon1Moves', bytes(list(known) + [0] * (4 - len(known))))
    call(g, 'GetRemindableMoves', wram_bank=1, frames=6000)
    if HAS_MOVES:  # M5d-2b/M6b: the offered learnset ordinals, resolved to moves
        return [ordinal_word(g, 'learn', handle, o) for o in reminder_ordinals(g)]
    lst = bytes(g.read('wd002', 20))
    n = lst[0]
    assert lst[1 + n] == 0xff
    return list(lst[1:1 + n])


def ordinal_word(g, kind, species_handle, ordinal):
    """The move word of a Reminder (learnset entry) or Egg Master (egg list) ordinal."""
    if kind == 'learn':
        _call(g, 'DynGetEvosAttacks', a=species_handle, wram_bank=1, frames=400)
        bank = g.symbol('EvosAttacksPointers')[0]
        _call(g, 'SkipSpeciesEvolutions', a=bank, hl=g.gb.register_file.HL, wram_bank=1, frames=400)
        ptr = g.gb.register_file.HL
        e = bytes(g.gb.memory[bank, ptr + 3 * (ordinal - 1):ptr + 3 * ordinal])
        return e[1] | e[2] << 8
    _call(g, 'DynGetEggMoves', a=species_handle, wram_bank=1, frames=400)
    ptr, bank = g.gb.register_file.HL, g.symbol('EggMovePointers')[0]
    n = ordinal & 0x7f
    e = bytes(g.gb.memory[bank, ptr + 2 * (n - 1):ptr + 2 * n])
    return e[0] | e[1] << 8


def test_reminder_matches_a_python_model_for_production_species(town):
    with Game() as g:
        g.load_state(town)
        for index, spec in enumerate(BASE):
            static = index + 1
            if HAS_FIXTURES and static == 8:
                continue
            h = sp(g, static)
            pairs = old_learnset(spec)
            for level in (5, 30, 100):
                for known in ((), (TACKLE,), (pairs[0][1],) if pairs else ()):
                    want, seen = [], set(known)
                    for lv, mv in pairs:
                        if lv <= level and mv not in seen:
                            seen.add(mv)
                            want.append(mv)
                    assert remind(g, h, level, known) == want, (static, level, known)


@needs_fixtures
def test_reminder_never_publishes_extended_words_and_dedupes_by_full_word(town):
    with Game() as g:
        g.load_state(town)
        h = sp(g, 331)
        if HAS_MOVES:
            # M5d-2b: installed extended words are offered, in source order, deduplicated by full word.
            assert remind(g, h, 20) == [TACKLE, 255, 256, 257, 512, 4095, GROWL, LEER]
            assert remind(g, h, 20, (TACKLE,)) == [255, 256, 257, 512, 4095, GROWL, LEER]
            assert remind(g, h, 6) == [TACKLE, 255, 256, 257, 512, 4095, LEER]
            return
        # 255..4095 are refused at the static boundary; TACKLE, GROWL, LEER remain, in order.
        assert remind(g, h, 20) == [TACKLE, GROWL, LEER]
        assert remind(g, h, 20, (TACKLE,)) == [GROWL, LEER]
        assert remind(g, h, 6) == [TACKLE, LEER]


EXTREMESPEED, FIRE_SPIN, FLARE_BLITZ, PLAY_ROUGH, PURSUIT, THRASH = 61, 68, 72, 144, 156, 225
QUILAVA = 1
EGG_LIST = [EXTREMESPEED, FIRE_SPIN, FLARE_BLITZ, PLAY_ROUGH, PURSUIT, THRASH]


def carry(g):
    return bool(g.gb.register_file.F & 0x10)


def egg_move_known(g, move):
    """GetEggMove for a parent move byte; True when it is in the species' egg list."""
    g.write('wEggMonSpecies', bytes([sp(g, QUILAVA)]))
    addr = g.symbol('wStringBuffer2')[1]
    g.write('wStringBuffer2', bytes([g._move_handle(move) if TRANSLATE_MOVES else move]))
    call(g, 'GetEggMove', de=addr, wram_bank=1, frames=4000)
    return carry(g)


def egg_remind(g, known=()):
    g.write('wCurPartyMon', b'\x00')
    g.write('wPartyMon1Species', bytes([sp(g, QUILAVA)]))  # a live species: a handle on the handle builds
    g.write('wPartyMon1Moves', bytes(list(known) + [0] * (4 - len(known))))
    call(g, 'GetRemindableEggMoves', wram_bank=1, frames=6000)
    if HAS_MOVES:  # M5d-2b/M6b: the offered egg ordinals, bit 7 set, resolved to moves
        return [ordinal_word(g, 'egg', sp(g, QUILAVA), o) for o in reminder_ordinals(g)]
    lst = bytes(g.read('wd002', 20))
    assert lst[1 + lst[0]] == 0xff
    return list(lst[1:1 + lst[0]])


def test_egg_move_list_is_found_in_order_across_extended_words(town):
    with Game() as g:
        g.load_state(town)
        for move in EGG_LIST:  # PLAY_ROUGH, PURSUIT and THRASH follow extended words in the fixtures
            assert egg_move_known(g, move), move
        if DEV_WORDS:  # M5d-2b: the installed fixture words 255, 256 and 4095 are offered in source order
            assert egg_remind(g) == [EXTREMESPEED, FIRE_SPIN, 255, 256, 4095, FLARE_BLITZ, PLAY_ROUGH, PURSUIT, THRASH]
            assert egg_remind(g, (FIRE_SPIN, THRASH)) == [EXTREMESPEED, 255, 256, 4095, FLARE_BLITZ, PLAY_ROUGH, PURSUIT]
            return
        assert egg_remind(g) == EGG_LIST
        assert egg_remind(g, (FIRE_SPIN, THRASH)) == [EXTREMESPEED, FLARE_BLITZ, PLAY_ROUGH, PURSUIT]


def tmhm_old_table():
    """The pre-M5b byte table (one move per TM/HM/tutor slot) from the baseline build."""
    sym = {}
    for line in (BASE_DIR / 'johtofrontier.sym').read_text().splitlines():
        if line and not line.startswith(';'):
            addr, name = line.split()[:2]
            sym[name] = addr
    bank, addr = (int(x, 16) for x in sym['TMHMMoves'].split(':'))
    rom = (BASE_DIR / 'johtofrontier.gbc').read_bytes()
    off = bank * 0x4000 + addr - 0x4000
    out = []
    while rom[off]:
        out.append(rom[off])
        off += 1
    return out


def test_tmhm_word_table_matches_the_baseline_and_lookups_agree(town):
    old = tmhm_old_table()
    from test_dynamic import rom_bytes
    with Game() as g:
        g.load_state(town)
        raw = rom_bytes(g, 'TMHMMoves', 0, 2 * len(old) + 2)
        words = [raw[i] | raw[i + 1] << 8 for i in range(0, 2 * len(old), 2)]
        assert words == old
        assert raw[-2:] == b'\xff\xff'
        for n, move in enumerate(old, 1):
            g.write('wTempTMHM', bytes([n]))
            call(g, 'GetTMHMMove', wram_bank=1, frames=400)
            assert g.read('wTempTMHM')[0] == move, n


def test_can_learn_tmhm_matches_the_species_flags_and_refuses_non_static_bytes(town):
    old = tmhm_old_table()
    with Game() as g:
        g.load_state(town)
        for species in (1, 25, 100, 200):
            h = sp(g, species)
            g.write('wCurPartySpecies', bytes([h]))
            for n, move in enumerate(old, 1):
                g.write('wPutativeTMHMMove', bytes([move]))
                call(g, 'CanLearnTMHMMove', wram_bank=1, frames=3000)
                flags = bytes(g.read('wBaseTMHM', (len(old) + 7) // 8))
                want = bool(flags[(n - 1) // 8] >> ((n - 1) % 8) & 1)
                assert (g.gb.register_file.C != 0) == want, (species, n)
            for bad in (0, 254, 255):
                g.write('wPutativeTMHMMove', bytes([bad]))
                call(g, 'CanLearnTMHMMove', wram_bank=1, frames=3000)
                assert g.gb.register_file.C == 0, bad


def trainer_party(g, moves):
    """One ITEM_MOVES member (level 50, species word 1, no item) with four explicit move words."""
    g.write('wOTPartyCount', b'\x00')
    g.write('wOtherTrainerType', b'\x03')
    g.write('wTrainerGroupBank', b'\x06')
    raw = bytes([50, 1, 0, 0]) + b''.join(m.to_bytes(2, 'little') for m in moves) + b'\xff'
    g.gb.memory[6, 0x4000:0x4000 + len(raw)] = list(raw)
    mcall(g, 'ReadTrainerPartyPieces', a=3, de=0x4000, wram_bank=1, frames=6000)
    return g.gb.register_file, len(raw)


def party_moves_and_pp(g):
    return list(g.read('wOTPartyMon1Moves', 4)), list(g.read('wOTPartyMon1PP', 4))


def test_trainer_explicit_moves_are_read_as_words_with_pp(town):
    with Game() as g:
        g.load_state(town)
        regs, n = trainer_party(g, [TACKLE, GROWL, LEER, 0])
        assert not regs.F & 16 and regs.HL == 0x4000 + n
        moves, pp = party_moves_and_pp(g)
        assert moves == [TACKLE, GROWL, LEER, 0]
        assert all(pp[:3])  # an empty slot keeps its legacy PP byte; it can never be used
        trainer_party(g, [0, 0, 0, 0])
        assert party_moves_and_pp(g)[0] == [0, 0, 0, 0]


def test_trainer_extended_move_words_refuse_the_whole_party_before_insertion(town):
    with Game() as g:
        g.load_state(town)
        # The development build installs the fixture words: only an
        # uninstalled or out of range word is refused there.
        refused = (258, 0x1000, 0xffff) if DEV_WORDS else (254, 255, 256, 257, 511, 512, 4095, 0x1000, 0xffff)
        for bad in refused:
            for slot in range(4):
                moves = [TACKLE, GROWL, LEER, TACKLE]
                moves[slot] = bad
                g.write('wOTPartyMon1Moves', b'\x07\x07\x07\x07')
                regs, n = trainer_party(g, moves)
                assert regs.F & 16, (bad, slot)
                assert g.read('wOTPartyCount') == b'\x00', (bad, slot)
                assert list(g.read('wOTPartyMon1Moves', 4)) == [7, 7, 7, 7], (bad, slot)  # nothing was written


def baseline_table(label, width=1):
    """Entries of a pre-M5b byte table from the baseline build, until its symbol's successor."""
    sym = {}
    for line in (BASE_DIR / 'johtofrontier.sym').read_text().splitlines():
        if line and not line.startswith(';'):
            addr, name = line.split()[:2]
            sym[name] = addr
    bank, addr = (int(x, 16) for x in sym[label].split(':'))
    rom = (BASE_DIR / 'johtofrontier.gbc').read_bytes()
    off = bank * 0x4000 + addr - 0x4000
    return rom, off


def test_evolution_move_table_is_the_baseline_widened_and_refuses_extended_words(town):
    from test_dynamic import rom_bytes
    rom, off = baseline_table('EvolutionMoves')
    old = list(rom[off:off + 252])  # one entry per static species
    with Game() as g:
        g.load_state(town)
        raw = rom_bytes(g, 'EvolutionMoves', 0, 2 * 252)
        words = [raw[i] | raw[i + 1] << 8 for i in range(0, len(raw), 2)]
        assert words == old[:252]
        assert all(w == 0 or w <= NUM_ATTACKS for w in words)
        bank, addr = g.symbol('EvolutionMoves')
        for bad in (254, 255, 256, 511, 4095, 0x1000):
            g.gb.memory[bank, addr:addr + 2] = [bad & 255, bad >> 8]  # species 1
            g.write('wTempSpecies', b'\x01')
            g.write('wCurPartyMon', b'\x00')
            g.write('wPartyMon1Moves', bytes([TACKLE, 0, 0, 0]))
            g.write('wPutativeTMHMMove', b'\x00')
            call(g, 'LearnEvolutionMove', wram_bank=1, frames=4000)
            assert list(g.read('wPartyMon1Moves', 4)) == [TACKLE, 0, 0, 0], bad
            assert g.read('wPutativeTMHMMove') == b'\x00', bad  # no teach was attempted


def move_ids():
    import re
    ids, n = {}, 0
    for line in (Path(__file__).parents[2] / 'constants/move_constants.asm').read_text().splitlines():
        if line.strip() == 'const_def':
            n = 0
        m = re.match(r'\s*const (\w+)', line)
        if m:
            ids[m.group(1)] = n
            n += 1
    return ids


def test_dratini_gift_movesets_are_unchanged_words(town):
    ids = move_ids()
    want = {0: ['WRAP', 'THUNDER_WAVE', 'TACKLE', 'EXTREMESPEED'], 1: ['WRAP', 'LEER', 'THUNDER_WAVE', 'TACKLE']}
    with Game() as g:
        g.load_state(town)
        magikarp = live_species(g, 0x4f)  # the gift moves go to the last MAGIKARP in the party
        for var, names in want.items():
            g.write('wPartyCount', b'\x01')
            g.write('wPartyMon1Species', bytes([magikarp]))
            g.write('wPartyMon1Moves', b'\x00' * 4)
            g.write('wPartyMon1PP', b'\x00' * 4)
            g.write('wScriptVar', bytes([var]))
            mcall(g, 'GiveDratini', wram_bank=1, frames=4000)
            moves = list(g.read('wPartyMon1Moves', 4))
            assert moves == [ids[n] for n in names], var
            assert all(g.read('wPartyMon1PP', 4)), var


def inherits(g, handle, parent_moves, move):
    """GetEggMove with the parent knowing parent_moves; carry = the egg can inherit move."""
    g.write('wEggMonSpecies', bytes([handle]))
    for label in ('wBreedMon1Species', 'wBreedMon2Species', 'wBreedMotherOrNonDitto'):
        g.write(label, b'\x00')
    g.write('wBreedMon1Moves', bytes(list(parent_moves) + [0] * (4 - len(parent_moves))))
    addr = g.symbol('wStringBuffer2')[1]
    g.write('wStringBuffer2', bytes([g._move_handle(move) if TRANSLATE_MOVES else move]))
    call(g, 'GetEggMove', de=addr, wram_bank=1, frames=6000)
    return carry(g)


def test_level_up_inheritance_walks_three_byte_entries_for_every_baseline_learnset(town):
    with Game() as g:
        g.load_state(town)
        for index, spec in enumerate(BASE):
            static = index + 1
            if HAS_FIXTURES and static == 8:
                continue
            h = sp(g, static)
            for _, move in old_learnset(spec)[:6]:
                assert inherits(g, h, [move], move), (static, move)
            assert not inherits(g, h, [0], 0), static  # an empty parent slot is never inherited


@needs_fixtures
def test_level_up_inheritance_parses_entries_after_extended_words(town):
    with Game() as g:
        g.load_state(town)
        h = sp(g, 331)  # learnset: TACKLE, extended words, GROWL, LEER
        for move in (TACKLE, GROWL, LEER):
            assert inherits(g, h, [move], move), move
        # Word 257 ($0101) has low byte 1: it must not make static move 1 inheritable.
        if 1 not in tmhm_old_table():
            assert not inherits(g, h, [1], 1)


def lvlup_has(g, handle, move, routine='CheckLvlUpMoves'):
    g.write('wCurPartySpecies', bytes([handle]))
    call(g, routine, a=move, wram_bank=1, frames=6000)
    return not carry(g)


def test_check_lvl_up_moves_matches_the_baseline_learnsets(town):
    with Game() as g:
        g.load_state(town)
        for index, spec in enumerate(BASE):
            static = index + 1
            if HAS_FIXTURES and static == 8:
                continue
            h = sp(g, static)
            learnt = {m for _, m in old_learnset(spec)}
            for move in sorted(learnt)[:5]:
                assert lvlup_has(g, h, move), (static, move)
            for move in (m for m in (1, 2, 3, 4, 5, 6, 7, 8) if m not in learnt):
                assert not lvlup_has(g, h, move), (static, move)
                break


@needs_fixtures
def test_check_lvl_up_moves_skips_extended_words_and_finds_later_entries(town):
    with Game() as g:
        g.load_state(town)
        h = sp(g, 331)
        assert all(lvlup_has(g, h, m) for m in (TACKLE, GROWL, LEER))
        for low in (0, 1, 0xff):  # low bytes of the words $0100, $0101 and $00ff (above NUM_ATTACKS)
            assert not lvlup_has(g, h, low)


def test_overworld_level_up_check_agrees_with_the_menu_check(town):
    with Game() as g:
        g.load_state(town)
        for static in (1, 25, 100, 200):
            h = sp(g, static)
            for move in range(0, 256):
                assert lvlup_has(g, h, move, 'OW_CheckLvlUpMoves') == lvlup_has(g, h, move), (static, move)


BASE_ROM = BASE_DIR / 'johtofrontier.gbc'
DEX_LVLUP, DEX_EGG, DEX_TMS, DEX_MTS = 2, 4, 5, 7


def dex_move_pages(rom, species_list):
    """Screen tiles and cursor state of every reachable Pokedex moves page, by species and category.

    Pages are walked the way the UI does: the next page exists only while the
    routine advances the page number and stays in the same category."""
    out = {}
    with Game(rom) as g:
        reach_town(g)
        state = g.save_state()
        for species in species_list:
            for category in (DEX_LVLUP, DEX_EGG, DEX_TMS, DEX_MTS):
                page, status = 0, 0
                while page < 12:
                    g.load_state(state)
                    sp_byte = live_species(g, species) if 'wPokemonIndexTableEntries' in open(str(rom)[:-4] + '.sym').read() else species
                    g.write('wTempSpecies', bytes([sp_byte]))
                    g.write('wPokedexEntryType', bytes([category]))
                    g.write('wPokedexEntryPageNum', bytes([page]))
                    g.write('wPokedexStatus', bytes([status]))
                    call(g, 'DisplayDexMonMoves', wram_bank=1, frames=60000)
                    after = (bytes(g.read('wPokedexEntryType', 1)), bytes(g.read('wPokedexEntryPageNum', 1)),
                             bytes(g.read('wPokedexStatus', 1)))
                    out[(species, category, page)] = (bytes(g.read('wTilemap', 360)),) + after
                    if after[0][0] != category or after[1][0] != page + 1:
                        break
                    page, status = page + 1, after[2][0]
    return out


@pytest.mark.skipif(not (Path(__file__).parents[2] / 'johtofrontier_static.gbc').exists() or HAS_FIXTURES or not IS_DYNAMIC,
                    reason='needs the production ROM and the static reference build')
def test_pokedex_move_pages_are_identical_to_the_baseline():
    """Compare Pokédex move pages against johtofrontier_static.gbc (the true pre-migration
    reference; historical e2c61bd37 had the M3b/M3d-4b.3 blank-learnset bug fixed in M8e-3R2)."""
    sample = [1, 2, 9, 25, 100, 150, 200, 252]
    now = dex_move_pages(str(Path(__file__).parents[2] / 'johtofrontier.gbc'), sample)
    old = dex_move_pages(str(Path(__file__).parents[2] / 'johtofrontier_static.gbc'), sample)
    assert now.keys() == old.keys()
    for key in old:
        assert now[key] == old[key], key


def dex_page_with_patch(patch, category):
    """Page 0 for static species 2 (Typhlosion) after `patch(g)` edited the ROM image in memory."""
    with Game() as g:
        reach_town(g)
        patch(g)
        g.write('wTempSpecies', b'\x02')
        g.write('wPokedexEntryType', bytes([category]))
        g.write('wPokedexEntryPageNum', b'\x00')
        g.write('wPokedexStatus', b'\x00')
        call(g, 'DisplayDexMonMoves', wram_bank=1, frames=60000)
        tiles = bytes(g.read('wTilemap', 360))
        return [tiles[i:i + 20] for i in range(0, 360, 20)], bytes(g.read('wPokedexEntryPageNum', 1))


def first_learn_entry(g):
    bank, addr = g.symbol('TyphlosionEvosAttacks')  # no evolutions: a zero byte, then the learnset
    return bank, addr + 1


@pytest.mark.skipif(not IS_DYNAMIC or HAS_FIXTURES, reason='production patch test')
def test_pokedex_learnset_row_for_an_extended_word_stays_blank_and_paging_is_unchanged():
    def patch(g):
        bank, i = first_learn_entry(g)
        g.gb.memory[bank, i + 2] = 1  # word $01xx: not a static move

    base, base_page = dex_page_with_patch(lambda g: None, DEX_LVLUP)
    got, got_page = dex_page_with_patch(patch, DEX_LVLUP)
    assert got_page == base_page
    differing = [i for i in range(18) if got[i] != base[i]]
    assert differing and all(9 <= i <= 10 for i in differing), differing  # only the first entry's row changed
    assert [got[i] for i in range(11, 18)] == [base[i] for i in range(11, 18)]


@pytest.mark.skipif(not IS_DYNAMIC or HAS_FIXTURES, reason='production patch test')
def test_pokedex_egg_row_for_an_extended_word_stays_blank_and_later_rows_print():
    def patch(g):
        bank, addr = g.symbol('QuilavaEggMoves')
        g.gb.memory[bank, addr + 1] = 1  # first word becomes $01xx

    base, base_page = dex_page_with_patch(lambda g: None, DEX_EGG)
    got, got_page = dex_page_with_patch(patch, DEX_EGG)
    assert got_page == base_page
    differing = [i for i in range(18) if got[i] != base[i]]
    assert differing and all(9 <= i <= 10 for i in differing), differing
    assert [got[i] for i in range(11, 18)] == [base[i] for i in range(11, 18)]


def tm01_id(tmp_path):
    import subprocess
    from harness import ROOT
    src = tmp_path / 'tm.asm'
    src.write_text('SECTION "tm", ROM0\n\tdb TM01\n')
    subprocess.run(['rgbasm', '-P', 'includes.asm', '-o', str(tmp_path / 'tm.o'), str(src)], cwd=ROOT, check=True, capture_output=True)
    subprocess.run(['rgblink', '-o', str(tmp_path / 'tm.gb'), str(tmp_path / 'tm.o')], cwd=ROOT, check=True, capture_output=True)
    return (tmp_path / 'tm.gb').read_bytes()[0]


def test_refused_tm_word_offers_and_teaches_nothing(town, tmp_path):
    tm01 = tm01_id(tmp_path)
    with Game() as g:
        g.load_state(town)
        bank, addr = g.symbol('TMHMMoves')
        # M5d-2b: the development build installs the fixture words, so they are offered;
        # only uninstalled identities are refused there.
        for bad in ((258, 1000, 3000, 0xffff) if DEV_WORDS else (254, 256, 4095, 0xffff)):
            g.gb.memory[bank, addr:addr + 2] = [bad & 255, bad >> 8]  # TM01
            g.write('wCurItem', bytes([tm01]))
            g.write('wOptions', b'\x01')
            g.write('wPutativeTMHMMove', b'\x7f')
            call(g, 'AskTeachTMHM', wram_bank=1, frames=4000)
            assert carry(g), bad  # cancelled: no prompt
            assert g.read('wPutativeTMHMMove') == b'\x7f', bad  # nothing was offered
            assert g.read('wOptions') == b'\x01'
            g.write('wTempTMHM', b'\x01')
            call(g, 'GetTMHMMove', wram_bank=1, frames=400)
            assert g.read('wTempTMHM') == b'\x00', bad

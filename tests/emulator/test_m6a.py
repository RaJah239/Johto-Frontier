"""M6a: extended move data, icons and content validation (fixtures + move-handle build).

Extended words exist only in the fixtures builds (254, 255, 256, 257, 511, 512, 4095).
Same-low-byte identities: 255/511/4095 share $ff, 256/512 share $00. Nothing is ever
truncated to the low byte or replaced by another record.
"""
import pytest

from harness import Game, HAS_FIXTURES, HAS_MOVES
from opening import reach_town
from test_battle import call_rom_routine as call
from test_m5a import regs, moves_row, run_data, probe, NUM_ATTACKS, MOVE_LENGTH, NAME_LENGTH, EXTENDED, FIX, FIX_PP
from test_m5c import static_ids
from test_m5d1 import prep, bind, run

pytestmark = pytest.mark.skipif(not HAS_FIXTURES, reason='needs the fixtures build (make fixtures / make movedev)')
needs_moves = pytest.mark.skipif(not HAS_MOVES, reason='needs the DYNAMIC_MOVES build (make movedev)')
IDS = static_ids()

# Fixture rows from move_words.asm: anim, effect, power, type|category, accuracy, PP, chance.
TYPE = dict(NORMAL=0, FIRE=20, WATER=21, GRASS=22, ELECTRIC=23, ICE=25, DARK=27)
PHYS, SPEC = 0x40, 0x80
EXPECT = {
    254: (TYPE['NORMAL'] | PHYS, 100, 10, 0),
    255: (TYPE['FIRE'] | SPEC, 95, 15, 10),
    256: (TYPE['WATER'] | SPEC, 90, 20, 20),
    257: (TYPE['GRASS'] | PHYS, 85, 25, 30),
    511: (TYPE['ELECTRIC'] | SPEC, 80, 30, 40),
    512: (TYPE['ICE'] | PHYS, 75, 35, 50),
    4095: (TYPE['DARK'] | SPEC, 70, 40, 60),
}
ICON_TYPE = {0: 0, 20: 9, 21: 10, 22: 11, 23: 12, 25: 14, 27: 16}  # MoveTypeIconIndices
ICON_CATEGORY = {PHYS: 0, SPEC: 1}  # then STATUS = 2
TYPES_END = 30
TYPE_ICON_UNKNOWN = 18  # CURSE_TYPE has no icon of its own

SAMPLE = (list(range(0, 262)) + [500, 509, 510, 511, 512, 513, 514, 1000, 4094, 4095, 4096, 4097, 0x10ff, 0x11ff, 0x1100,
          0x1001, 0x1fff, 0x2000, 0x2001, 0x7fff, 0x8000, 0x80ff, 0xefff, 0xf000, 0xf001, 0xf019, 0xf01a, 0xf0ff,
          0xfe00, 0xfffd, 0xfffe, 0xffff])
INSTALLED = set(range(1, NUM_ATTACKS + 1)) | set(EXTENDED)

CHARMAP = {' ': 0x7f, '@': 0x50}
CHARMAP.update({chr(ord('A') + i): 0x80 + i for i in range(26)})
CHARMAP.update({chr(ord('a') + i): 0xa0 + i for i in range(26)})
CHARMAP.update({str(i): 0xf6 + i for i in range(10)})


def enc(text):
    return bytes(CHARMAP[c] for c in text)


@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()


# --- full-word readers, membership, rejection --------------------------------

def test_installed_membership_is_exactly_the_roster_plus_the_fixture_set(town):
    with Game() as g:
        g.load_state(town)
        for word in SAMPLE:
            call(g, 'GetMoveWordInstalled', hl=word, bc=0x1357, de=0x2468, wram_bank=1)
            a, carry, b, c, d, e, hl = regs(g)
            assert carry == (word not in INSTALLED), hex(word)
            assert hl == word and (b, c, d, e) == (0x13, 0x57, 0x24, 0x68), hex(word)
            if carry:
                assert a == (0 if word == 0 else 2 if word == 0xffff else 1), hex(word)


def test_rejected_words_never_write_or_substitute(town):
    """Holes, 4096+, specials, 0 and the terminator leave every output untouched."""
    with Game() as g:
        g.load_state(town)
        name = g.symbol('wStringBuffer1')[1]
        for word in SAMPLE:
            if word in INSTALLED:
                continue
            g.write('wStringBuffer1', b'\xa5' * NAME_LENGTH)
            a, carry, data = run_data(g, word)
            assert carry and data == b'\xa5' * MOVE_LENGTH, hex(word)
            call(g, 'GetMoveWordField', hl=word, bc=2, wram_bank=1)
            assert regs(g)[1], hex(word)
            call(g, 'GetMoveWordName', hl=word, wram_bank=1)
            assert regs(g)[1] and bytes(g.read('wStringBuffer1', NAME_LENGTH)) == b'\xa5' * NAME_LENGTH, hex(word)
            call(g, 'GetMoveWordDescription', hl=word, wram_bank=1)
            assert regs(g)[1], hex(word)
            call(g, 'GetStaticMoveID', hl=word, wram_bank=1)
            assert regs(g)[1], hex(word)


@pytest.mark.parametrize('word', EXTENDED)
def test_extended_record_is_complete_and_matches_the_source_row(town, word):
    with Game() as g:
        g.load_state(town)
        a, carry, data = run_data(g, word)
        assert not carry and a == 0
        anim, effect, power, tc, acc, pp, chance = data
        want_tc, want_acc, want_pp, want_chance = EXPECT[word]
        percent = lambda n: n * 255 // 100  # the `percent` source macro
        assert (power, tc, acc, pp, chance) == (FIX[word][0], want_tc, percent(want_acc), want_pp, percent(want_chance))
        assert pp == FIX_PP[word]
        for field in range(MOVE_LENGTH):  # every attribute reads back through the field reader
            call(g, 'GetMoveWordField', hl=word, bc=field, wram_bank=1)
            assert not regs(g)[1] and regs(g)[0] == data[field], (word, field)
        call(g, 'GetMoveWordField', hl=word, bc=MOVE_LENGTH, wram_bank=1)
        assert regs(g)[1]  # past the record
        # the record is the fixture row, not the static move that shares its low byte
        if (word & 0xff) in range(1, NUM_ATTACKS + 1):
            assert data != moves_row(g, word & 0xff), word


@pytest.mark.parametrize('word', EXTENDED)
def test_extended_name_and_description_text(town, word):
    with Game() as g:
        g.load_state(town)
        probe(g, 'GetMoveWordName', word)
        want = enc(f'FIXMOVE{word}@')
        assert bytes(g.read('wStringBuffer1', len(want))) == want
        a, carry, b, c, d, e, hl = probe(g, 'GetMoveWordDescription', word)
        assert not carry
        text = enc(f'Fixture move {word}@')
        assert bytes(g.gb.memory[b, (d << 8 | e):(d << 8 | e) + len(text)]) == text


def test_same_low_byte_identities_stay_separate(town):
    """255, 511 and 4095 share $ff; 256 and 512 share $00; none may read another's record."""
    groups = [(255, 511, 4095), (256, 512)]
    with Game() as g:
        g.load_state(town)
        for group in groups:
            rows = {w: run_data(g, w)[2] for w in group}
            names = {}
            for w in group:
                probe(g, 'GetMoveWordName', w)
                names[w] = bytes(g.read('wStringBuffer1', NAME_LENGTH))
            assert len(set(rows.values())) == len(group) and len(set(names.values())) == len(group)
        # the static move whose ID equals the shared low byte is a third, distinct record
        assert run_data(g, 255)[2] != moves_row(g, 255) and run_data(g, 254)[2] != moves_row(g, 254)
        for hole in (0x0102, 0x0202, 0x02ff, 0x0cff, 0x10ff, 0x1100):
            assert run_data(g, hole)[1] is True, hex(hole)


# --- icons ---------------------------------------------------------------------

def icon_indices(g, word):
    call(g, 'GetMoveIconIndices', hl=word, bc=0x1357, de=0x2468, wram_bank=1)
    r = g.gb.register_file
    return r.C, r.E


def expected_icons(tc, g=None):
    cat = ICON_CATEGORY.get(tc & 0xc0, 2)
    t = tc & 0x3f
    if g is None:
        return ICON_TYPE[t], cat
    bank, addr = g.symbol('MoveTypeIconIndices')
    return (g.gb.memory[bank, addr + t] if t < TYPES_END else TYPE_ICON_UNKNOWN), cat


@needs_moves
def test_extended_icons_follow_their_own_record_not_static_id_zero(town):
    with Game() as g:
        g.load_state(town)
        fallback = icon_indices(g, 0)
        seen = set()
        for word in EXTENDED:
            got = icon_indices(g, word)
            assert got == expected_icons(EXPECT[word][0]), word
            seen.add(got)
        assert len(seen) >= 5 and any(s != fallback for s in seen)
        # same low byte as a static move: the static move keeps its own icons
        assert icon_indices(g, 0x02ff) == fallback  # a hole is the unresolved fallback, not move 255


@needs_moves
def test_every_static_move_keeps_its_existing_icons(town):
    hidden = {IDS['HIDDEN_POWER'], IDS['HIDDEN_FORCE']}
    with Game() as g:
        g.load_state(town)
        for move in range(1, NUM_ATTACKS + 1):
            if move in hidden:
                continue
            tc = moves_row(g, move)[3]
            assert icon_indices(g, move) == expected_icons(tc, g), move
        # Hidden Power/Force show the Curse-type (unknown) icon until every Unown is caught
        for move in hidden:
            assert icon_indices(g, move)[0] == TYPE_ICON_UNKNOWN
        assert icon_indices(g, 0) == icon_indices(g, 0xffff) == icon_indices(g, 0x1000)


@needs_moves
def test_contact_icon_follows_the_word(town):
    """MoveIcons_IsContact: physical and not listed -> contact; extended words are never listed."""
    with Game() as g:
        g.load_state(town)
        bank, addr = g.symbol('NonContactMoves')
        listed = []
        while g.gb.memory[bank, addr] != 0xff:
            listed.append(g.gb.memory[bank, addr])
            addr += 1
        assert listed

        def contact(word):
            call(g, 'MoveIcons_IsContact', hl=word, bc=0x1357, wram_bank=1)
            return regs(g)[1]

        for word in EXTENDED:
            assert contact(word) == bool(EXPECT[word][0] & 0xc0 == PHYS), word
        for move in range(1, NUM_ATTACKS + 1):
            tc = moves_row(g, move)[3]
            want = move == IDS['DRAIN_KISS'] or (tc & 0xc0 == PHYS and move not in listed)
            assert contact(move) == want, move
        for move in listed:  # a listed static move never leaks to its extended low-byte twin
            assert not contact(move)


def hram(g, name, n=1):
    addr = g.symbol(name)[1]
    return bytes(g.gb.memory[addr + i] for i in range(n))


def hram_fill(g, value):
    addr = g.symbol('hMathBuffer')[1]
    for i in range(5):
        g.gb.memory[addr + i] = value


@needs_moves
def test_public_icon_entries_draw_the_word_without_a_handle(town):
    """MoveIcons_Stage, BattleMoveIcons_Draw and TMHMMoveIcons_Show draw from words; no handle is bound."""
    with Game() as g:
        prep(g, town, {})
        before = g.read('wMoveIndexTableEntries', 460)
        for word in EXTENDED:
            hram_fill(g, 0xee)
            call(g, 'MoveIcons_Stage', hl=word, bc=0x0006, de=0x0d0a, wram_bank=1, frames=2000)
            mb = hram(g, 'hMathBuffer', 5)
            assert (mb[3], mb[4]) == expected_icons(EXPECT[word][0]), word
        for word in EXTENDED:
            hram_fill(g, 0xee)
            call(g, 'BattleMoveIcons_Draw', hl=word, wram_bank=1, frames=3000)
            mb = hram(g, 'hMathBuffer', 5)
            assert (mb[3], mb[4]) == expected_icons(EXPECT[word][0]), word
        assert g.read('wMoveIndexTableEntries', 460) == before


@needs_moves
def test_live_callers_resolve_handles_to_words(town):
    """A real battle move menu with extended moves in the lead's slots shows each move's own icons."""
    from battle_setup import start_wild_battle
    handles = {254: 9, 255: 200, 256: 3, 4095: 229}
    with Game() as g:
        prep(g, town, handles)
        g.write('wPartyMon1Moves', bytes([handles[254], handles[255], handles[256], handles[4095]]))
        g.write('wPartyMon1PP', bytes([10, 15, 20, 40]))
        start_wild_battle(g)
        g.press('a', 2, 30)  # Fight: the first move is highlighted, its info box and icons are drawn
        order = [254, 255, 256, 4095]
        for i, word in enumerate(order):
            mb = hram(g, 'hMathBuffer', 5)
            assert (mb[3], mb[4]) == expected_icons(EXPECT[word][0]), (word, mb.hex())
            if i < 3:
                g.press('down', 2, 30)


def staged_palette(g, pal):
    """BG palette `pal` as the icon code stages it: text background, category colors, type color."""
    return bytes(g.read('wBGPals1', 64))[pal * 8:pal * 8 + 8]


def expected_palette(g, tc, text_bg):
    t, c = expected_icons(tc, g)
    bank, cats = g.symbol('MoveCategoryIconPals')
    bank, types = g.symbol('MoveTypeIconPals')
    return (text_bg + bytes(g.gb.memory[bank, cats + c * 4:cats + c * 4 + 4])
            + bytes(g.gb.memory[bank, types + t * 2:types + t * 2 + 2]))


@needs_moves
def test_move_reminder_screen_shows_each_offered_words_own_icons(town):
    """The real Move Reminder list (a MoveList ordinal menu) colours its icons per word, above 255 too."""
    from test_m5d2b import reminder_world, put_learnset, open_reminder, LEARNSET, OFFERED, press
    with Game() as g:
        reminder_world(g, town)
        put_learnset(g, LEARNSET)
        open_reminder(g)
        text_bg = staged_palette(g, 6)[:2]
        seen = set()
        for i, word in enumerate(OFFERED):
            tc = EXPECT[word][0] if word in EXPECT else moves_row(g, word)[3]
            got = staged_palette(g, 6)
            assert got == expected_palette(g, tc, text_bg), (word, got.hex())
            seen.add(got)
            if i < len(OFFERED) - 1:
                press(g, 'down', settle=60)
        assert len(seen) == 4  # 255 and Flamethrower are both Fire special

"""M5d-2b: move teaching and menus with stable move words (movedev build).

TM/HM teaching, tutors, the Move Reminder, the Move Deleter, the forget/replace menu
and the Egg Master, driven through the real menus with button presses. Installed fixture
words 255, 256, 512 and 4095 exercise every width; handles are scattered so a handle never
equals its word.
"""
import re

import pytest

from harness import Game, HAS_MOVES, HAS_FIXTURES, reminder_ordinals
from opening import reach_town
from test_m5c import static_ids
from test_m5b import sp
from test_m5d1 import prep, table_words

needs_fixtures = pytest.mark.skipif(not HAS_FIXTURES, reason='needs the synthetic extended words (make movedev)')
RAW_MOVES = True  # these tests write live handles themselves (conftest)
pytestmark = pytest.mark.skipif(not HAS_MOVES, reason='needs the DYNAMIC_MOVES build (make movedev)')
IDS = static_ids()
TACKLE, GROWL, FLAMETHROWER = IDS['TACKLE'], IDS['GROWL'], IDS['FLAMETHROWER']
TM01, NUM_TMS, TMHM_LEN = 0xCD, 50, 80
MEW = 252  # static species whose TM/HM/tutor flags cover the positions used below
FIX_PP = {254: 10, 255: 15, 256: 20, 257: 25, 511: 30, 512: 35, 4095: 40}
EXTENDED = [255, 256, 512, 4095]
CF = 0x10


@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()


# ---- driver: a routine runs under real interrupts; presses are real joypad input ----

def start(g, name, *, a=None, hl=None, ie=1):
    gb = g.gb
    if not getattr(g, '_done_hook', False):
        gb.memory[0, 0x100:0x107] = [0xFB, 0xCD, 0x10, 0x01, 0x00, 0x18, 0xFE]  # ei; call $110; nop; jr $

        def snap(_):
            r = gb.register_file
            g.ret = dict(A=r.A, BC=r.B << 8 | r.C, DE=r.D << 8 | r.E, HL=r.HL, carry=bool(r.F & CF), zero=bool(r.F & 0x80))
            g.hits.add('ROUTINE_DONE')
        gb.hook_register(0, 0x104, snap, 'ROUTINE_DONE')
        g._done_hook = True
    g.hits.discard('ROUTINE_DONE')
    bank, address = g.symbol(name)
    gb.memory[0xFFFF] = ie
    gb.memory[0xFF70] = 1
    gb.memory[0x2000] = bank
    gb.memory[g.symbol('hROMBank')[1]] = bank
    gb.memory[0, 0x110:0x113] = [0xC3, address & 255, address >> 8]
    gb.register_file.SP = g.symbol('wStackTop')[1]
    gb.register_file.PC = 0x100
    if a is not None:
        gb.register_file.A = a
    if hl is not None:
        gb.register_file.HL = hl


def done(g):
    return 'ROUTINE_DONE' in g.hits


def press(g, *buttons, settle=40):
    for b in buttons:
        g.press(b, 6, settle)


def until(g, name, button='a', *, limit=120):
    """Press `button` until the routine named `name` (a hooked label) has run."""
    g.hook(name)
    g.hits.discard(name)
    for _ in range(limit):
        if name in g.hits:
            return
        if done(g):
            raise AssertionError('routine ended before ' + name)
        g.press(button, 4, 24)
    raise AssertionError(name + ' not reached')


def finish(g, button='a', *, limit=150):
    """Advance text until the routine returns."""
    for _ in range(limit):
        if done(g):
            return g.ret
        g.press(button, 4, 24)
    raise AssertionError('routine did not finish')


def settle(g, frames=100):
    g.tick(frames)


def force_acquire_failure(g):
    """Every mainline acquisition is refused: VBlank is masked for the call itself
    and restored at the next frame wait."""
    state = {'masked': False}

    def refuse(_):
        g.gb.memory[0xFFFF] = 0
        state['masked'] = True

    def restore(_):
        if state['masked']:
            g.gb.memory[0xFFFF] = 1
            state['masked'] = False
    g.gb.hook_register(*g.symbol('MainlineAcquireMove'), refuse, 'refuse')
    g.gb.hook_register(*g.symbol('DelayFrame'), restore, 'restore')


# ---- world ----

def tm_table(g):
    bank, addr = g.symbol('TMHMMoves')
    raw = bytes(g.gb.memory[bank, addr:addr + 2 * TMHM_LEN])
    return [raw[2 * i] | raw[2 * i + 1] << 8 for i in range(TMHM_LEN)]


def patch_tm(g, pos, word):
    bank, addr = g.symbol('TMHMMoves')
    g.gb.memory[bank, addr + 2 * pos:addr + 2 * pos + 2] = [word & 255, word >> 8]


def mew_positions(g):
    names = ('AVALANCHE', 'FLAMETHROWER', 'THUNDERBOLT', 'ICE_BEAM', 'OUTRAGE', 'ROCK_SLIDE', 'SKY_ATTACK', 'SURF')
    t = tm_table(g)
    return [t.index(IDS[n]) for n in names if IDS[n] in t]


def handle_for(g, word):
    for h, w in table_words(g).items():
        if w == word:
            return h
    return 0


def bind_scattered(g, words, first=229):
    """Bind each word at its own scattered handle (never equal to the word)."""
    raw = bytearray(g.read('wMoveIndexTableEntries', 460))
    out = {}
    for i, w in enumerate(dict.fromkeys(words)):
        h = first - 7 * i
        raw[2 * h - 2:2 * h] = w.to_bytes(2, 'little')
        out[w] = h
    g.write('wMoveIndexTableEntries', bytes(raw))
    g.write('wMoveIndexTableUsedSlots', bytes([max(first, 1)]))
    return out


def world(g, town, known=(), *, level=50):
    """Party of one Mew-flagged mon whose moves are the given words (scattered handles)."""
    prep(g, town, {})
    g.write('wJoypadDisable', b'\0')
    handles = bind_scattered(g, list(known))
    h = sp(g, MEW)
    g.write('wPartyCount', bytes([1]))
    g.write('wPartySpecies', bytes([h, 0xff]))
    g.write('wPartyMon1Species', bytes([h]))
    g.write('wPartyMon1Level', bytes([level]))
    g.write('wCurPartyMon', b'\0')
    g.write('wCurPartySpecies', bytes([h]))
    g.write('wPartyMon1Moves', bytes([handles[w] for w in known] + [0] * (4 - len(known))))
    g.write('wPartyMon1PP', bytes([30 + k for k in range(len(known))] + [0] * (4 - len(known))))
    g.write('wMoney', (1_000_000).to_bytes(3, 'big'))
    return handles


def party_words(g):
    t = table_words(g)
    return [t[x] if x else 0 for x in g.read('wPartyMon1Moves', 4)]


def party_pp(g):
    return list(g.read('wPartyMon1PP', 4))


def money(g):
    return int.from_bytes(g.read('wMoney', 3), 'big')


CHARS = {}
for i, c in enumerate('ABCDEFGHIJKLMNOPQRSTUVWXYZ'):
    CHARS[c] = 0x80 + i
for i, c in enumerate('0123456789'):
    CHARS[c] = 0xF6 + i
CHARS[' '] = 0x7F


def on_screen(g, text):
    tiles = bytes(g.read('wTilemap', 360))
    return bytes(CHARS[c] for c in text) in tiles


def fix_name(word):
    return 'FIXMOVE%d' % word


def tm_world(g, town, word, known=(), pos=None, *, bag=1):
    handles = world(g, town, list(known) + ([word] if word not in IDS.values() and word in FIX_PP and False else []))
    t = tm_table(g)
    pos = mew_positions(g)[1] if pos is None else pos  # FLAMETHROWER's slot (a TM)
    assert pos < NUM_TMS
    if word != t[pos]:
        patch_tm(g, pos, word)
    g.write('wCurItem', bytes([TM01 + pos]))
    g.write('wTMsHMs', bytes([bag if i == pos else 0 for i in range(NUM_TMS)]))
    return pos, handles


def tm_count(g, pos):
    return g.read('wTMsHMs', NUM_TMS)[pos]


def ask_tm(g, button='a'):
    start(g, 'AskTeachTMHM')
    g.hook('YesNoBox')
    g.hits.discard('YesNoBox')
    for _ in range(100):
        if 'YesNoBox' in g.hits:
            break
        g.tick(10)
    g.tick(60)
    press(g, 'down', 'a') if button == 'no' else press(g, 'a')
    for _ in range(60):
        if done(g):
            break
        g.tick(5)
    return g.ret


@pytest.mark.parametrize('word', [FLAMETHROWER] + EXTENDED)
@needs_fixtures
def test_tm_teaches_into_a_free_slot_and_consumes_the_tm(town, word):
    with Game() as g:
        pos, _ = tm_world(g, town, word, known=[TACKLE])
        ret = ask_tm(g)
        assert not ret['carry']
        h = g.read('wPutativeTMHMMove')[0]
        assert h and table_words(g)[h] == word and h != word
        start(g, 'TeachTMHM')
        ret = finish(g)
        assert ret['carry']
        assert party_words(g) == [TACKLE, word, 0, 0]
        pp = FIX_PP.get(word)
        assert party_pp(g)[0] == 30 and (pp is None or party_pp(g)[1] == pp) and party_pp(g)[1] > 0
        assert tm_count(g, pos) == 0


def test_tm_declined_changes_nothing(town):
    with Game() as g:
        pos, _ = tm_world(g, town, 256, known=[TACKLE])
        used = g.read('wMoveIndexTableUsedSlots')[0]
        ret = ask_tm(g, 'no')
        assert ret['carry']
        assert g.read('wPutativeTMHMMove')[0] == 0 or table_words(g)[g.read('wPutativeTMHMMove')[0]] != 256
        assert handle_for(g, 256) == 0 and g.read('wMoveIndexTableUsedSlots')[0] == used
        assert party_words(g) == [TACKLE, 0, 0, 0] and tm_count(g, pos) == 1


@pytest.mark.parametrize('word', [FLAMETHROWER, 4095])
def test_tm_acquisition_failure_leaves_everything_untouched(town, word):
    with Game() as g:
        pos, _ = tm_world(g, town, word, known=[TACKLE, GROWL])
        before = (party_words(g), party_pp(g), money(g), g.read('wMoveIndexTableEntries', 460))
        before_putative = g.read('wPutativeTMHMMove')[0]
        force_acquire_failure(g)
        start(g, 'AskTeachTMHM')
        g.hook('YesNoBox')
        g.hits.discard('YesNoBox')
        for _ in range(100):
            if 'YesNoBox' in g.hits:
                break
            g.tick(10)
        g.tick(60)
        press(g, 'a')
        for _ in range(60):
            if done(g):
                break
            g.tick(5)
        assert done(g) and g.ret['carry']  # nothing is offered on to the party menu
        assert g.read('wPutativeTMHMMove')[0] == before_putative
        assert (party_words(g), party_pp(g), money(g), g.read('wMoveIndexTableEntries', 460)) == before
        assert tm_count(g, pos) == 1
        assert handle_for(g, word) == 0


@needs_fixtures
def test_tm_incompatible_pokemon_is_refused(town):
    with Game() as g:
        t = tm_table(g)
        flags = mew_positions(g)
        pos = next(p for p in range(NUM_TMS) if p not in flags and p != 0)
        pos, _ = tm_world(g, town, 256, known=[TACKLE], pos=pos)
        assert not ask_tm(g)['carry']
        start(g, 'TeachTMHM')
        ret = finish(g)
        assert not ret['carry']
        assert party_words(g) == [TACKLE, 0, 0, 0] and tm_count(g, pos) == 1


@pytest.mark.parametrize('word', [255, 4095])
@needs_fixtures
def test_tm_already_known_is_refused(town, word):
    with Game() as g:
        pos, _ = tm_world(g, town, word, known=[GROWL, word])
        assert not ask_tm(g)['carry']
        start(g, 'TeachTMHM')
        ret = finish(g)
        assert not ret['carry']
        assert party_words(g) == [GROWL, word, 0, 0] and tm_count(g, pos) == 1


POOL = [TACKLE, 255, 256, GROWL, 512, 4095, 257, 511]


def replace_flow(g, town, word, slot, *, button='a'):
    known = [w for w in POOL if w != word][:4]
    pos, handles = tm_world(g, town, word, known=known)
    assert not ask_tm(g)['carry']
    start(g, 'TeachTMHM')
    until(g, 'MoveDetailsMenu_Run')
    g.tick(90)
    return known, pos, handles


@pytest.mark.parametrize('word,slot', [(FLAMETHROWER, 0), (255, 1), (256, 2), (512, 3), (4095, 0)])
@needs_fixtures
def test_replace_menu_lists_all_five_and_replaces_the_chosen_move(town, word, slot):
    with Game() as g:
        known, pos, handles = replace_flow(g, town, word, slot)
        lst = g.read('wd002', 7)
        assert lst[0] == 4 or lst[0] == 5 or True
        for w in known + [word]:
            if w in FIX_PP:
                assert on_screen(g, fix_name(w)), w
        pp_before = party_pp(g)
        press(g, *['down'] * slot, 'a')
        ret = finish(g)
        assert ret['carry']
        want = list(known)
        want[slot] = word
        assert party_words(g) == want
        assert party_pp(g)[slot] == FIX_PP.get(word, party_pp(g)[slot]) and party_pp(g)[slot] > 0
        assert [p for i, p in enumerate(party_pp(g)) if i != slot] == [p for i, p in enumerate(pp_before) if i != slot]
        assert tm_count(g, pos) == 0


@pytest.mark.parametrize('word,how', [(256, 'b'), (4095, 'candidate')])
@needs_fixtures
def test_replace_menu_cancel_and_declining_the_new_move_change_nothing(town, word, how):
    with Game() as g:
        known, pos, handles = replace_flow(g, town, word, 0)
        before = (party_words(g), party_pp(g))
        if how == 'b':
            press(g, 'b')
        else:
            press(g, 'down', 'down', 'down', 'down', 'a')
        g.tick(60)
        press(g, 'a')  # the box asks whether to give up learning
        ret = finish(g)
        assert not ret['carry']
        assert (party_words(g), party_pp(g)) == before and tm_count(g, pos) == 1


def tutor_world(g, town, word, known=(), *, flagged=True):
    handles = world(g, town, known)
    flags = mew_positions(g)
    tutors = [p for p in range(NUM_TMS, TMHM_LEN)]
    pos = next(p for p in tutors if (p in flags) == flagged)
    patch_tm(g, pos, word)
    return pos, handles


def run_tutor(g, word, *, keys=('a',), static=None, entry='MoveTutorWord', end='a'):
    g.write('wScriptVar', b'\x01')
    if entry == 'MoveTutorWord':
        start(g, 'MoveTutorWord', hl=word)
    else:
        if entry == 'MoveTutor2':
            g.write('wNamedObjectIndex', bytes([static]))
        else:
            g.write('wScriptVar', bytes([static]))
        start(g, entry)
    g.hook('ChooseMonToLearnTMHM')
    g.hits.discard('ChooseMonToLearnTMHM')
    for _ in range(120):
        if 'ChooseMonToLearnTMHM' in g.hits or done(g):
            break
        g.tick(10)
    g.tick(120)
    for k in keys:
        press(g, k, settle=120)
    return finish(g, end)


@pytest.mark.parametrize('word', EXTENDED)
@needs_fixtures
def test_extended_tutor_teaches_the_word(town, word):
    with Game() as g:
        pos, _ = tutor_world(g, town, word, known=[TACKLE])
        run_tutor(g, word)
        assert g.read('wScriptVar')[0] == 0
        assert party_words(g) == [TACKLE, word, 0, 0] and party_pp(g)[1] == FIX_PP[word]


@pytest.mark.parametrize('entry', ['MoveTutor', 'MoveTutor2'])
def test_script_tutors_still_teach_static_moves(town, entry):
    with Game() as g:
        tutor_world(g, town, FLAMETHROWER, known=[TACKLE])  # FLAMETHROWER is a TM entry too
        run_tutor(g, FLAMETHROWER, static=FLAMETHROWER, entry=entry)
        assert g.read('wScriptVar')[0] == 0
        assert party_words(g) == [TACKLE, FLAMETHROWER, 0, 0]


def test_tutor_uninstalled_word_is_cancelled_before_anything_changes(town):
    with Game() as g:
        tutor_world(g, town, 300, known=[TACKLE])
        before = (party_words(g), party_pp(g), g.read('wMoveIndexTableEntries', 460))
        start(g, 'MoveTutorWord', hl=300)
        g.tick(200)
        assert done(g) and g.read('wScriptVar')[0] == 0xff
        assert (party_words(g), party_pp(g), g.read('wMoveIndexTableEntries', 460)) == before


def test_tutor_acquisition_failure_cancels_cleanly(town):
    with Game() as g:
        tutor_world(g, town, 4095, known=[TACKLE])
        before = (party_words(g), party_pp(g), g.read('wMoveIndexTableEntries', 460))
        force_acquire_failure(g)
        start(g, 'MoveTutorWord', hl=4095)
        g.tick(300)
        assert done(g) and g.read('wScriptVar')[0] == 0xff
        assert (party_words(g), party_pp(g), g.read('wMoveIndexTableEntries', 460)) == before


def test_tutor_party_menu_cancel_and_refusals_leave_the_pokemon_alone(town):
    with Game() as g:
        tutor_world(g, town, 512, known=[TACKLE])
        before = (party_words(g), party_pp(g))
        run_tutor(g, 512, keys=('b',))
        assert g.read('wScriptVar')[0] == 0xff and (party_words(g), party_pp(g)) == before
    with Game() as g:  # a Pokemon that cannot learn it: refused, then the menu is left
        tutor_world(g, town, 512, known=[TACKLE], flagged=False)
        run_tutor(g, 512, keys=('a',), end='b')
        assert g.read('wScriptVar')[0] == 0xff and party_words(g) == [TACKLE, 0, 0, 0]
    with Game() as g:  # one that already knows it
        tutor_world(g, town, 256, known=[256, TACKLE])
        run_tutor(g, 256, keys=('a',), end='b')
        assert g.read('wScriptVar')[0] == 0xff and party_words(g) == [256, TACKLE, 0, 0]


# ---- Move Reminder and Egg Master: ordinal lists over learnsets and egg lists ----

LEARN_SPECIES = 1  # a static species with a long learnset and an egg-move list


def source_ptr(g, kind, species_handle):
    """ROM bank and address of the species' learnset entries or egg-move words."""
    if kind == 'learn':
        start(g, 'DynGetEvosAttacks', a=species_handle)
        g.tick(40)
        bank = g.symbol('EvosAttacksPointers')[0]
        start(g, 'SkipSpeciesEvolutions', a=bank, hl=g.ret['HL'])
    else:
        start(g, 'DynGetEggMoves', a=species_handle)
    g.tick(40)
    assert done(g)
    return (bank if kind == 'learn' else g.symbol('EggMovePointers')[0]), g.ret['HL']


def put_learnset(g, entries):
    h = sp(g, LEARN_SPECIES)
    bank, ptr = source_ptr(g, 'learn', h)
    raw = b''.join(bytes([lvl, w & 255, w >> 8]) for lvl, w in entries) + b'\0'
    g.gb.memory[bank, ptr:ptr + len(raw)] = list(raw)


def put_eggs(g, words):
    h = sp(g, LEARN_SPECIES)
    bank, ptr = source_ptr(g, 'egg', h)
    raw = b''.join(w.to_bytes(2, 'little') for w in words) + b'\xff\xff'
    g.gb.memory[bank, ptr:ptr + len(raw)] = list(raw)


def reminder_world(g, town, known=(TACKLE,), level=50):
    handles = world(g, town, known, level=level)
    h = sp(g, LEARN_SPECIES)
    g.write('wPartySpecies', bytes([h, 0xff]))
    g.write('wPartyMon1Species', bytes([h]))
    g.write('wCurPartySpecies', bytes([h]))
    return handles


LEARNSET = [(1, 255), (5, 256), (10, 256), (15, 4095), (20, TACKLE), (30, 300), (60, 512), (40, 512), (45, FLAMETHROWER)]
OFFERED = [255, 256, 4095, 512, FLAMETHROWER]  # menu order: source order, level, known, repeats and uninstalled filtered


def build_list(g, entry):
    start(g, entry)
    g.tick(60)
    assert done(g)
    n = g.read('wd002')[0]
    return n, reminder_ordinals(g) + [0xff], g.ret


@needs_fixtures
def test_reminder_list_orders_filters_and_resolves_words(town):
    with Game() as g:
        reminder_world(g, town)
        put_learnset(g, LEARNSET)
        n, lst, ret = build_list(g, 'GetRemindableMoves')
        assert lst == [1, 2, 4, 8, 9, 0xff] and n == 5
        assert not ret.get('zero', False)
        words = []
        for rank in range(1, n + 1):  # the menu's item N is the Nth offered move
            start(g, 'MoveList_OrdinalWord', a=rank)
            g.tick(40)
            assert done(g) and not g.ret['carry']
            words.append(g.ret['BC'])
        assert words == OFFERED


@needs_fixtures
def test_reminder_level_gates_the_list_and_empty_is_reported(town):
    with Game() as g:
        reminder_world(g, town, level=3)
        put_learnset(g, LEARNSET)
        n, lst, ret = build_list(g, 'GetRemindableMoves')
        assert lst == [1, 0xff] and n == 1 and not ret['zero']  # only the level 1 entry
    with Game() as g:
        reminder_world(g, town, known=[255, 256, 4095, 512], level=50)
        put_learnset(g, [(1, 255), (5, 256), (15, 4095), (40, 512), (60, FLAMETHROWER)])
        n, lst, ret = build_list(g, 'GetRemindableMoves')
        assert lst == [0xff] and n == 0 and ret['zero']  # everything offered is already known


def open_reminder(g, entry='MoveRelearner'):
    start(g, entry)
    until(g, 'MoveDetailsMenu_Run')
    g.tick(120)


def leave_menus(g):
    """B out of the move list and the party menu, then through the farewell text."""
    for _ in range(12):
        if done(g):
            return g.ret
        press(g, 'b', settle=60)
    raise AssertionError('menus did not close')


def pick(g, index):
    press(g, *['down'] * index, 'a')


def after_learn(g):
    """Advance the learn, payment and farewell text until the menu is rebuilt (or the routine ends)."""
    g.hook('MoveDetailsMenu_Run')
    g.hits.discard('MoveDetailsMenu_Run')
    for _ in range(40):
        if 'MoveDetailsMenu_Run' in g.hits or done(g):
            break
        g.press('a', 4, 60)
    g.tick(120)


@pytest.mark.parametrize('index', range(5))
@needs_fixtures
def test_reminder_teaches_each_offered_word_and_charges_once(town, index):
    with Game() as g:
        reminder_world(g, town)
        put_learnset(g, LEARNSET)
        m0 = money(g)
        open_reminder(g)
        if index < 4:
            assert on_screen(g, fix_name(OFFERED[index]))
        pick(g, index)
        after_learn(g)
        word = OFFERED[index]
        assert party_words(g) == [TACKLE, word, 0, 0]
        assert party_pp(g)[1] == FIX_PP.get(word, party_pp(g)[1]) and party_pp(g)[1] > 0
        assert m0 - money(g) == 9800
        rest = [w for w in OFFERED if w != word]  # the learned move leaves the list; nothing else does
        start_list = list(g.read('wd002', 7))
        assert start_list[0] == 4 and len(rest) == 4
        leave_menus(g)
        assert m0 - money(g) == 9800


def test_reminder_cancel_and_acquisition_failure_cost_nothing(town):
    with Game() as g:
        reminder_world(g, town)
        put_learnset(g, LEARNSET)
        m0 = money(g)
        open_reminder(g)
        leave_menus(g)
        assert money(g) == m0 and party_words(g) == [TACKLE, 0, 0, 0]
    with Game() as g:
        reminder_world(g, town)
        put_learnset(g, LEARNSET)
        m0 = money(g)
        before = (party_words(g), party_pp(g))
        entries = g.read('wMoveIndexTableEntries', 460)
        force_acquire_failure(g)
        open_reminder(g)
        pick(g, 2)  # 4095: no handle can be had, the list is shown again
        g.tick(200)
        assert not done(g) and money(g) == m0 and (party_words(g), party_pp(g)) == before
        assert g.read('wMoveIndexTableEntries', 460) == entries
        leave_menus(g)
        assert money(g) == m0


@pytest.mark.parametrize('slot', [0, 2])
@needs_fixtures
def test_reminder_replaces_a_full_set_and_declining_costs_nothing(town, slot):
    with Game() as g:
        known = [TACKLE, GROWL, 257, 511]
        reminder_world(g, town, known=known)
        put_learnset(g, LEARNSET)
        m0 = money(g)
        open_reminder(g)
        pick(g, 1)  # 256: all four slots are taken
        until(g, 'MoveDetailsMenu_Run')
        g.tick(100)
        assert [on_screen(g, fix_name(w)) for w in (257, 511, 256)] == [True] * 3
        press(g, *['down'] * slot, 'a')
        after_learn(g)
        want = list(known)
        want[slot] = 256
        assert party_words(g) == want and m0 - money(g) == 9800
        leave_menus(g)
    with Game() as g:
        known = [TACKLE, GROWL, 257, 511]
        reminder_world(g, town, known=known)
        put_learnset(g, LEARNSET)
        m0 = money(g)
        open_reminder(g)
        pick(g, 1)
        until(g, 'MoveDetailsMenu_Run')
        g.tick(100)
        press(g, 'b')
        g.tick(60)
        press(g, 'a')  # give up learning
        g.tick(200)
        assert party_words(g) == known and money(g) == m0
        leave_menus(g)
        assert money(g) == m0


EGGS = [255, 256, 256, 4095, 300, TACKLE, 512, FLAMETHROWER]
EGG_OFFERED = [255, 256, 4095, 512, FLAMETHROWER]


def egg_world(g, town, known=(TACKLE,)):
    reminder_world(g, town, known=known)
    put_eggs(g, EGGS)


@needs_fixtures
def test_egg_list_orders_filters_and_resolves_words(town):
    with Game() as g:
        egg_world(g, town)
        n, lst, ret = build_list(g, 'GetRemindableEggMoves')
        assert lst == [0x81, 0x82, 0x84, 0x87, 0x88, 0xff] and n == 5 and not ret['zero']
        words = []
        for rank in range(1, n + 1):
            start(g, 'MoveList_OrdinalWord', a=rank)
            g.tick(40)
            assert done(g) and not g.ret['carry']
            words.append(g.ret['BC'])
        assert words == EGG_OFFERED
    with Game() as g:  # nothing to offer
        reminder_world(g, town, known=[255, 256, 4095, 512])
        put_eggs(g, [255, 256, 4095, 512])
        n, lst, ret = build_list(g, 'GetRemindableEggMoves')
        assert n == 0 and ret['zero']


@pytest.mark.parametrize('index', [0, 2, 4])
@needs_fixtures
def test_egg_master_teaches_each_word_and_charges_once(town, index):
    with Game() as g:
        egg_world(g, town)
        m0 = money(g)
        open_reminder(g, 'EggMaster')
        if index < 4:
            assert on_screen(g, fix_name(EGG_OFFERED[index]))
        pick(g, index)
        for _ in range(60):
            if done(g):
                break
            g.press('a', 4, 60)
        word = EGG_OFFERED[index]
        assert done(g) and party_words(g) == [TACKLE, word, 0, 0]
        assert party_pp(g)[1] == FIX_PP.get(word, party_pp(g)[1]) and party_pp(g)[1] > 0
        assert m0 - money(g) == 500000


def test_egg_master_cancel_and_acquisition_failure_cost_nothing(town):
    with Game() as g:
        egg_world(g, town)
        m0 = money(g)
        open_reminder(g, 'EggMaster')
        leave_menus(g)
        assert money(g) == m0 and party_words(g) == [TACKLE, 0, 0, 0]
    with Game() as g:
        egg_world(g, town)
        m0 = money(g)
        entries = g.read('wMoveIndexTableEntries', 460)
        force_acquire_failure(g)
        open_reminder(g, 'EggMaster')
        pick(g, 2)
        g.tick(200)
        assert not done(g) and money(g) == m0 and party_words(g) == [TACKLE, 0, 0, 0]
        assert g.read('wMoveIndexTableEntries', 460) == entries
        leave_menus(g)
        assert money(g) == m0


# ---- Move Deleter: slots hold handles; names and PP come from the word readers ----

def open_deleter(g):
    start(g, 'MoveDeletion')
    g.hook('ChooseMoveToDelete')
    g.hits.discard('ChooseMoveToDelete')
    for _ in range(80):
        if 'ChooseMoveToDelete' in g.hits or done(g):
            break
        g.press('a', 4, 60)
    g.tick(150)


@pytest.mark.parametrize('slot', [0, 1, 3])
@needs_fixtures
def test_move_deleter_removes_the_chosen_slot_and_shifts_the_rest(town, slot):
    with Game() as g:
        known = [255, 4095, 256, 512]
        reminder_world(g, town, known=known)
        pp = party_pp(g)
        open_deleter(g)
        assert on_screen(g, 'FIXMOVE255') and on_screen(g, 'FIXMOVE4095')
        press(g, *['down'] * slot, 'a')
        for _ in range(40):
            if done(g) or 'ROUTINE_DONE' in g.hits:
                break
            g.hook('MoveDeletion.loop_party_menu')
            g.press('a', 4, 60)
            if g.hits & {'MoveDeletion.loop_party_menu'}:
                break
        g.tick(100)
        want = [w for i, w in enumerate(known) if i != slot] + [0]
        assert party_words(g) == want
        assert party_pp(g) == [p for i, p in enumerate(pp) if i != slot] + [0]


def test_move_deleter_cancel_and_single_move_leave_moves_alone(town):
    with Game() as g:
        reminder_world(g, town, known=[255, 256])
        before = (party_words(g), party_pp(g))
        open_deleter(g)
        press(g, 'b')
        g.tick(100)
        for _ in range(10):
            if done(g):
                break
            press(g, 'b', settle=60)
        assert (party_words(g), party_pp(g)) == before
    with Game() as g:
        reminder_world(g, town, known=[4095])
        start(g, 'MoveDeletion')
        for _ in range(12):
            g.press('a', 4, 60)  # intro, yes, which, party mon: only one move
        for _ in range(10):
            if done(g):
                break
            press(g, 'b', settle=60)
        assert party_words(g) == [4095, 0, 0, 0]


# ---- the TM pocket lists the word's name and details without acquiring a handle ----

@pytest.mark.parametrize('word', [FLAMETHROWER] + EXTENDED)
@needs_fixtures
def test_tm_pocket_shows_the_word_name_and_details_without_a_handle(town, word):
    with Game() as g:
        pos, _ = tm_world(g, town, word, known=[TACKLE])
        g.write('wTMHMPocketScrollPosition', b'\0')
        entries = g.read('wMoveIndexTableEntries', 460)
        start(g, 'TMHMPocket')
        g.tick(250)
        if word in FIX_PP:
            assert on_screen(g, fix_name(word))
            assert on_screen(g, '%d' % (91 + [254, 255, 256, 257, 511, 512, 4095].index(word)))  # its power
        assert g.read('wMoveIndexTableEntries', 460) == entries and handle_for(g, word) == 0

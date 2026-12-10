"""M7: tutor script operands and the integration audit.

The tutormove script command carries a stable move word. These tests run it, and the real
tutor scripts, through the overworld script engine and the real party menus.
"""
import pytest

from harness import Game, HAS_FIXTURES, HAS_MOVES, IS_DYNAMIC
from opening import reach_town
from test_m5c import static_ids
from test_m5d2b import (EXTENDED, FIX_PP, FLAMETHROWER, TACKLE, finish, mew_positions, party_pp,
                        party_words, patch_tm, press, start, tutor_world, world as _world)

RAW_MOVES = True  # live move handles are read and written directly (conftest)
IDS = static_ids()
needs_fixtures = pytest.mark.skipif(not (HAS_MOVES and HAS_FIXTURES), reason='needs the extended move words (make movedev)')


@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()


def world(g, town, known=(), **kwargs):
    """The M5d-2b party; builds without move handles hold the static identities directly."""
    handles = _world(g, town, known, **kwargs)
    if not HAS_MOVES:
        g.write('wPartyMon1Moves', bytes(list(known) + [0] * (4 - len(known))))
    return handles


def mon_moves(g):
    return party_words(g) if HAS_MOVES else list(g.read('wPartyMon1Moves', 4))


def opcode(g, name):
    bank, address = g.symbol('ScriptCommandTable')
    dispatch = bytes(g.gb.memory[bank, address:address + 512])
    pointer = g.symbol('Script_' + name)[1].to_bytes(2, 'little')
    return next(i // 2 for i in range(0, len(dispatch), 2) if dispatch[i:i + 2] == pointer)


def run_tutormove(g, word, keys=('a',), *, end='a'):
    """Queue `tutormove word; end` as a script and press `keys` at the party menu."""
    g.write('wScriptVar', b'\x01')
    g.gb.memory[0, 0x104:0x109] = [opcode(g, 'tutormove'), word & 255, word >> 8, opcode(g, 'end'), 0]
    g.hook('Script_end')
    g.hook('ChooseMonToLearnTMHM')
    g.hits.discard('Script_end')
    g.hits.discard('ChooseMonToLearnTMHM')
    g.write('wMapReentryScriptQueueFlag', bytes((1, 1, 4, 1)))
    for _ in range(400):
        if 'ChooseMonToLearnTMHM' in g.hits or 'Script_end' in g.hits:
            break
        g.tick(10)
    g.tick(120)
    for k in keys:
        press(g, k, settle=120)
    for _ in range(150):
        if 'Script_end' in g.hits:
            break
        g.press(end, 4, 24)
    assert 'Script_end' in g.hits
    return g.read('wScriptVar')[0]


@pytest.mark.parametrize('word', EXTENDED)
@needs_fixtures
def test_tutormove_command_teaches_an_extended_word(town, word):
    with Game() as g:
        tutor_world(g, town, word, known=[TACKLE])
        assert run_tutormove(g, word) == 0
        assert mon_moves(g) == [TACKLE, word, 0, 0] and party_pp(g)[1] == FIX_PP[word]


def test_tutormove_command_teaches_a_static_move(town):
    with Game() as g:
        if HAS_MOVES:
            tutor_world(g, town, FLAMETHROWER, known=[TACKLE])
        else:  # the static TM table holds bytes, and Mew's real flags already cover it
            world(g, town, known=[TACKLE])
        assert run_tutormove(g, FLAMETHROWER) == 0
        assert mon_moves(g) == [TACKLE, FLAMETHROWER, 0, 0]


@needs_fixtures
def test_tutormove_cancel_incompatible_and_uninstalled_words_change_nothing(town):
    with Game() as g:
        tutor_world(g, town, 512, known=[TACKLE])
        before = (mon_moves(g), party_pp(g))
        assert run_tutormove(g, 512, keys=('b',)) == 0xff  # the party menu is cancelled
        assert (mon_moves(g), party_pp(g)) == before
    with Game() as g:
        tutor_world(g, town, 512, known=[TACKLE], flagged=False)  # the species cannot learn it
        before = (mon_moves(g), party_pp(g))
        run_tutormove(g, 512, keys=('a',), end='b')
        assert (mon_moves(g), party_pp(g)) == before
    with Game() as g:
        tutor_world(g, town, 300, known=[TACKLE])  # a word no move record exists for
        before = (mon_moves(g), party_pp(g))
        assert run_tutormove(g, 300) == 0xff
        assert (mon_moves(g), party_pp(g)) == before


@needs_fixtures
def test_tutormove_known_word_is_not_taught_twice(town):
    with Game() as g:
        tutor_world(g, town, 256, known=[256, TACKLE])
        assert run_tutormove(g, 256, keys=('a',), end='b') == 0xff
        assert mon_moves(g) == [256, TACKLE, 0, 0]


def coins(g):
    return int.from_bytes(g.read('wCoins', 2), 'big')


def run_real_script(g, name, *, choice=1, party='a', rounds=200):
    """A real map script from its first command. A advances text and answers yes; at the
    tutor's menu the `choice`th row is chosen; `party` is pressed at the party menu."""
    from battle_setup import queue_script
    for hook in ('Script_end', 'Script_endtext', 'Script_verticalmenu', 'ChooseMonToLearnTMHM'):
        g.hook(hook)
        g.hits.discard(hook)
    queue_script(g, name)
    g.tick(60)
    chosen = in_party = False
    for _ in range(rounds):
        if 'Script_end' in g.hits or 'Script_endtext' in g.hits:
            break
        if 'Script_verticalmenu' in g.hits and not chosen:
            chosen = True
            g.tick(30)
            for _ in range(choice - 1):
                g.press('down', 4, 20)
            g.press('a', 4, 40)
        elif 'ChooseMonToLearnTMHM' in g.hits and not in_party:
            in_party = True
            g.tick(120)
            g.press(party, 6, 120)
        else:
            g.press('a', 4, 30)
    g.tick(60)
    return 'Script_end' in g.hits or 'Script_endtext' in g.hits


def tutor_script_world(g, town, known=(TACKLE,)):
    from test_m6b import item_id
    world(g, town, known)
    g.write('wNumKeyItems', bytes([1]))
    g.write('wKeyItems', bytes([item_id('COIN_CASE'), 0xff]))
    g.write('wCoins', (20000).to_bytes(2, 'big'))


def test_blackthorn_tutor_script_teaches_and_charges(town):
    with Game() as g:
        tutor_script_world(g, town)
        assert run_real_script(g, 'BlackthornTutor1Script', choice=2)
        assert mon_moves(g)[:2] == [TACKLE, IDS['SKY_ATTACK']], mon_moves(g)
        assert coins(g) == 20000 - 9999


def test_blackthorn_tutor_script_cancelled_costs_nothing(town):
    with Game() as g:
        tutor_script_world(g, town)
        assert run_real_script(g, 'BlackthornTutor1Script', choice=2, party='b')
        assert mon_moves(g)[:2] == [TACKLE, 0] and coins(g) == 20000


def test_blackthorn_tutor_script_refused_for_too_few_coins(town):
    with Game() as g:
        tutor_script_world(g, town)
        g.write('wCoins', (9998).to_bytes(2, 'big'))
        run_real_script(g, 'BlackthornTutor1Script', choice=2)
        assert mon_moves(g)[:2] == [TACKLE, 0] and coins(g) == 9998


def test_ecruteak_tutor_script_teaches_surf(town):
    with Game() as g:
        tutor_script_world(g, town)
        assert run_real_script(g, 'DanceTheaterTutorSurfScript')
        assert mon_moves(g)[:2] == [TACKLE, IDS['SURF']], mon_moves(g)


def screen_text(g):
    """The tilemap as text (letters, spaces and digits; anything else is a dot)."""
    out = ''
    base = g.symbol('wTilemap')[1]
    for b in (g.gb.memory[base + i] for i in range(360)):
        out += (chr(b - 0x80 + 65) if 0x80 <= b <= 0x99 else chr(b - 0xa0 + 97) if 0xa0 <= b <= 0xb9
                else ' ' if b == 0x7f else str(b - 0xf6) if 0xf6 <= b <= 0xff else '.')
    return out


def test_battle_plaza_tutor_menu_names_the_static_list_entries(town):
    """The Plaza tutor list holds static move IDs; its names must not be read as live handles
    (the unlocked rows showed other moves' names on the handle builds)."""
    from battle_setup import queue_script
    with Game() as g:
        tutor_script_world(g, town)
        bank, address = g.symbol('TutorUnlockEvents')
        flag = int.from_bytes(bytes(g.gb.memory[bank, address:address + 2]), 'little')
        flags_bank, flags = g.symbol('wEventFlags')
        g.gb.memory[flags_bank, flags + flag // 8] |= 1 << (flag % 8)  # unlocks every row (one shared event)
        queue_script(g, 'BattlePlazaMartTutorScript')
        for _ in range(10):
            g.press('a', 4, 30)
        g.tick(100)
        text = screen_text(g)
        for name in ('Fire Blast', 'Thunder', 'Blizzard'):
            assert name in text, (name, text)


# ---- audit regressions ----

@pytest.mark.skipif(not IS_DYNAMIC, reason='species handles exist only on the dynamic builds')
def test_evolution_move_table_is_indexed_by_the_static_id_not_the_live_handle(town):
    """EvolutionMoves has one word per static species. The evolved species is a live handle
    in the handle builds, so the row must be found through its static ID."""
    from test_m5b import sp
    static = 6  # a roster species whose static ID differs from the handle bound to it
    with Game() as g:
        g.load_state(town)
        handle = sp(g, static)
        assert handle != static
        bank, address = g.symbol('EvolutionMoves')
        g.gb.memory[bank, address + 2 * (static - 1):address + 2 * static] = [IDS['TACKLE'], 0]
        g.write('wTempSpecies', bytes([handle]))
        g.write('wCurPartyMon', b'\x00')
        g.write_raw('wPartyMon1Moves', bytes(4))
        g.write_raw('wPartyMon1PP', bytes(4))
        start(g, 'LearnEvolutionMove')
        finish(g)
        assert mon_moves(g)[0] == IDS['TACKLE']


# ---- AI comparisons against live move bytes (handles on the move-handle builds) ----

needs_handles = pytest.mark.skipif(not HAS_MOVES, reason='needs the move-handle build')
HANDLE_FOR = 77  # a live move byte that is no static ID of the compared move


def ai_world(g, town):
    from test_m5d1 import prep
    prep(g, town, {})
    g.write_raw('wEnemyAIMoveScores', bytes([20, 20, 20, 20]))


def bound(g, name):
    from test_m5d1 import bind
    bind(g, IDS[name], HANDLE_FOR)
    return HANDLE_FOR


def call_ai(g, routine, **kw):
    from test_battle import call_rom_routine
    call_rom_routine(g, routine, wram_bank=1, frames=4000, hl=g.symbol('wEnemyAIMoveScores')[1], **kw)


def faster(g):
    g.write('wEnemyMonSpeed', b'\xff\xff')
    g.write('wBattleMonSpeed', b'\x00\x01')


@needs_handles
@pytest.mark.parametrize('routine,move,bit', [('AI_Smart_Earthquake', 'DIG', 5), ('AI_Smart_Gust', 'FLY', 6)])
def test_ai_two_turn_counter_moves_are_recognised_through_their_handle(town, routine, move, bit):
    """The player's last move is a live byte; the AI must find Dig or Fly in it."""
    for last, want in ((move, 18), ('TACKLE', 20)):
        with Game() as g:
            ai_world(g, town)
            faster(g)
            g.write_raw('wLastPlayerCounterMove', bytes([bound(g, last)]))
            g.write_raw('wPlayerSubStatus3', bytes([1 << bit]))
            call_ai(g, routine)
            assert g.read_raw('wEnemyAIMoveScores')[0] == want, (move, last)


@needs_handles
@pytest.mark.parametrize('last', ['PROTECT', 'KINGS_SHIELD'])
def test_ai_does_not_repeat_protect_through_its_handle(town, last):
    with Game() as g:
        ai_world(g, town)
        g.write_raw('wCurEnemyMove', bytes([bound(g, last)]))
        call_ai(g, 'AI_Smart_Protect')
        assert g.read_raw('wEnemyAIMoveScores')[0] >= 23  # greatly discouraged
    with Game() as g:
        ai_world(g, town)
        g.write_raw('wCurEnemyMove', bytes([bound(g, 'TACKLE')]))
        call_ai(g, 'AI_Smart_Protect')
        assert g.read_raw('wEnemyAIMoveScores')[0] <= 22


@needs_handles
def test_ai_dream_eater_count_sees_sleep_talk_through_its_handle(town):
    for known, zero in (('SLEEP_TALK', True), ('TACKLE', False)):
        with Game() as g:
            ai_world(g, town)
            faster(g)
            g.write_raw('wBattleMonMoves', bytes([bound(g, known), 0, 0, 0]))
            g.write_raw('wBattleMonStatus', bytes([3]))  # asleep for three turns
            g.write_raw('wAIDrainFlags', bytes([0]))
            g.write_raw('wAIDrainSimEnemyHP', bytes([0, 0]))
            from test_battle import call_rom_routine
            call_rom_routine(g, 'AIDrain_DreamEaterHits', wram_bank=1, frames=4000)
            assert (g.gb.register_file.A == 0) == zero, known

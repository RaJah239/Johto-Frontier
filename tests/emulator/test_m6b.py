"""M6b: Move Reminder / Egg Master capacity and word identity (movedev build).

The list is streamed: wd002 holds a count, the source kind and a bitmap of the offered
source entries (up to 250); the menu's item N is the Nth offered move and its word is
read from ROM when shown or chosen. A source that cannot be shown whole is refused, never
cut. Everything runs through the real routines and menus.
"""
import pytest

from harness import Game, HAS_MOVES, HAS_FIXTURES, reminder_ordinals
from test_m5d2b import (town, start, done, press, reminder_world, put_learnset, put_eggs,
                        open_reminder, leave_menus, after_learn, party_words, party_pp, money,
                        on_screen, fix_name, FIX_PP, TACKLE)

needs_fixtures = pytest.mark.skipif(not HAS_FIXTURES, reason='needs the synthetic extended words (make movedev)')
RAW_MOVES = True
pytestmark = pytest.mark.skipif(not HAS_MOVES, reason='needs the DYNAMIC_MOVES build (make movedev)')
EXT = [254, 255, 256, 257, 511, 512, 4095]
STATIC = [w for w in range(1, 254) if w != TACKLE]
CAP = 250  # source entries, and so offered moves


def words(n, ext_at=()):
    """n distinct installed words; the extended ones sit at the given 0-based positions."""
    out = list(STATIC[:n])
    for pos, w in zip(ext_at, EXT):
        out[pos] = w
    assert len(set(out)) == n and TACKLE not in out
    return out


def entries(ws, level=1):
    return [(level, w) for w in ws]


def build(g, entry, limit=4000):
    """Run a list builder; returns (offered count, source ordinals, return registers, frames)."""
    start(g, entry)
    frames = 0
    while not done(g):
        g.tick(10)
        frames += 10
        assert frames < limit, 'list build did not finish'
    return g.read('wd002')[0], reminder_ordinals(g), g.ret, frames


def resolve(g, n):
    """The words of menu items 1..n."""
    out = []
    for rank in range(1, n + 1):
        start(g, 'MoveList_OrdinalWord', a=rank)
        for _ in range(400):
            if done(g):
                break
            g.tick(5)
        assert done(g) and not g.ret['carry'], rank
        out.append(g.ret['BC'])
    return out


def shown(g, word):
    return on_screen(g, fix_name(word)) if word in FIX_PP else True


def row(g):
    """The 0-based list row under the cursor."""
    return g.read('wMenuScrollPosition')[0] + g.read('wMenuCursorY')[0] - 1


def go_to(g, index):
    """Move the cursor to the 0-based list row, checking the menu's own position."""
    for _ in range(3 * index + 3):
        if row(g) == index:
            break
        g.press('down', 4, 8)
    g.tick(40)
    assert row(g) == index


AT = (3, 51, 52, 60, 61, 68, 69)  # extended words either side of the old 52-entry limit


# ---- capacity: lists beyond the old 52-entry workspace ----

@needs_fixtures
@pytest.mark.parametrize('n', [53, 70, 250])
def test_reminder_lists_every_unique_move_in_source_order(town, n):
    ws = words(n, [p for p in AT if p < n])
    with Game() as g:
        reminder_world(g, town)
        extra = [] if n == CAP else entries(ws[:20]) + [(99, 5), (1, 300)]  # repeats, too high, uninstalled
        put_learnset(g, entries(ws) + extra)
        count, ordinals, ret, _ = build(g, 'GetRemindableMoves')
        assert count == n and ordinals == list(range(1, n + 1)) and not ret['zero']
        assert resolve(g, n) == ws


@needs_fixtures
@pytest.mark.parametrize('index', [52, 60, 69])
def test_reminder_teaches_moves_past_the_old_limit_through_the_menu(town, index):
    ws = words(70, AT)
    word = ws[index]
    with Game() as g:
        reminder_world(g, town)
        put_learnset(g, entries(ws))
        m0 = money(g)
        open_reminder(g)
        go_to(g, index)
        assert shown(g, word)
        press(g, 'a')
        after_learn(g)
        assert party_words(g) == [TACKLE, word, 0, 0]
        assert party_pp(g)[1] == FIX_PP.get(word, party_pp(g)[1]) and party_pp(g)[1] > 0
        assert m0 - money(g) == 9800
        assert g.read('wd002')[0] == 69  # the rebuilt list: everything else, same order
        assert resolve(g, 69) == [w for w in ws if w != word]
        leave_menus(g)
        assert m0 - money(g) == 9800


@needs_fixtures
def test_reminder_scrolls_the_whole_list_and_cancels_without_changes(town):
    ws = words(CAP, AT)
    with Game() as g:
        reminder_world(g, town)
        put_learnset(g, entries(ws))
        m0 = money(g)
        open_reminder(g)
        before = bytes(g.read('wd002', 34))
        for i in range(1, CAP):  # every row in turn, the extended ones checked on screen
            go_to(g, i) if ws[i] in FIX_PP else g.press('down', 4, 8)
            if ws[i] in FIX_PP:
                assert on_screen(g, fix_name(ws[i]))
        go_to(g, CAP - 1)
        assert bytes(g.read('wd002', 34)) == before  # nothing in the flow touched the list
        press(g, 'down')  # the Cancel row after the last move, then B out
        leave_menus(g)
        assert money(g) == m0 and party_words(g) == [TACKLE, 0, 0, 0]


def test_short_list_still_ends_with_the_cancel_row(town):
    with Game() as g:
        reminder_world(g, town)
        put_learnset(g, entries([1, 2, 3]))
        open_reminder(g)
        go_to(g, 2)
        press(g, 'down')
        g.tick(30)
        assert bytes([0x82, 0xa0, 0xad, 0xa2, 0xa4, 0xab]) in bytes(g.read('wTilemap', 360))  # "Cancel"
        press(g, 'a')  # choosing Cancel leaves the list
        g.tick(100)
        assert money(g) == 1_000_000 and party_words(g) == [TACKLE, 0, 0, 0]


# ---- bounds: whole or refused, never cut ----

@needs_fixtures
@pytest.mark.parametrize('offered, gated, ok', [
    (250, 0, True),    # 250 source entries, all offered
    (249, 1, True),    # the 250th entry is not yet learnable: still scanned
    (250, 1, False),   # a 251st source entry has no ordinal: refused whole
    (251, 0, False),   # one offered move too many
])
def test_reminder_bounds_are_whole_or_refused(town, offered, gated, ok):
    ws = words(offered, [p for p in AT if p < offered])
    with Game() as g:
        reminder_world(g, town)
        put_learnset(g, entries(ws) + entries([STATIC[0]] * gated, 99))
        count, ordinals, ret, frames = build(g, 'GetRemindableMoves', limit=20000)
        if ok:
            assert count == offered and ordinals == list(range(1, offered + 1)) and not ret['zero']
            assert resolve(g, offered)[-1] == ws[-1]
        else:
            assert count == 0 and ret['zero']  # refused whole, no partial list


@needs_fixtures
def test_refused_list_reports_no_moves_and_costs_nothing(town):
    with Game() as g:
        reminder_world(g, town)
        put_learnset(g, entries(words(251)))
        start(g, 'MoveRelearner')
        for _ in range(60):
            if done(g):
                break
            g.press('a', 4, 40)
        assert money(g) == 1_000_000 and party_words(g) == [TACKLE, 0, 0, 0]


# ---- Egg Master lists ----

@needs_fixtures
def test_egg_master_lists_and_teaches_past_the_old_limit(town):
    ws = words(70, AT)
    with Game() as g:
        reminder_world(g, town)
        put_eggs(g, ws + ws[:10])
        count, ordinals, ret, _ = build(g, 'GetRemindableEggMoves')
        assert count == 70 and ordinals == [0x80 | i for i in range(1, 71)] and not ret['zero']
        assert resolve(g, 70) == ws
        m0 = money(g)
        open_reminder(g, 'EggMaster')
        go_to(g, 69)
        assert shown(g, ws[69])
        press(g, 'a')
        for _ in range(60):
            if done(g):
                break
            g.press('a', 4, 60)
        assert done(g) and party_words(g) == [TACKLE, ws[69], 0, 0]
        assert m0 - money(g) == 500000
    with Game() as g:
        reminder_world(g, town)
        put_eggs(g, words(251))
        count, _, ret, _ = build(g, 'GetRemindableEggMoves', limit=20000)
        assert count == 0 and ret['zero']


# ---- identity: words sharing a low byte stay separate ----

@needs_fixtures
def test_same_low_byte_words_are_never_confused_by_the_list(town):
    # 257 shares its low byte with static 1, 511 and 4095 with 255, 256 and 512 with 0
    src = [1, 257, 255, 511, 4095, 256, 512, 254]
    with Game() as g:
        reminder_world(g, town, known=[257, 255, TACKLE])
        put_learnset(g, entries(src))
        n, _, _, _ = build(g, 'GetRemindableMoves')
        assert resolve(g, n) == [1, 511, 4095, 256, 512, 254]  # only the exact words known are hidden
    with Game() as g:  # and the other way round: known static 1 does not hide 257
        reminder_world(g, town, known=[1, 511, 4095])
        put_learnset(g, entries(src))
        n, _, _, _ = build(g, 'GetRemindableMoves')
        assert resolve(g, n) == [257, 255, 256, 512, 254]


@needs_fixtures
@pytest.mark.parametrize('word', [255, 256, 257, 511, 512, 4095])
def test_each_extended_word_is_taught_as_itself(town, word):
    src = [1, 255, 256, 257, 511, 512, 4095]
    with Game() as g:
        reminder_world(g, town)
        put_learnset(g, entries(src))
        open_reminder(g)
        go_to(g, src.index(word))
        press(g, 'a')
        after_learn(g)
        assert party_words(g) == [TACKLE, word, 0, 0]
        leave_menus(g)

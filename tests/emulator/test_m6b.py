"""M6b: Move Reminder / Egg Master capacity and word identity (movedev build).

The list is streamed: wd002 holds a count, the source kind and a bitmap of the offered
source entries (up to 250); the menu's item N is the Nth offered move and its word is
read from ROM when shown or chosen. A source that cannot be shown whole is refused, never
cut. Everything runs through the real routines and menus.
"""
import pytest

from harness import Game, HAS_MOVES, HAS_FIXTURES, reminder_ordinals
from test_m5d2b import (town, start, done, press, world, reminder_world, put_learnset, put_eggs,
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


# ---- battle: an extended word executes with its own record ----

from battle_setup import start_wild_battle  # noqa: E402
from test_m5a import FIX  # noqa: E402
from test_m5d1 import prep  # noqa: E402
from test_m6a import EXPECT  # noqa: E402

HANDLE = {254: 9, 255: 200, 256: 3, 257: 111, 511: 12, 512: 13, 4095: 229, TACKLE: 5}  # never equal to the word
BATTLE_WORDS = [255, 256, 257, 511, 512, 4095]


def battle(g, town, player=(), enemy=(), *, enemy_pp=0x20):
    prep(g, town, HANDLE)
    g.write('wPartyMon1Moves', bytes([HANDLE[w] for w in player] + [0] * (4 - len(player))))
    g.write('wPartyMon1PP', bytes([FIX_PP.get(w, 35) for w in player] + [0] * (4 - len(player))))
    start_wild_battle(g)
    for side in ('Enemy', 'Battle'):  # both sides survive any number of hits
        g.write(f'w{side}MonHP', (999).to_bytes(2, 'big'))
        g.write(f'w{side}MonMaxHP', (999).to_bytes(2, 'big'))
    if enemy:
        g.write('wEnemyMonMoves', bytes([HANDLE[w] for w in enemy] + [0] * (4 - len(enemy))))
        g.write('wEnemyMonPP', bytes([enemy_pp] * len(enemy) + [0] * (4 - len(enemy))))


def next_menu(g, steps=('a', 'a')):
    g.hook('BattleMenu')
    g.hits.discard('BattleMenu')
    for button in steps:
        g.press(button, 2, 30)
    g.until(lambda: 'BattleMenu' in g.hits, limit=8000, button='a')


def struct(g, side):
    power, type_, accuracy, pp = g.read(f'w{side}MoveStructPower', 4)
    return power, type_, accuracy, pp


@pytest.mark.parametrize('word', BATTLE_WORDS)
@needs_fixtures
def test_player_extended_move_executes_with_its_own_record(town, word):
    with Game() as g:
        battle(g, town, [word, TACKLE], [TACKLE])
        g.write('wBattleMonSpeed', b'\xff\xff')
        pp = g.read('wBattleMonPP', 1)[0]
        next_menu(g)
        assert g.read('wCurPlayerMove')[0] == HANDLE[word]
        power, type_, acc, _ = struct(g, 'Player')
        assert (power, type_) == (FIX[word][0], EXPECT[word][0])  # its own power and type|category, not a neighbour's
        assert acc == EXPECT[word][1] * 255 // 100
        assert g.read('wBattleMonPP', 1)[0] == pp - 1
        assert g.read('wPartyMon1PP', 1)[0] == pp - 1


@pytest.mark.parametrize('word', BATTLE_WORDS)
@needs_fixtures
def test_enemy_extended_move_executes_with_its_own_record(town, word):
    with Game() as g:
        battle(g, town, [TACKLE], [word])
        g.write('wEnemyMonSpeed', b'\xff\xff')
        next_menu(g)
        assert g.read('wCurEnemyMove')[0] == HANDLE[word]
        power, type_, _, _ = struct(g, 'Enemy')
        assert (power, type_) == (FIX[word][0], EXPECT[word][0])


@pytest.mark.parametrize('first, second', [(256, 512), (255, 511), (511, 4095)])
@needs_fixtures
def test_same_low_byte_words_deal_their_own_power_in_one_battle(town, first, second):
    """The same attacker uses each word in turn: the move struct follows the word chosen."""
    with Game() as g:
        battle(g, town, [first, second], [TACKLE])
        g.write('wBattleMonSpeed', b'\xff\xff')
        seen = []
        for slot in (0, 1):
            g.hook('BattleMenu')
            g.hits.discard('BattleMenu')
            g.press('a', 2, 30)
            g.press('down', 2, 30) if slot else None
            g.press('a', 2, 30)
            g.until(lambda: 'BattleMenu' in g.hits, limit=8000, button='a')
            seen.append(struct(g, 'Player')[:2])
        assert seen == [(FIX[w][0], EXPECT[w][0]) for w in (first, second)] and seen[0] != seen[1]


# ---- trainer AI: slots are chosen by PP and identity, never by a neighbour's low byte ----

@pytest.mark.parametrize('slots, usable', [((256, 512), 1), ((512, 256), 1), ((255, 511, 4095), 2)])
@needs_fixtures
def test_trainer_ai_only_picks_a_move_with_pp_among_same_low_byte_words(town, slots, usable):
    with Game() as g:
        battle(g, town, [TACKLE], [])
        g.write('wBattleMode', b'\x02')  # trainer AI for next turn
        g.write('wTrainerClass', b'\x01')
        g.write('wEnemyMonMoves', bytes([HANDLE[w] for w in slots] + [0] * (4 - len(slots))))
        pp = [0] * 4
        pp[usable] = 0x20  # one usable move; every other slot is out of PP
        g.write('wEnemyMonPP', bytes(pp))
        g.write('wEnemyMonSpeed', b'\xff\xff')
        next_menu(g)
        assert g.read('wCurEnemyMove')[0] == HANDLE[slots[usable]]
        assert struct(g, 'Enemy')[0] == FIX[slots[usable]][0]


# ---- restrictions: a disabled move is found by its handle, whatever its neighbours' low bytes ----

@pytest.mark.parametrize('disabled, other', [(256, 512), (512, 256), (255, 511), (511, 255)])
@needs_fixtures
def test_trainer_ai_skips_the_disabled_extended_move(town, disabled, other):
    with Game() as g:
        battle(g, town, [TACKLE], [])
        g.write('wBattleMode', b'\x02')
        g.write('wTrainerClass', b'\x01')
        g.write('wEnemyMonMoves', bytes([HANDLE[disabled], HANDLE[other], 0, 0]))
        g.write('wEnemyMonPP', bytes([0x20, 0x20, 0, 0]))
        g.write('wBattleMonType', b'\x00\x00')  # NORMAL: no extended move is resisted or super effective
        g.write('wEnemyDisabledMove', bytes([HANDLE[disabled]]))
        g.write('wEnemyDisableCount', b'\x15')
        g.write('wEnemyMonSpeed', b'\xff\xff')
        next_menu(g)
        assert g.read('wCurEnemyMove')[0] == HANDLE[other]
        assert struct(g, 'Enemy')[0] == FIX[other][0]


@pytest.mark.parametrize('disabled, other', [(256, 512), (4095, 255)])
@needs_fixtures
def test_player_cannot_use_a_disabled_extended_move_but_can_use_its_neighbour(town, disabled, other):
    with Game() as g:
        battle(g, town, [disabled, other], [TACKLE])
        g.write('wBattleMonSpeed', b'\xff\xff')
        g.write('wDisabledMove', bytes([HANDLE[disabled]]))
        g.write('wPlayerDisableCount', b'\x15')  # the disabled slot (1, in the high nibble) and 5 turns
        pp = bytes(g.read('wBattleMonPP', 2))
        g.hook('BattleMenu')
        g.hits.discard('BattleMenu')
        g.press('a', 2, 30)  # Fight
        g.press('a', 2, 30)  # the disabled first move: refused, the list stays
        g.tick(90)
        g.press('a', 2, 60)  # dismiss the text
        assert g.read('wBattleMonPP', 2) == pp and g.read('wPlayerDisableCount')[0] == 0x15  # no turn was spent
        g.press('down', 2, 30)
        g.press('a', 2, 30)
        g.until(lambda: 'BattleMenu' in g.hits, limit=8000, button='a')
        assert g.read('wCurPlayerMove')[0] == HANDLE[other]
        assert struct(g, 'Player')[0] == FIX[other][0]
        now = bytes(g.read('wBattleMonPP', 2))
        assert now[0] == pp[0] and now[1] == pp[1] - 1


# ---- level-up learning, forgetting and PP restoration through item routes ----

import re  # noqa: E402
from pathlib import Path  # noqa: E402
from test_m5d2b import finish, until, tm_world, ask_tm, patch_tm, mew_positions, tm_count, FLAMETHROWER, GROWL  # noqa: E402


def item_id(name):
    for line in (Path(__file__).parents[2] / 'constants/item_constants.asm').read_text().splitlines():
        m = re.match(r'\s*const (\w+)\s*; ([0-9A-Fa-f]+)', line)
        if m and m.group(1) == name:
            return int(m.group(2), 16)
    raise KeyError(name)


def give_item(g, name, count=1):
    g.write('wNumItems', bytes([1]))
    g.write('wItems', bytes([item_id(name), count, 0xff]))
    g.write('wCurItem', bytes([item_id(name)]))
    g.write('wItemQuantity', bytes([count]))


def use_item(g, effect, *keys):
    """Run an item effect routine, choosing the first party member and pressing `keys`."""
    start(g, effect)
    for _ in range(80):
        if done(g):
            return g.ret
        g.press('a', 4, 40)
    raise AssertionError(effect + ' did not finish')


@needs_fixtures
def test_rare_candy_learns_extended_words_and_forgets_through_the_menu(town):
    with Game() as g:
        reminder_world(g, town, known=[TACKLE], level=40)  # MAX_LEVEL is 50
        put_learnset(g, [(41, 256), (41, 512), (41, 257), (42, 4095), (42, 255)])
        give_item(g, 'RARE_CANDY', 2)
        use_item(g, 'RareCandyEffect')
        assert g.read('wPartyMon1Level')[0] == 41
        assert party_words(g) == [TACKLE, 256, 512, 257]  # same-low-byte 256 and 512 side by side
        assert party_pp(g)[1:] == [FIX_PP[256], FIX_PP[512], FIX_PP[257]]
        give_item(g, 'RARE_CANDY', 1)
        start(g, 'RareCandyEffect')
        until(g, 'MoveDetailsMenu_Run')  # the set is full: "make it forget?" then the replace list
        g.tick(90)
        assert on_screen(g, fix_name(256)) and on_screen(g, fix_name(257)) and on_screen(g, fix_name(4095))
        press(g, 'down', 'down', 'a')  # replace slot 2 (512) with 4095
        until(g, 'MoveDetailsMenu_Run')  # 255 is next at the same level: asked again
        g.tick(90)
        assert on_screen(g, fix_name(4095)) and on_screen(g, fix_name(257))
        press(g, 'down', 'down', 'down', 'a')  # replace slot 3 (257) with 255
        finish(g)
        assert g.read('wPartyMon1Level')[0] == 42
        assert party_words(g) == [TACKLE, 256, 4095, 255]
        assert party_pp(g)[1:] == [FIX_PP[256], FIX_PP[4095], FIX_PP[255]]


ITEM_PP = {'MAX_ELIXER': None, 'ELIXER': 10}


@pytest.mark.parametrize('item', ['MAX_ELIXER', 'ELIXER'])
@needs_fixtures
def test_elixers_restore_extended_words_to_their_own_maximum(town, item):
    words4 = [255, 256, 512, 4095]
    with Game() as g:
        world(g, town, words4)
        # one PP Up on 4095 and two on 256: the maximum follows the word's record
        g.write('wPartyMon1PP', bytes([1, 0x80 | 2, 3, 0x40 | 1]))
        give_item(g, item)
        use_item(g, 'RestorePPEffect')
        pp = party_pp(g)
        base = [FIX_PP[w] for w in words4]
        ups = [0, 2, 0, 1]
        peak = [b + ups[i] * min(b // 5, 7) for i, b in enumerate(base)]  # a PP Up adds at most 7
        want = peak if item == 'MAX_ELIXER' else [min(p, cur + 10) for p, cur in zip(peak, (1, 2, 3, 1))]
        assert [p & 0x3f for p in pp] == want
        assert [p >> 6 for p in pp] == ups  # PP Up counts are kept


# ---- egg inheritance: a parent's extended move is inherited exactly when the baby's lists hold that word ----

from test_m5b import sp as species_handle  # noqa: E402


def inherits(g, baby, word):
    """GetEggMove with a parent that knows `word` (as a scattered handle): can the baby inherit it?"""
    g.write('wEggMonSpecies', bytes([baby]))
    for label in ('wBreedMon1Species', 'wBreedMon2Species', 'wBreedMotherOrNonDitto'):
        g.write(label, b'\x00')
    g.write('wBreedMon1Moves', bytes([HANDLE[word], 0, 0, 0]))
    g.write('wCurPartySpecies', bytes([baby]))
    g.write('wStringBuffer2', bytes([HANDLE[word]]))
    start(g, 'GetEggMove')
    addr = g.symbol('wStringBuffer2')[1]
    g.gb.register_file.D, g.gb.register_file.E = addr >> 8, addr & 255
    for _ in range(300):
        if done(g):
            return g.ret['carry']
        g.tick(10)
    raise AssertionError('GetEggMove did not return')


@needs_fixtures
def test_egg_inheritance_separates_same_low_byte_words_in_every_list(town):
    with Game() as g:
        prep(g, town, HANDLE)
        baby = species_handle(g, 1)
        put_eggs(g, [256])  # the egg-move list
        put_learnset(g, [(5, TACKLE)])
        assert inherits(g, baby, 256) and not inherits(g, baby, 512) and not inherits(g, baby, 254)
        put_eggs(g, [])
        put_learnset(g, [(10, 257), (20, 511)])  # the level-up list
        assert inherits(g, baby, 257) and inherits(g, baby, 511)
        assert not inherits(g, baby, 255) and not inherits(g, baby, 4095)  # 511's low byte is 255's
        mew = species_handle(g, 252)  # the TM/HM/tutor list: a flagged position holding a word above 255
        patch_tm(g, mew_positions(g)[1], 4095)
        assert inherits(g, mew, 4095)
        assert not inherits(g, mew, 255) and not inherits(g, mew, 511)


# ---- TM/HM teaching: a known move is matched by its whole word ----

@pytest.mark.parametrize('word, known', [(257, [1]), (511, [255]), (512, [256, TACKLE]), (4095, [511, 255]), (255, [511])])
@needs_fixtures
def test_tm_word_is_taught_beside_a_known_move_with_the_same_low_byte(town, word, known):
    with Game() as g:
        pos, _ = tm_world(g, town, word, known=known)
        ask_tm(g)
        start(g, 'TeachTMHM')
        ret = finish(g)
        assert ret['carry'] and tm_count(g, pos) == 0  # not mistaken for the known move: taught and used up
        assert party_words(g) == known + [word] + [0] * (3 - len(known))
        assert party_pp(g)[len(known)] == FIX_PP[word]


# ---- handle reuse and collection through a real teaching route ----

from test_m5d1 import bind, table_words  # noqa: E402


@needs_fixtures
def test_a_full_handle_table_is_collected_by_the_reminder_and_a_freed_handle_is_reused(town):
    with Game() as g:
        reminder_world(g, town, known=[256, 512])
        put_learnset(g, [(1, 4095)])
        kept = list(g.read('wPartyMon1Moves', 2))
        garbage = {}
        for h in range(1, 231):
            if h not in kept:
                garbage[h] = 1 + (h * 7) % 250  # unrooted words: nothing holds these handles
                bind(g, garbage[h], h)
        g.write('wMoveIndexTableUsedSlots', bytes([230]))
        runs = []
        g.gb.hook_register(*g.symbol('_MoveTableGarbageCollection'), lambda _: runs.append(1), None)
        m0 = money(g)
        open_reminder(g)
        press(g, 'a')
        after_learn(g)
        assert runs, 'the full table was collected for the acquisition'
        assert party_words(g) == [256, 512, 4095, 0] and m0 - money(g) == 9800
        moves = list(g.read('wPartyMon1Moves', 3))
        assert moves[:2] == kept  # the neighbours keep their own handles
        table = table_words(g)
        assert table[moves[2]] == 4095 and moves[2] in garbage  # a freed handle now reads the new word
        assert garbage[moves[2]] != 4095
        assert sum(1 for w in table.values() if w) < 20  # the garbage is gone
        leave_menus(g)

"""M6c: persistence and integrated acceptance.

Real trainer battle PP, then the integrated save, PC and reload tests of extended words.
Everything runs the real engine routes where one exists and states where it does not.
"""
import pytest

from harness import Game, HAS_FIXTURES, HAS_MOVES, IS_DYNAMIC, ROM, species_word
from opening import reach_town
from test_battle import call_rom_routine as call
from test_debug_gift_save import continue_game
from test_daycare import setup_pair, init_breeding, word_of
from test_dynamic import bind
from test_m5d1 import bind as mbind


# ---- the enemy's trainer-party PP, in a real trainer battle ----

TRAINER = (2, 1)  # Whitney (1): one Skarmory with four moves, not a level-scaled team
PLAYER_HP = (999).to_bytes(2, 'big')


def queue_trainer_battle(g, trainer_class, trainer_id):
    """The same script a trainer's sight line runs: loadtrainer, startbattle, reloadmapafterbattle."""
    bank, address = g.symbol('ScriptCommandTable')
    dispatch = bytes(g.gb.memory[bank, address:address + 512])

    def opcode(name):
        pointer = g.symbol('Script_' + name)[1].to_bytes(2, 'little')
        return next(i // 2 for i in range(0, len(dispatch), 2) if dispatch[i:i + 2] == pointer)

    g.gb.memory[0, 0x104:0x10a] = [opcode('loadtrainer'), trainer_class, trainer_id,
                                   opcode('startbattle'), opcode('reloadmapafterbattle'), opcode('end')]
    g.write('wMapReentryScriptQueueFlag', bytes((1, 1, 4, 1)))


def start_trainer_battle(g, state, patch=None):
    g.load_state(state)
    if patch:
        patch()  # a loaded state restores the ROM image too, so data is patched after it
    g.hook('BattleMenu')
    g.hits.discard('BattleMenu')
    queue_trainer_battle(g, *TRAINER)
    g.until(lambda: 'BattleMenu' in g.hits, limit=9000, button='a')
    assert g.read('wBattleMode') == b'\x02'  # a trainer battle, set by the engine
    assert g.read('wOtherTrainerClass')[0] == TRAINER[0]
    for side in ('Enemy', 'Battle'):
        g.write(f'w{side}MonHP', PLAYER_HP)
        g.write(f'w{side}MonMaxHP', PLAYER_HP)


def paid_turns(g, turns):
    """Run turns; for every move the enemy paid for, return (slot, PP before, PP after) in both copies."""
    calls = []
    address = g.symbol('hBattleTurn')[1]
    slot_address = g.symbol('wCurEnemyMoveNum')[1]
    g.gb.hook_register(*g.symbol('DoTurn_PayForMove'),
                       lambda _: calls.append((g.gb.memory[address], g.gb.memory[slot_address])), None)
    seen = []
    for _ in range(turns):
        before = (bytes(g.read('wEnemyMonPP', 4)), bytes(g.read('wOTPartyMon1PP', 4)))
        calls.clear()
        g.hook('BattleMenu')
        g.hits.discard('BattleMenu')
        g.press('a', 2, 30)
        g.press('a', 2, 30)
        g.until(lambda: 'BattleMenu' in g.hits, limit=8000, button='a')
        after = (bytes(g.read('wEnemyMonPP', 4)), bytes(g.read('wOTPartyMon1PP', 4)))
        for turn, slot in calls:
            if turn == 1:
                seen.append((slot, before, after))  # the slot as it was when the enemy paid
    return seen


@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()


def test_real_trainer_battle_pays_the_used_slot_in_both_copies(town):
    with Game() as g:
        start_trainer_battle(g, town)
        party_pp = bytes(g.read('wOTPartyMon1PP', 4))
        assert bytes(g.read('wEnemyMonPP', 4)) == party_pp and all(party_pp)
        seen = paid_turns(g, 6)
        assert seen, 'the enemy never used a move'
        for slot, before, after in seen:
            expect = bytearray(before[0])
            expect[slot] -= 1
            assert after[0] == bytes(expect), (slot, before, after)
            expect = bytearray(before[1])
            expect[slot] -= 1
            assert after[1] == bytes(expect), (slot, before, after)  # the party copy follows
        print('TRAINERPP', ROM.name, [(s, a[0].hex(), a[1].hex()) for s, _, a in seen])


needs_fixtures = pytest.mark.skipif(not (HAS_MOVES and HAS_FIXTURES), reason='needs the synthetic extended words (make movedev)')
TRAINER_MOVES = 13  # name (8), type, level, species word, item: the four move words follow


@needs_fixtures
@pytest.mark.parametrize('words', [[256, 512, 255, 511], [4095, 257, 511, 255]])
def test_real_trainer_battle_with_extended_moves_pays_the_used_slot_and_keeps_identity(town, words):
    """Whitney's data carries four extended move words; the engine loads them as the trainer's party moves."""
    with Game() as g:
        bank, address = g.symbol('WhitneyGroup')
        data = b''.join(w.to_bytes(2, 'little') for w in words)

        def patch():
            g.gb.memory[bank, address + TRAINER_MOVES:address + TRAINER_MOVES + 8] = list(data)

        start_trainer_battle(g, town, patch)
        table = g._table()
        assert [table[h - 1] for h in g.read('wEnemyMonMoves', 4)] == words  # loaded as the stable words
        assert [table[h - 1] for h in g.read('wOTPartyMon1Moves', 4)] == words
        start = bytes(g.read('wEnemyMonPP', 4))
        used = []
        calls = []
        address_turn = g.symbol('hBattleTurn')[1]
        slot_address = g.symbol('wCurEnemyMoveNum')[1]
        move_address = g.symbol('wCurEnemyMove')[1]
        g.gb.hook_register(*g.symbol('DoTurn_PayForMove'), lambda _: calls.append(
            (g.gb.memory[address_turn], g.gb.memory[slot_address], g.gb.memory[move_address])), None)
        pp_before = bytes(g.read('wEnemyMonPP', 4))
        for _ in range(8):
            calls.clear()
            g.hook('BattleMenu')
            g.hits.discard('BattleMenu')
            g.press('a', 2, 30)
            g.press('a', 2, 30)
            g.until(lambda: 'BattleMenu' in g.hits, limit=8000, button='a')
            for turn, slot, handle in calls:
                if turn == 1:
                    used.append((slot, table[handle - 1]))
        assert used and all(words[slot] == word for slot, word in used)  # the word used is the slot's own word
        paid = [0, 0, 0, 0]
        for slot, _ in used:
            paid[slot] += 1
        assert bytes(g.read('wEnemyMonPP', 4)) == bytes(a - b for a, b in zip(start, paid))
        assert bytes(g.read('wOTPartyMon1PP', 4)) == bytes(a - b for a, b in zip(start, paid))
        print('TRAINEREXT', words, used)


# ---- the 320-slot PC with mixed ordinary and extended identities ----
# Records are written with StoreBufferMonInBox and read with GetStorageBoxMon, the routes the
# PC screens use. The save is StorageProdSaveFull, the Start menu's save. A cold reload is a new
# Game on the exported cartridge, entered through the title screen's Continue.

PC_SPECIES = [256, 512, 254, 331, 1, 100, 257, 4 if False else 25, 151, 255, 260, 7]
PC_MOVESETS = [[256, 512, 255, 511], [4095, 257, 511, 255], [33, 45, 0, 0], [254, 256, 257, 4095],
               [1, 2, 3, 4], [511, 512, 513 if False else 5, 6]]
SLOT_HANDLE = 99
NICK = bytes((0x80, 0x81, 0x82, 0x50)) + bytes(7)
MOVE_HANDLES = (229, 228, 227, 226)


def pc_slots():
    return [(box, slot) for box in range(1, 17) for slot in range(1, 21)]


def pc_identity(n):
    """Slot n's species word, move words, trainer ID and level. The trainer ID counts past 255."""
    return (PC_SPECIES[n % len(PC_SPECIES)], tuple(PC_MOVESETS[(n // 2) % len(PC_MOVESETS)]), n + 1, 2 + n % 98)


def flags(g):
    f = g.gb.register_file.F
    return bool(f & 0x10), bool(f & 0x80)  # carry, zero


def store_slot(g, template, box, slot, ident):
    word, moves, owner, level = ident
    bind(g, word, SLOT_HANDLE)  # every record reuses one handle for a different word
    handles = []
    for i, m in enumerate(moves):
        if m:
            mbind(g, m, MOVE_HANDLES[i])
            handles.append(MOVE_HANDLES[i])
        else:
            handles.append(0)
    rec = bytearray(template)
    rec[0] = SLOT_HANDLE
    rec[2:6] = bytes(handles)
    rec[6:8] = owner.to_bytes(2, 'big')
    rec[31] = level
    g.write_raw('wBufferMon', bytes(rec))
    g.write_raw('wBufferMonNickname', NICK)
    g.write_raw('wBufferMonOT', NICK)
    call(g, 'StoreBufferMonInBox', bc=box << 8 | slot, frames=3000)
    assert not flags(g)[0], (box, slot)


def read_slot(g, box, slot):
    call(g, 'GetStorageBoxMon', bc=box << 8 | slot, frames=3000)
    carry, zero = flags(g)
    if zero:
        return None
    assert not carry, (box, slot)  # a Bad Egg would be silent loss of identity
    raw = g.read_raw('wBufferMon', 48)
    table = g._table()
    moves = tuple(table[b - 1] if b else 0 for b in raw[2:6])
    return (species_word(g, raw[0]), moves, int.from_bytes(raw[6:8], 'big'), raw[31])


def pc_contents(g):
    return {pair: read_slot(g, *pair) for pair in pc_slots()}


def pc_scenario(count):
    """Occupied slot numbers: none, every third slot with both ends, or all 320."""
    if count == 'empty':
        return []
    if count == 'partial':
        return sorted(set(range(0, 320, 3)) | {0, 319})
    return list(range(320))


@pytest.mark.skipif(not (HAS_MOVES and HAS_FIXTURES and IS_DYNAMIC), reason='needs the species and move fixtures')
@pytest.mark.parametrize('count', ['empty', 'partial', 'full'])
def test_pc_320_slots_survive_save_repeat_save_and_cold_reload(town, count):
    with Game(ROM) as g:
        g.load_state(town)
        template = bytes(g.read('wPartyMon1', 48))
        expected = {pair: None for pair in pc_slots()}
        for n in pc_scenario(count):
            pair = pc_slots()[n]
            expected[pair] = pc_identity(n)
            store_slot(g, template, *pair, expected[pair])
        assert pc_contents(g) == expected  # before any save: nothing truncated or merged
        call(g, 'StorageProdSaveFull', frames=60000)
        assert not flags(g)[0]
        first = pc_contents(g)
        call(g, 'StorageProdSaveFull', frames=60000)  # repeated save
        assert not flags(g)[0]
        assert pc_contents(g) == first == expected
        g.tick(2)
        ram, rtc = g.export_cartridge()
    with Game(ROM, ram=ram, rtc=rtc) as g:
        continue_game(g)
        g.tick(60)
        assert pc_contents(g) == expected
        assert sum(v is not None for v in expected.values()) == len(pc_scenario(count))


# ---- one character through party, PC, Day Care, breeding, save and cold reload ----
# Evolution and level-up learning are covered on the same builds by test_m3d4b1 and test_m6b and are run
# with this file in the M6c acceptance run; here the persisted outcome of the other routes is checked.

def party_view(g):
    table = g._table()
    n = g.read_raw('wPartyCount')[0]
    out = []
    for i in range(n):
        base = g.symbol('wPartyMon1')[1] + i * 48
        bank = g.symbol('wPartyMon1')[0]
        raw = bytes(g.gb.memory[bank, base:base + 48])
        out.append((species_word(g, g.read_raw('wPartySpecies', 6)[i]), species_word(g, raw[0]),
                    tuple(table[b - 1] if b else 0 for b in raw[2:6]), raw[6:8], raw[8:11], raw[28:32]))
    return out


@pytest.mark.skipif(not (HAS_MOVES and HAS_FIXTURES and IS_DYNAMIC), reason='needs the species and move fixtures')
def test_extended_mon_party_pc_daycare_egg_save_repeat_save_and_cold_reload(town):
    with Game(ROM) as g:
        g.load_state(town)
        setup_pair(g, 251, 512)  # a Ditto and an extended mother in the Day Care, the starter in the party
        starter = bytes(g.read('wPartyMon1', 48))
        # a second party member: an extended species with extended moves on a reused handle
        template = bytearray(starter)
        bind(g, 331, 98)
        for i, m in enumerate((256, 512, 255, 511)):
            mbind(g, m, MOVE_HANDLES[i])
        template[0] = 98
        template[2:6] = bytes(MOVE_HANDLES)
        template[6:8] = (300).to_bytes(2, 'big')
        g.write_raw('wPartyMon2', bytes(template))
        g.write_raw('wPartySpecies', bytes((g.read_raw('wPartySpecies')[0], 98, 0xff)))
        g.write_raw('wPartyCount', b'\x02')
        before = party_view(g)
        assert before[1][:3] == (331, 331, (256, 512, 255, 511))
        # deposit into box 3 slot 5 and withdraw it again through the shared swap
        call(g, 'SwapStorageBoxSlots', bc=3 << 8 | 5, de=0 << 8 | 2, frames=6000)
        assert g.gb.register_file.A == 0
        assert g.read_raw('wPartyCount') == b'\x01'
        stored = read_slot(g, 3, 5)
        assert stored[0] == 331 and stored[1] == (256, 512, 255, 511) and stored[2] == 300
        call(g, 'SwapStorageBoxSlots', bc=0 << 8 | 2, de=3 << 8 | 5, frames=6000)
        assert g.gb.register_file.A == 0
        assert read_slot(g, 3, 5) is None
        assert party_view(g) == before
        # breed an egg from the extended mother and take it
        egg_word = word_of(g, init_breeding(g))
        assert egg_word == 8  # the basic form of the 512 line
        call(g, 'DayCare_GiveEgg', wram_bank=1, frames=3000)
        assert not flags(g)[0]
        assert g.read_raw('wPartyCount') == b'\x03'
        view = party_view(g)
        assert view[2][1] == 8 and view[0] == before[0] and view[1] == before[1]
        daycare = (species_word(g, g.read_raw('wBreedMon1Species')[0]), species_word(g, g.read_raw('wBreedMon2Species')[0]))
        assert daycare == (251, 512)
        call(g, 'StorageProdSaveFull', frames=60000)
        assert not flags(g)[0]
        call(g, 'StorageProdSaveFull', frames=60000)  # repeated save
        assert not flags(g)[0]
        assert party_view(g) == view
        ram, rtc = g.export_cartridge()
    with Game(ROM, ram=ram, rtc=rtc) as g:
        continue_game(g)
        g.tick(60)
        assert party_view(g) == view  # species words, moves, IDs, experience and level survive
        assert (species_word(g, g.read_raw('wBreedMon1Species')[0]),
                species_word(g, g.read_raw('wBreedMon2Species')[0])) == daycare

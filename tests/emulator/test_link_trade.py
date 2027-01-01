"""A real Cable Club trade between two linked debug ROMs (harness.link_games:
two Games in two threads, their serial ports joined by a LinkCable).

Game A holds a Mew knowing move 256 and a Porygon holding an
Up-Grade; game B holds other mons and gives out 60 species and 60 move IDs
before linking, so the two ID tables differ. Both walk to the Trade Center
through the receptionist (who saves), exchange parties, and trade twice:
Mew for B's Mewtwo, then Porygon for B's Ditto, which evolves on B's side into
Porygon2 (a trade evolution). Each party is then checked by index, and reloaded
from the save the trade made. A's Mew is infected with Pokerus and its Porygon
cured: both keep their Pokerus bits (MON_CAUGHTBALL bits 7-5) across the trade."""

import pytest

from battle_setup import queue_warp
from harness import SPECIES, Game, link_games
from test_16bit_placeholders import DEBUG_ROM, idle, run_script, teach

pytestmark = pytest.mark.skipif(not DEBUG_ROM.exists(), reason="debug ROM not built")

PORYGON, PORYGON2, MEWTWO, DITTO, BLAZIKEN = (
    SPECIES[name] for name in ("PORYGON", "PORYGON2", "MEWTWO", "DITTO", "BLAZIKEN"))
PAST_255 = SPECIES["MEW"]  # knows MOVE_256
MOVE_256 = 256  # a move index past 255
UP_GRADE = 0xAC
CABLE_CLUB, POKECENTER_2F, TRADE_CENTER = 13, 1, 2
A_PARTY = ((PAST_255, 30, 0, MOVE_256), (PORYGON, 20, UP_GRADE, None))
B_PARTY = ((MEWTWO, 40, 0, None), (DITTO, 20, 0, None), (BLAZIKEN, 20, 0, None))
POKERUS_MASK, CAUGHT_BALL_MASK = 0xE0, 0x1F
A_POKERUS = (0x80 | 0x40, 0x80)  # Mew: infected, 2 days left; Porygon: cured


def give(game, species, level, item, move):
    count = game.read_raw("wPartyCount")[0]
    run_script(game, ("givepoke", species.to_bytes(2, "little") + bytes((level, item, 0))),
               ("end", b""))
    idle(game)
    assert game.read_raw("wPartyCount")[0] == count + 1
    if move:
        teach(game, count + 1, move)


def saved_at_the_receptionist(mons, pokerus=()):
    """A new game with mons (party mon n gets Pokerus bits pokerus[n - 1]), saved
    facing the trade receptionist: (ram, rtc)."""
    with Game(DEBUG_ROM) as game:
        for name in ("_TitleScreen", "MainMenuJoypadLoop", "NewGame", "PlayerEvents"):
            game.hook(name)
        game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
        game.until(lambda: "MainMenuJoypadLoop" in game.hits, limit=2000, button="start")
        game.until(lambda: "NewGame" in game.hits, limit=2000, button="a")
        game.until(lambda: "PlayerEvents" in game.hits, limit=9000, button="a")
        game.tick(60)
        for mon in mons:
            give(game, *mon)
        for n, bits in enumerate(pokerus, 1):
            ball = game.read(f"wPartyMon{n}CaughtBall")[0] & CAUGHT_BALL_MASK
            game.write(f"wPartyMon{n}CaughtBall", bytes((ball | bits,)))
        queue_warp(game, CABLE_CLUB, POKECENTER_2F, 5, 3)
        game.tick(200)
        game.press("up", 2, 30)  # face the receptionist
        assert game.read("wMapGroup", 2) == bytes((CABLE_CLUB, POKECENTER_2F))
        game.hook("SaveBackupChecksum")
        game.write_raw("wOptions3", bytes((game.read_raw("wOptions3")[0] | 8,)))  # quick-save
        game.press("start", 60, 100)
        game.until(lambda: "SaveBackupChecksum" in game.hits, limit=2000, button="a")
        game.tick(120)
        return game.export_cartridge()


def party(game):
    """[(species index, item, [move indexes])] of the party."""
    count = game.read_raw("wPartyCount")[0]
    species = game.read_raw("wPartySpecies", count + 1)
    assert species[count] == 0xFF
    stride = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
    data = game.read_raw("wPartyMon1", stride * count)
    mons = []
    for n in range(count):
        mon = data[n * stride:(n + 1) * stride]
        assert mon[0] == species[n]
        mons.append((game.mon_index(mon[0]), mon[1], [game.move_index(m) for m in mon[2:6] if m]))
    return mons


def trade(game, slot, log):
    """Offer party slot `slot` from the trade menu; confirm; wait for the saved trade."""
    game.hits.discard("LinkTradePartymonMenuLoop")
    game.until(lambda: "LinkTradePartymonMenuLoop" in game.hits, limit=6000, step=10)
    game.tick(30)
    for _ in range(slot):
        game.press("down", 2, 20)
    game.press("a", 2, 30)      # Stats / Trade
    game.press("right", 2, 20)
    game.hits.discard("LinkTrade")
    game.press("a", 2, 0)       # Trade: wait for the other side's pick
    game.until(lambda: "LinkTrade" in game.hits, limit=3000, step=10)
    game.tick(60)
    game.hits.discard("SaveAfterLinkTrade")
    game.press("a", 2, 0)       # "Trade X for Y?": Trade
    # A through the animation and the evolution's texts (B would stop the evolution)
    game.until(lambda: "SaveAfterLinkTrade" in game.hits, limit=9000, button="a", step=30)
    log.append(party(game))


def linked_side(extra_ids):
    def drive(game):
        log = []
        game.hook("PlayerEvents")  # the debug build saves FAST_BOOT: A continues
        game.until(lambda: "PlayerEvents" in game.hits, limit=6000, button="a")
        game.tick(60)
        if extra_ids:  # IDs given out in another order than the other side's
            for index in range(1, 61):
                game.mon_id(index)
                game.move_id(index)
        log.append(party(game))
        # the receptionist: Yes, wait for the friend, save, come in
        game.until(lambda: game.read("wMapGroup", 2) == bytes((CABLE_CLUB, TRADE_CENTER)),
                   limit=3000, button="a")
        game.tick(120)
        assert (game.read("wXCoord")[0], game.read("wYCoord")[0]) == (4, 7)
        for button in ("up", "up", "left", "up"):
            game.press(button, 16, 20)
        game.press("right", 2, 20)  # face the console
        assert (game.read("wXCoord")[0], game.read("wYCoord")[0]) == (3, 4)
        for name in ("LinkTradePartymonMenuLoop", "LinkTrade", "SaveAfterLinkTrade"):
            game.hook(name)
        game.press("a", 2, 0)
        trade(game, 0, log)  # A: its first mon for Mewtwo
        trade(game, 0, log)  # A: Porygon for Ditto
        # back at the trade menu: the save has finished (it was only entered)
        game.hits.discard("LinkTradePartymonMenuLoop")
        game.until(lambda: "LinkTradePartymonMenuLoop" in game.hits, limit=6000, step=10)
        return log, game.export_cartridge()
    return drive


@pytest.fixture(scope="module")
def traded():
    carts = (saved_at_the_receptionist(A_PARTY, A_POKERUS), saved_at_the_receptionist(B_PARTY))
    return link_games(linked_side(False), linked_side(True), rom=DEBUG_ROM, carts=carts)


def test_trade_swaps_the_mons_by_index(traded):
    (a_log, _), (b_log, _) = traded
    a_start, a_first, a_second = a_log
    b_start, b_first, b_second = b_log
    placeholder, porygon = a_start
    mewtwo, ditto, blaziken = b_start
    assert placeholder[0] == PAST_255 and placeholder[2] == [MOVE_256]
    assert porygon[:2] == (PORYGON, UP_GRADE)
    assert [mon[0] for mon in b_start] == [MEWTWO, DITTO, BLAZIKEN]

    # traded mons go to the end of the party, with their moves
    assert a_first == [porygon, mewtwo]
    assert b_first == [ditto, blaziken, placeholder]
    assert a_second == [mewtwo, ditto]
    assert b_second[:2] == [blaziken, placeholder]


def test_trade_evolution(traded):
    """B's new Porygon evolves into Porygon2, using up its Up-Grade."""
    (a_log, _), (b_log, _) = traded
    species, item, moves = b_log[2][2]
    assert (species, item) == (PORYGON2, 0)
    assert moves == a_log[0][1][2]  # the moves it was traded with


def test_trade_was_saved(traded):
    """Each game saved after the trade: the reloaded party is the traded one."""
    for log, cart in traded:
        with Game(DEBUG_ROM, ram=cart[0], rtc=cart[1]) as game:
            game.hook("PlayerEvents")
            game.until(lambda: "PlayerEvents" in game.hits, limit=6000, button="a")
            assert party(game) == log[-1]


def saved_party_pokerus(cart):
    """{species index: Pokerus bits} of the party a cart's save reloads."""
    with Game(DEBUG_ROM, ram=cart[0], rtc=cart[1]) as game:
        game.hook("PlayerEvents")
        game.until(lambda: "PlayerEvents" in game.hits, limit=6000, button="a")
        mons = party(game)
        return {mons[n - 1][0]: game.read(f"wPartyMon{n}CaughtBall")[0] & POKERUS_MASK
                for n in range(1, len(mons) + 1)}


def test_trade_keeps_pokerus(traded):
    """B gets A's infected Mew and cured Porygon (now Porygon2) with their Pokerus
    bits; A gets B's clean Mewtwo and Ditto clean."""
    (_, a_cart), (_, b_cart) = traded
    assert saved_party_pokerus(b_cart) == {BLAZIKEN: 0, PAST_255: A_POKERUS[0], PORYGON2: A_POKERUS[1]}
    assert saved_party_pokerus(a_cart) == {MEWTWO: 0, DITTO: 0}
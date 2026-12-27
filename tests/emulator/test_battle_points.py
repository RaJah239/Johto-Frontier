"""Tests for the Battle Points (wBattlePoints) currency system:
- GiveBP / TakeBP / CompareBP (engine/events/money.asm)
- Script_givebp / Script_takebp / Script_checkbp (engine/overworld/scripting.asm)
- PlaceBPTopRight (engine/menus/menu_2.asm)
- CalculateMaximumBPQuantity (engine/items/buy_sell_toss.asm)
- FarReadPricedMart and MARTTYPE_BP price rendering (engine/items/mart.asm)
"""

import pytest

from harness import Game

SCREEN_WIDTH = 20
BLANK, DIGIT_0 = 0x7F, 0xF6
MAX_BP = 9_999_999
HAVE_MORE, HAVE_AMOUNT, HAVE_LESS = 0, 1, 2
MARTTYPE_BP = 5


def tiles(text):
    out = []
    for ch in text:
        if ch == " ":
            out.append(BLANK)
        elif "A" <= ch <= "Z":
            out.append(0x80 + ord(ch) - ord("A"))
        elif "a" <= ch <= "z":
            out.append(0xA0 + ord(ch) - ord("a"))
        elif "0" <= ch <= "9":
            out.append(DIGIT_0 + int(ch))
        else:
            raise ValueError(f"unsupported char: {ch!r}")
    return bytes(out)


@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


@pytest.mark.parametrize("start,amount,want,want_carry", [
    (0, 0, 0, False),
    (0, 50, 50, False),
    (0xFE, 5, 0x103, False),             # carry into middle byte
    (0xFFFF, 1, 0x10000, False),         # carry into high byte
    (9_999_900, 99, MAX_BP, False),      # exact cap: not clamped
    (9_999_900, 100, MAX_BP, True),      # clamped at MAX_BP
    (MAX_BP, 1, MAX_BP, True),           # already maxed
    (0xFFFFFF, 1, MAX_BP, True),         # 24-bit overflow clamped
])
def test_give_bp(booted, start, amount, want, want_carry):
    with Game() as game:
        game.load_state(booted)
        amt_addr = game.symbol("hMoneyTemp")[1]
        regs = game.call(
            "GiveBP",
            B=amt_addr >> 8,
            C=amt_addr & 0xFF,
            writes={
                "wBattlePoints": start.to_bytes(3, "little"),
                "hMoneyTemp": amount.to_bytes(3, "big"),
            },
            reads=[("wBattlePoints", 3)],
        )
    assert int.from_bytes(regs["wBattlePoints"], "little") == want
    assert regs["carry"] == want_carry


@pytest.mark.parametrize("start,amount,want,want_carry", [
    (100, 30, 70, False),
    (0x100, 1, 0xFF, False),             # borrow from middle byte
    (0x10000, 1, 0xFFFF, False),         # borrow from high byte
    (50, 50, 0, False),                  # exact zero
    (49, 50, 0, True),                   # underflow floored to 0
    (0, 1, 0, True),
    (MAX_BP, 123_456, MAX_BP - 123_456, False),
])
def test_take_bp(booted, start, amount, want, want_carry):
    with Game() as game:
        game.load_state(booted)
        amt_addr = game.symbol("hMoneyTemp")[1]
        regs = game.call(
            "TakeBP",
            B=amt_addr >> 8,
            C=amt_addr & 0xFF,
            writes={
                "wBattlePoints": start.to_bytes(3, "little"),
                "hMoneyTemp": amount.to_bytes(3, "big"),
            },
            reads=[("wBattlePoints", 3)],
        )
    assert int.from_bytes(regs["wBattlePoints"], "little") == want
    assert regs["carry"] == want_carry


@pytest.mark.parametrize("score,amount,want_c,want_z", [
    (0, 0, False, True),
    (123_456, 123_456, False, True),
    (123_455, 123_456, True, False),     # low byte less
    (123_457, 123_456, False, False),    # low byte greater
    (0x0100FF, 0x010100, True, False),   # mid byte less
    (0x010100, 0x0100FF, False, False),  # mid byte greater
    (0x00FFFF, 0x010000, True, False),   # high byte less
    (0x010000, 0x00FFFF, False, False),  # high byte greater
])
def test_compare_bp(booted, score, amount, want_c, want_z):
    with Game() as game:
        game.load_state(booted)
        amt_addr = game.symbol("hMoneyTemp")[1]
        regs = game.call(
            "CompareBP",
            B=amt_addr >> 8,
            C=amt_addr & 0xFF,
            writes={
                "wBattlePoints": score.to_bytes(3, "little"),
                "hMoneyTemp": amount.to_bytes(3, "big"),
            },
        )
    assert regs["carry"] == want_c
    assert regs["zero"] == want_z


def test_bp_script_commands(booted):
    with Game() as game:
        game.load_state(booted)
        buf = game.symbol("wStringBuffer1")[1]
        pos = buf.to_bytes(2, "little")

        # givebp 1250
        regs = game.call(
            "Script_givebp",
            writes={
                "wBattlePoints": (100).to_bytes(3, "little"),
                "wScriptPos": pos,
                "wStringBuffer1": (1250).to_bytes(3, "big"),
            },
            reads=[("wBattlePoints", 3)],
        )
        assert int.from_bytes(regs["wBattlePoints"], "little") == 1350

        # checkbp: HAVE_MORE, HAVE_AMOUNT, HAVE_LESS
        for target, expected in [(1000, HAVE_MORE), (1350, HAVE_AMOUNT), (1351, HAVE_LESS)]:
            regs = game.call(
                "Script_checkbp",
                writes={
                    "wBattlePoints": (1350).to_bytes(3, "little"),
                    "wScriptPos": pos,
                    "wStringBuffer1": target.to_bytes(3, "big"),
                },
                reads=[("wScriptVar", 1)],
            )
            assert regs["wScriptVar"][0] == expected

        # takebp 350
        regs = game.call(
            "Script_takebp",
            writes={
                "wBattlePoints": (1350).to_bytes(3, "little"),
                "wScriptPos": pos,
                "wStringBuffer1": (350).to_bytes(3, "big"),
            },
            reads=[("wBattlePoints", 3)],
        )
        assert int.from_bytes(regs["wBattlePoints"], "little") == 1000


@pytest.mark.parametrize("score,text", [
    (0, "      0BP"),
    (1234, "   1234BP"),
    (9_999_999, "9999999BP"),
])
def test_place_bp_top_right(booted, score, text):
    with Game() as game:
        game.load_state(booted)
        regs = game.call(
            "PlaceBPTopRight",
            writes={
                "wBattlePoints": score.to_bytes(3, "little"),
                "wTilemap": bytes([BLANK]) * (SCREEN_WIDTH * 18),
            },
            reads=[("wTilemap", SCREEN_WIDTH * 18)],
        )
    tm = regs["wTilemap"]
    row1 = tm[SCREEN_WIDTH:2 * SCREEN_WIDTH]
    assert row1[10:19] == tiles(text)
    # Columns 0..8 on rows 0..2 stay untouched (reserved for PlaceItemInBagQuantity)
    for r in range(3):
        row = tm[r * SCREEN_WIDTH:(r + 1) * SCREEN_WIDTH]
        assert row[:9] == bytes([BLANK]) * 9


@pytest.mark.parametrize("score,price,want_max", [
    (0, 50, 1),          # cannot afford 1 -> clamped to 1
    (49, 50, 1),         # cannot afford 1 -> clamped to 1
    (50, 50, 1),
    (250, 50, 5),        # exact 5, no bulk discount
    (299, 50, 5),
    (5000, 50, 99),      # capped at MAX_ITEM_STACK (99)
    (25_000, 10_000, 2),
    (MAX_BP, 10_000, 99),
])
def test_calculate_maximum_bp_quantity(booted, score, price, want_max):
    with Game() as game:
        game.load_state(booted)
        regs = game.call(
            "CalculateMaximumBPQuantity",
            writes={
                "wBattlePoints": score.to_bytes(3, "little"),
                "wBuySellItemPrice": price.to_bytes(2, "big"),
            },
            reads=[("wItemQuantity", 1)],
        )
    assert regs["wItemQuantity"][0] == want_max


def test_far_read_priced_mart_and_bp_price_render(booted):
    with Game() as game:
        game.load_state(booted)
        # Use RooftopSaleMart (known dbw priced mart: first item POKE_BALL, 50)
        mart_bank, mart_addr = game.symbol("RooftopSaleMart")
        regs = game.call(
            "FarReadPricedMart",
            writes={
                "wMartPointerBank": bytes([mart_bank]),
                "wMartPointer": mart_addr.to_bytes(2, "little"),
            },
            reads=[("wCurMartCount", 1), ("wCurMartItems", 3), ("wMartItem1BCD", 3)],
        )
        assert regs["wCurMartCount"][0] == 17
        assert regs["wMartItem1BCD"] == bytes([0x00, 0x00, 0x50])

        # Render the first item's BP price via MenuHeader_Buy.PrintBCDPrices
        tilemap = game.symbol("wTilemap")[1]
        de = tilemap + 4 * SCREEN_WIDTH + 16
        regs2 = game.call(
            "MenuHeader_Buy.PrintBCDPrices",
            D=de >> 8,
            E=de & 0xFF,
            writes={
                "wMartType": bytes([MARTTYPE_BP]),
                "wScrollingMenuCursorPosition": bytes([0]),
                "wMartItem1BCD": bytes([0x00, 0x00, 0x50]),
                "wTilemap": bytes([BLANK]) * (SCREEN_WIDTH * 18),
            },
            reads=[("wTilemap", SCREEN_WIDTH * 18)],
        )
    row5 = regs2["wTilemap"][5 * SCREEN_WIDTH:6 * SCREEN_WIDTH]
    assert row5[11:19] == tiles("    50BP")


def test_battle_plaza_bp_mart_loads(booted):
    with Game() as game:
        game.load_state(booted)
        mart_bank, mart_addr = game.symbol("MartBattlePlazaBP")
        regs = game.call(
            "FarReadPricedMart",
            writes={
                "wMartPointerBank": bytes([mart_bank]),
                "wMartPointer": mart_addr.to_bytes(2, "little"),
            },
            reads=[("wCurMartCount", 1), ("wMartItem1BCD", 6)],
        )
    assert regs["wCurMartCount"][0] == 16
    assert regs["wMartItem1BCD"][:3] == bytes([0x00, 0x00, 0x15])  # Focus Sash: 15 BP
    assert regs["wMartItem1BCD"][3:6] == bytes([0x00, 0x00, 0x48])  # Leftovers: 48 BP


@pytest.mark.parametrize("start,amount,want", [
    (0, 1, 1),
    (10, 3, 13),
    (MAX_BP - 1, 3, MAX_BP),
])
def test_receive_bp_from_script_var(booted, start, amount, want):
    with Game() as game:
        game.load_state(booted)
        regs = game.call(
            "ReceiveBPScript.GiveBPFromScriptVar",
            writes={
                "wBattlePoints": start.to_bytes(3, "little"),
                "wScriptVar": bytes([amount]),
            },
            reads=[("wBattlePoints", 3), ("wScriptVar", 1)],
        )
    assert int.from_bytes(regs["wBattlePoints"], "little") == want
    assert regs["wScriptVar"][0] == amount


@pytest.mark.parametrize("hard_mode,want_bp", [
    (False, 1),
    (True, 3),
])
def test_battle_tower_victory_bp_amount(booted, hard_mode, want_bp):
    with Game() as game:
        game.load_state(booted)
        opts2 = (1 << 4) if hard_mode else 0  # HARD_MODE bit in wOptions2
        regs = game.call(
            "SetBattleTowerVictoryBP",
            writes={"wOptions2": bytes([opts2])},
            reads=[("wScriptVar", 1)],
        )
    assert regs["wScriptVar"][0] == want_bp

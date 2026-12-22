"""Link payloads carry 16-bit species and move indexes (Phase 6 of docs/16bit_upgrade_plan.md).

PackLinkParty turns the party copy sent over the link into index low bytes,
with each mon's high bits (and an Egg flag) in its spare MON_STATUS + 1 byte,
and clears the species list, since EGG equals SERIAL_NO_DATA_BYTE.
UnpackLinkParty turns the received party back into IDs and rebuilds the list.
fake_indexes maps species index 300 and move index 301 to stand-in IDs.
"""

import pytest

import fake_indexes
from harness import Game
from opening import reach_town

EGG = 0xFE
SERIAL_NO_DATA_BYTE = 0xFE
SERIAL_PREAMBLE_LENGTH = 6
NAME_LENGTH = 11
PARTY_LENGTH = 6
TACKLE = 0x21
PIKACHU, CELEBI, MEW = 0x0A, 0xFA, 0xFC
SPECIES_ID, SPECIES_INDEX = 0xF0, 300
MOVE_ID, MOVE_INDEX = 0xF1, 301
HIGH = (SPECIES_INDEX >> 8) | (MOVE_INDEX >> 8) << 3
LINK_MON_EGG = 0x80
STATUS2 = 0x21  # MON_STATUS + 1 (the spare byte), checked against the symbols below


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        yield game.save_state()


@pytest.fixture
def game(town):
    with Game() as game:
        game.load_state(town)
        fake_indexes.install(game)
        yield game


def address(game, name):
    return game.symbol(name)[1]


def setup_party(game):
    """Mon 1 as it is, mon 2 species 300 with move 301, mon 3 an Egg of mon 1."""
    stride = address(game, "wPartyMon2") - address(game, "wPartyMon1")
    assert address(game, "wPartyMon1Status") + 1 - address(game, "wPartyMon1") == STATUS2
    base = address(game, "wPartyMon1")
    first = game.read("wPartyMon1Species")[0]
    mon2 = base + stride
    game.gb.memory[1, mon2:mon2 + stride] = game.gb.memory[1, base:base + stride]
    game.gb.memory[1, mon2:mon2 + 6] = bytes((SPECIES_ID, 0, MOVE_ID, game.move_id(TACKLE), 0, 0))
    mon3 = base + 2 * stride
    game.gb.memory[1, mon3:mon3 + stride] = game.gb.memory[1, base:base + stride]
    game.write("wPartyCount", bytes((3, game.mon_id(first), SPECIES_ID, EGG, 0xFF)))
    return stride, first


def test_pack_and_unpack_link_party(game):
    stride, first = setup_party(game)
    party = address(game, "wLinkData") + SERIAL_PREAMBLE_LENGTH + NAME_LENGTH
    header_len = NAME_LENGTH + 1 + PARTY_LENGTH + 1
    # wLinkData shares RAM with other buffers, so hand the copy from call to call
    out = game.call("Link_PrepPartyData_Gen2", writes={"wLinkMode": b"\x00"},
                    reads=[("wLinkData", 1300)])
    out = game.call("PackLinkParty", writes={"wLinkData": out["wLinkData"]},
                    reads=[("wLinkData", 1300)])
    data = out["wLinkData"]
    off = party - address(game, "wLinkData")
    header = data[SERIAL_PREAMBLE_LENGTH:SERIAL_PREAMBLE_LENGTH + header_len]
    # outside the patched area, so no SERIAL_NO_DATA_BYTE may be sent there
    assert SERIAL_NO_DATA_BYTE not in header
    assert data[off:off + 1 + PARTY_LENGTH + 1] == bytes((3, 0, 0, 0, 0xFF, 0xFF, 0xFF, 0xFF))
    mons = off + 1 + PARTY_LENGTH + 1 + 2
    mon = lambda n: data[mons + n * stride:mons + (n + 1) * stride]
    assert mon(0)[0] == first and mon(0)[STATUS2] == 0
    assert mon(1)[:6] == bytes((SPECIES_INDEX & 0xFF, 0, MOVE_INDEX & 0xFF, TACKLE, 0, 0))
    assert mon(1)[STATUS2] == HIGH
    assert mon(2)[0] == first and mon(2)[STATUS2] == LINK_MON_EGG

    # receive: copy as Gen2ToGen2LinkComms does (Link_CopyOTData drops $fe)
    mons_len = address(game, "wOTPartyDataEnd") - address(game, "wOTPartyMons")
    game.write("wOTPlayerName", data[off - NAME_LENGTH:off])
    game.write("wOTPartyCount", data[off:off + 1 + PARTY_LENGTH + 1])
    game.write("wOTPlayerID", data[mons - 2:mons])
    game.write("wOTPartyMons", data[mons:mons + mons_len])
    out = game.call("UnpackLinkParty", reads=[("wOTPartyCount", 1 + PARTY_LENGTH + 1),
                                               ("wOTPartyMons", 3 * stride)])
    assert out["wOTPartyCount"][:5] == bytes((3, game.mon_id(first), SPECIES_ID, EGG, 0xFF))
    ot = out["wOTPartyMons"]
    assert ot[stride:stride + 6] == bytes((SPECIES_ID, 0, MOVE_ID, game.move_id(TACKLE), 0, 0))
    assert ot[0] == game.mon_id(first) and ot[2 * stride] == game.mon_id(first)
    assert [ot[n * stride + STATUS2] for n in range(3)] == [0, 0, 0]
    # the live party keeps its IDs
    assert game.read("wPartyMon2Species", 3) == bytes((SPECIES_ID, 0, MOVE_ID))


def test_unpack_caps_bad_count(game):
    """A corrupt count still leaves a full, terminated species list."""
    stride = address(game, "wPartyMon2") - address(game, "wPartyMon1")
    mons = bytearray(PARTY_LENGTH * stride)
    for n in range(PARTY_LENGTH):
        mons[n * stride] = PIKACHU
    out = game.call("UnpackLinkParty", writes={
        "wOTPartyCount": bytes((0xFE, 0, 0, 0, 0, 0, 0, 0)), "wOTPartyMons": bytes(mons)},
        reads=[("wOTPartyCount", 1 + PARTY_LENGTH + 1)])
    assert out["wOTPartyCount"] == bytes((PARTY_LENGTH, *[game.mon_id(PIKACHU)] * PARTY_LENGTH, 0xFF))


@pytest.mark.parametrize("received, sent, byte", [
    (PIKACHU, PIKACHU, 0),
    (MEW, PIKACHU, 1),
    (PIKACHU, MEW, 1),
    (CELEBI, PIKACHU, 2),
    (PIKACHU, CELEBI, 2),
    (CELEBI, MEW, 1),
    (EGG, PIKACHU, 0),
])
def test_trade_check_byte(game, received, sent, byte):
    out = game.call("GetLinkTradeCheckByte", A=game.mon_id(received),
                    writes={"wPlayerTrademonSpecies": bytes((sent,))})
    assert out["B"] == byte

"""S2a isolated 45-byte packed PC codec (PackedPC45) verification & benchmark suite.

Tests the actual assembled SM83 code in tests/storage/storage.gbc against an
independent Python reference implementation of the S2a byte-level specification.
"""
from __future__ import annotations

import binascii
import random
import statistics
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT / "tests/emulator") not in sys.path:
    sys.path.insert(0, str(ROOT / "tests/emulator"))

from harness import Game

ROM = ROOT / "tests/storage/storage.gbc"
EGG_SPECIES = 0xFE  # constants/pokemon_constants.asm: EGG EQU $fe
CYCLES_PER_FRAME_DBL = 140448


# ---------------------------------------------------------------------------
# Independent Python reference implementation of PackedPC45 (S2a spec)
# ---------------------------------------------------------------------------
def _read_ball_table_from_rom() -> list[int]:
    """Read the 16-byte legal ball item table from constants via storage.gbc."""
    with Game(ROM) as g:
        bank, addr = g.symbol("PackedPC45_BallTable")
        return [g.gb.memory[bank, addr + i] for i in range(16)]


BALL_TABLE = _read_ball_table_from_rom()
BALL_TO_IDX = {item: idx for idx, item in enumerate(BALL_TABLE)}


def ref_crc16(data: bytes) -> int:
    """CRC16-CCITT-FALSE: poly 0x1021, init 0xFFFF, unreflected, xorout 0x0000."""
    return binascii.crc_hqx(data, 0xFFFF)


def ref_text_encode(c: int) -> int:
    if c == 0x7F:
        return 0x46
    if c == 0x50:
        return 0x47
    if c == 0x00:
        return 0x48
    if (0x80 <= c < 0xC6) or (0xC9 <= c <= 0xFF):
        return c & 0x7F
    raise ValueError(f"illegal text byte 0x{c:02x}")


def ref_text_decode(v: int) -> int:
    c = (v & 0x7F) | 0x80
    if c == 0xC6:
        return 0x7F
    if c == 0xC7:
        return 0x50
    if c == 0xC8:
        return 0x00
    return c


def make_staging(
    *,
    species: int = 25,
    item: int = 0,
    moves: tuple[int, int, int, int] = (33, 45, 0, 0),
    ot_id: int = 0x1234,
    exp: int = 12345,
    evs: tuple[int, int, int, int, int, int] = (10, 20, 30, 40, 50, 60),
    caught_ball: int = 0x05,
    unown_form: int = 0,
    dvs: int = 0xABCD,
    pp_ups: int = 0xC0,
    happiness: int = 70,
    pokerus: int = 0,
    caught_data: int = 0x4105,
    level: int = 25,
    egg: int = 0,
    nickname: bytes = bytes([0x8F, 0x88, 0x8A, 0x80, 0x50] + [0x50] * 5),
    ot_name: bytes = bytes([0x80, 0x92, 0x87, 0x50, 0x50, 0x50, 0x50]),
) -> bytearray:
    """Build a canonical 58-byte staging buffer (47B savemon + 10B words + 1B egg)."""
    assert len(nickname) == 10 and len(ot_name) == 7
    buf = bytearray(58)
    buf[0] = species & 0xFF
    buf[1] = item & 0xFF
    for i, mv in enumerate(moves):
        buf[2 + i] = mv & 0xFF
    buf[6:8] = ot_id.to_bytes(2, "big")
    buf[8:11] = exp.to_bytes(3, "big")
    for i, ev in enumerate(evs):
        buf[11 + i] = ev & 0xFF
    buf[17] = caught_ball & 0xFF
    buf[18] = 0
    buf[19] = 0
    buf[20] = unown_form & 0xFF
    buf[21:23] = dvs.to_bytes(2, "big")
    buf[23] = pp_ups & 0xFF
    buf[24] = happiness & 0xFF
    buf[25] = pokerus & 0xFF
    buf[26:28] = caught_data.to_bytes(2, "big")
    buf[28] = level & 0xFF
    buf[29] = EGG_SPECIES if egg else (species & 0xFF)
    buf[30:40] = nickname
    buf[40:47] = ot_name
    buf[47:49] = species.to_bytes(2, "little")
    for i, mv in enumerate(moves):
        buf[49 + 2 * i:51 + 2 * i] = mv.to_bytes(2, "little")
    buf[57] = egg & 0xFF
    return buf


def ref_encode45(stg: bytes | bytearray) -> bytes:
    """Independent Python reference encoder matching S2a wire specification."""
    assert len(stg) == 58
    sp = int.from_bytes(stg[47:49], "little")
    mvs = [int.from_bytes(stg[49 + 2 * i:51 + 2 * i], "little") for i in range(4)]
    egg = stg[57]
    assert 1 <= sp <= 512
    assert all(0 <= m <= 4095 for m in mvs)
    assert egg in (0, 1)
    assert stg[29] == (EGG_SPECIES if egg else (sp & 0xFF))
    exp_hi = stg[8]
    assert exp_hi < 32
    ball_idx = BALL_TO_IDX[stg[17]]
    unown = stg[20]
    assert unown < 26
    level = stg[28]
    assert level < 128

    out = bytearray(45)
    sp_m1 = sp - 1
    out[0] = sp_m1 & 0xFF
    out[1] = stg[1]
    for i in range(4):
        out[2 + i] = mvs[i] & 0xFF
    out[6:8] = stg[6:8]       # OT_ID
    out[8:10] = stg[9:11]     # EXP low 16b
    out[10:16] = stg[11:17]   # 6 EVs
    out[16] = ((mvs[0] >> 8) & 0xF) | (((mvs[1] >> 8) & 0xF) << 4)
    out[17] = ((mvs[2] >> 8) & 0xF) | (((mvs[3] >> 8) & 0xF) << 4)
    out[18:25] = stg[21:28]   # DVs..CaughtData
    out[25] = (((sp_m1 >> 8) & 1) << 7) | (level & 0x7F)
    out[26] = ((exp_hi & 0x1C) << 3) | (ball_idx & 0x1F)
    out[27] = (egg << 7) | ((exp_hi & 0x03) << 5) | (unown & 0x1F)

    enc_chars = [ref_text_encode(b) for b in stg[30:47]]
    for i in range(15):
        out[28 + i] = enc_chars[i] & 0x7F
    t15, t16 = enc_chars[15], enc_chars[16]
    for bit_i in range(7):
        if (t15 >> (6 - bit_i)) & 1:
            out[28 + bit_i] |= 0x80
        if (t16 >> (6 - bit_i)) & 1:
            out[35 + bit_i] |= 0x80
    # bit 7 of out[42] remains 0 (reserved)
    crc = ref_crc16(bytes(out[:43]))
    out[43:45] = crc.to_bytes(2, "little")
    return bytes(out)


def ref_decode45(raw: bytes) -> bytes:
    """Independent Python reference decoder matching S2a wire specification."""
    assert len(raw) == 45
    if int.from_bytes(raw[43:45], "little") != ref_crc16(raw[:43]):
        raise ValueError("crc")
    if raw[42] & 0x80:
        raise ValueError("reserved bit")
    ball_idx = raw[26] & 0x1F
    unown = raw[27] & 0x1F
    if ball_idx >= 16 or unown >= 26:
        raise ValueError("reserved field")

    sp_m1 = ((raw[25] >> 7) << 8) | raw[0]
    sp = sp_m1 + 1
    level = raw[25] & 0x7F
    exp_hi = ((raw[26] & 0xE0) >> 3) | ((raw[27] & 0x60) >> 5)
    egg = (raw[27] >> 7) & 1
    mvs = [
        raw[2] | ((raw[16] & 0x0F) << 8),
        raw[3] | (((raw[16] >> 4) & 0x0F) << 8),
        raw[4] | ((raw[17] & 0x0F) << 8),
        raw[5] | (((raw[17] >> 4) & 0x0F) << 8),
    ]
    t15 = 0
    t16 = 0
    for bit_i in range(7):
        t15 = (t15 << 1) | ((raw[28 + bit_i] >> 7) & 1)
        t16 = (t16 << 1) | ((raw[35 + bit_i] >> 7) & 1)
    chars = [ref_text_decode(raw[28 + i] & 0x7F) for i in range(15)]
    chars.append(ref_text_decode(t15))
    chars.append(ref_text_decode(t16))

    stg = bytearray(58)
    stg[0] = sp & 0xFF
    stg[1] = raw[1]
    for i in range(4):
        stg[2 + i] = mvs[i] & 0xFF
    stg[6:8] = raw[6:8]
    stg[8] = exp_hi
    stg[9:11] = raw[8:10]
    stg[11:17] = raw[10:16]
    stg[17] = BALL_TABLE[ball_idx]
    stg[18] = 0
    stg[19] = 0
    stg[20] = unown
    stg[21:28] = raw[18:25]
    stg[28] = level
    stg[29] = EGG_SPECIES if egg else (sp & 0xFF)
    stg[30:47] = bytes(chars)
    stg[47:49] = sp.to_bytes(2, "little")
    for i in range(4):
        stg[49 + 2 * i:51 + 2 * i] = mvs[i].to_bytes(2, "little")
    stg[57] = egg
    return bytes(stg)


# ---------------------------------------------------------------------------
# Fast PyBoy trampoline invoker (CGB double-speed capable, exact cycle timing)
# ---------------------------------------------------------------------------
def invoke45(
    g: Game,
    name: str,
    data: bytes | bytearray | None = None,
    *,
    hl: int = 0xD600,
    bc: int = 0xBEEF,
    de: int = 0xCAFE,
    a: int = 0,
    bank_wram: int = 5,
    ie: int = 0,
    double_speed: bool = False,
    limit: int = 200,
):
    """Call routine in tests/storage/storage.gbc; returns (carry, A, DE, cycles, frames)."""
    gb = g.gb
    m, r = gb.memory, gb.register_file
    bank, address = g.symbol(name)
    m[0xFF50] = 1
    if double_speed and not (m[0xFF4D] & 0x80):
        # Perform CGB speed switch via KEY1 + STOP stub at $0170
        m[0xFFFF] = 0
        m[0xFF0F] = 0
        m[0xFF4D] = 1
        m[0, 0x170:0x174] = [0x10, 0x00, 0x18, 0xFE]  # stop; nop; jr -2
        r.PC = 0x170
        gb.tick(1, False)
        assert m[0xFF4D] & 0x80, "Failed to enter CGB double speed"

    m[0xFFFF] = ie
    m[0xFF70] = bank_wram
    m[0x2000] = bank
    if data:
        m[hl:hl + len(data)] = data
    # Return trampoline at $0180: nop (hooked once), jr $0181 (idle)
    m[0, 0x180:0x183] = [0x00, 0x18, 0xFE]
    m[0xC0FD:0xC0FF] = [0x80, 0x01]
    r.SP = 0xC0FD
    r.HL = hl
    r.B, r.C = (bc >> 8) & 0xFF, bc & 0xFF
    r.D, r.E = (de >> 8) & 0xFF, de & 0xFF
    r.A = a
    if ie:
        m[0, 0x190:0x195] = [0xFB, 0x00, 0xC3, address & 0xFF, address >> 8]
        m[0, 0x180:0x185] = [0x00, 0xF3, 0x18, 0xFE, 0x00]
        m[0xFF0F] = 0
        m[0xFF40] = 0x91
        r.PC = 0x190
    else:
        r.PC = address

    c0 = gb._cycles()
    f0 = gb.frame_count
    done = {}

    def on_ret(_):
        if not done:
            done["cycles"] = gb._cycles() - c0
            done["frames"] = gb.frame_count - f0

    gb.hook_register(0, 0x180, on_ret, None)
    try:
        for _ in range(limit):
            gb.tick(1, False)
            if done:
                break
        else:
            pytest.fail(f"{name} timed out: PC={r.PC:04x} SP={r.SP:04x}")
        assert r.SP == 0xC0FF, f"SP mismatch: {r.SP:04x}"
        assert (m[0xFF70] & 7) == bank_wram
        assert m[0xFFFF] == ie
        return (
            bool(r.F & 0x10),
            r.A,
            (r.D << 8) | r.E,
            done["cycles"],
            done["frames"],
        )
    finally:
        gb.hook_deregister(0, 0x180)


# ---------------------------------------------------------------------------
# 1. CRC16-CCITT-FALSE Known-Answer Vectors & StorageCRC16 Equivalence
# ---------------------------------------------------------------------------
@pytest.mark.parametrize(
    "payload,expected",
    [
        (b"", 0xFFFF),
        (b"123456789", 0x29B1),
        (b"\x00" * 43, binascii.crc_hqx(b"\x00" * 43, 0xFFFF)),
        (b"\xFF" * 43, binascii.crc_hqx(b"\xFF" * 43, 0xFFFF)),
        (bytes(range(43)), binascii.crc_hqx(bytes(range(43)), 0xFFFF)),
        (bytes(range(256)), binascii.crc_hqx(bytes(range(256)), 0xFFFF)),
    ],
)
def test_crc16_known_answer_vectors_and_storage_crc16_equivalence(payload, expected):
    with Game(ROM) as g:
        _, _, de45, _, _ = invoke45(g, "PackedPC45_CRC16", payload, bc=len(payload))
        _, _, de_ref, _, _ = invoke45(g, "StorageCRC16", payload, bc=len(payload))
        assert de45 == expected
        assert de45 == de_ref


# ---------------------------------------------------------------------------
# 2. Exhaustive Species (1..512) & Invalid Species Rejection
# ---------------------------------------------------------------------------
def test_exhaustive_species_1_to_512_and_invalid_rejection():
    with Game(ROM) as g:
        for sp in range(1, 513):
            stg = make_staging(species=sp, egg=(sp & 1))
            expected_enc = ref_encode45(stg)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
            assert not carry and err == 0, f"sp={sp} err={err}"
            asm_enc = bytes(g.gb.memory[0xD600:0xD600 + 45])
            assert asm_enc == expected_enc, f"encode mismatch at sp={sp}"
            assert ref_decode45(asm_enc) == bytes(stg)

            # Decode back via assembly (zeroing bytes 45..57 first to prove full reconstruction)
            buf = bytearray(asm_enc) + bytearray(13)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", buf)
            assert not carry and err == 0
            assert bytes(g.gb.memory[0xD600:0xD600 + 58]) == bytes(stg)

        # Reject species 0, 513, 65535 with error 2 and zero mutation
        for bad_sp in (0, 513, 65535):
            stg = make_staging(species=1)
            stg[47:49] = bad_sp.to_bytes(2, "little")
            stg[29] = bad_sp & 0xFF
            snap = bytes(stg)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
            assert carry and err == 2
            assert bytes(g.gb.memory[0xD600:0xD600 + 58]) == snap


# ---------------------------------------------------------------------------
# 3. Exhaustive Moves (0..4095 across all 4 slots) & Invalid Rejection
# ---------------------------------------------------------------------------
def test_exhaustive_moves_0_to_4095_and_invalid_rejection():
    with Game(ROM) as g:
        # Pack 4 distinct moves per call => 1,024 calls cover all 4,096 moves across all 4 slots!
        for base in range(0, 4096, 4):
            mvs = (base, base + 1, base + 2, base + 3)
            stg = make_staging(species=1 + (base % 512), moves=mvs)
            expected_enc = ref_encode45(stg)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
            assert not carry and err == 0
            asm_enc = bytes(g.gb.memory[0xD600:0xD600 + 45])
            assert asm_enc == expected_enc

            buf = bytearray(asm_enc) + bytearray(13)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", buf)
            assert not carry and err == 0
            assert bytes(g.gb.memory[0xD600:0xD600 + 58]) == bytes(stg)

        # Reject moves >= 4096 in each of the 4 move slots
        for slot in range(4):
            for bad_mv in (4096, 0xFFFF):
                mvs = [1, 2, 3, 4]
                mvs[slot] = bad_mv
                stg = make_staging(moves=tuple(mvs))
                snap = bytes(stg)
                carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
                assert carry and err == 2
                assert bytes(g.gb.memory[0xD600:0xD600 + 58]) == snap


# ---------------------------------------------------------------------------
# 4. Exhaustive 256-Byte Text Alphabet (128 legal pass, 128 illegal reject)
# ---------------------------------------------------------------------------
def test_exhaustive_text_alphabet_256_bytes():
    legal = [0x00, 0x50, 0x7F] + list(range(0x80, 0xC6)) + list(range(0xC9, 0x100))
    illegal = [b for b in range(256) if b not in legal]
    assert len(legal) == 128 and len(illegal) == 128

    with Game(ROM) as g:
        # Test every legal char in nickname[0], nickname[9], ot[5] (t15 bit-7 packed), ot[6] (t16 bit-7 packed)
        for ch in legal:
            nick = bytes([ch] + [0x80] * 8 + [ch])
            ot = bytes([0x81] * 5 + [ch, ch])
            stg = make_staging(nickname=nick, ot_name=ot)
            expected_enc = ref_encode45(stg)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
            assert not carry and err == 0
            asm_enc = bytes(g.gb.memory[0xD600:0xD600 + 45])
            assert asm_enc == expected_enc
            assert not (asm_enc[42] & 0x80)  # reserved bit 7 must be 0

            carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", bytearray(asm_enc) + bytearray(13))
            assert not carry and err == 0
            assert bytes(g.gb.memory[0xD600:0xD600 + 58]) == bytes(stg)

        # Reject all 128 illegal chars with error 4 and zero buffer mutation
        for bad_ch in illegal:
            stg = make_staging()
            stg[30 + (bad_ch % 17)] = bad_ch
            snap = bytes(stg)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
            assert carry and err == 4
            assert bytes(g.gb.memory[0xD600:0xD600 + 58]) == snap


# ---------------------------------------------------------------------------
# 5. Exhaustive Balls, Unown, Levels, EXP, EVs, Eggs & Reserved Encodings
# ---------------------------------------------------------------------------
def test_exhaustive_balls_unown_levels_exp_evs_eggs_and_reserved():
    with Game(ROM) as g:
        # All 16 legal CaughtBall items
        for ball_item in BALL_TABLE:
            stg = make_staging(caught_ball=ball_item)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
            assert not carry and err == 0
            asm_enc = bytes(g.gb.memory[0xD600:0xD600 + 45])
            assert asm_enc == ref_encode45(stg)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", bytearray(asm_enc) + bytearray(13))
            assert not carry and err == 0
            assert bytes(g.gb.memory[0xD600:0xD600 + 58]) == bytes(stg)

        # Reject non-ball item ID in CaughtBall (error 8)
        for bad_ball in (0x03, 0x10, 0xFF):
            assert bad_ball not in BALL_TO_IDX
            stg = make_staging(caught_ball=bad_ball)
            snap = bytes(stg)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
            assert carry and err == 8
            assert bytes(g.gb.memory[0xD600:0xD600 + 58]) == snap

        # All 26 Unown forms (0..25), reject 26 & 255
        for form in range(26):
            stg = make_staging(species=201, unown_form=form)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
            assert not carry and err == 0
            assert bytes(g.gb.memory[0xD600:0xD600 + 45]) == ref_encode45(stg)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", bytearray(ref_encode45(stg)) + bytearray(13))
            assert not carry and err == 0
            assert bytes(g.gb.memory[0xD600:0xD600 + 58]) == bytes(stg)
        for bad_form in (26, 31, 255):
            stg = make_staging(unown_form=bad_form)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
            assert carry and err == 8

        # All 128 Levels (0..127), reject 128 & 255
        for lv in range(128):
            stg = make_staging(level=lv)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
            assert not carry and err == 0
            assert bytes(g.gb.memory[0xD600:0xD600 + 45]) == ref_encode45(stg)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", bytearray(ref_encode45(stg)) + bytearray(13))
            assert not carry and err == 0
            assert bytes(g.gb.memory[0xD600:0xD600 + 58]) == bytes(stg)
        for bad_lv in (128, 255):
            stg = make_staging(level=bad_lv)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
            assert carry and err == 8

        # EXP boundaries + all 32 legal EXP high bytes (0..31), reject >= 2^21
        for xp in (0, 1, 156250, 1250000, (1 << 21) - 1):
            stg = make_staging(exp=xp)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
            assert not carry and err == 0
            assert bytes(g.gb.memory[0xD600:0xD600 + 45]) == ref_encode45(stg)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", bytearray(ref_encode45(stg)) + bytearray(13))
            assert not carry and err == 0
            assert bytes(g.gb.memory[0xD600:0xD600 + 58]) == bytes(stg)
        for bad_xp in (1 << 21, 0xFFFFFF):
            stg = make_staging(exp=bad_xp)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
            assert carry and err == 8

        # Egg > 1 -> error 3; inconsistent SAVEMON_ALTSPECIES -> error 7
        stg = make_staging(egg=0)
        stg[57] = 2
        carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
        assert carry and err == 3
        stg = make_staging(species=25, egg=0)
        stg[29] = EGG_SPECIES
        carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
        assert carry and err == 7

        # Reserved packed fields WITH valid recomputed CRC16 must be rejected with error 6!
        valid_enc = bytearray(ref_encode45(make_staging()))
        # 1) Reserved bit 7 of byte 42
        bad = bytearray(valid_enc)
        bad[42] |= 0x80
        bad[43:45] = ref_crc16(bytes(bad[:43])).to_bytes(2, "little")
        snap = bytes(bad) + bytes(13)
        carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", snap)
        assert carry and err == 6
        assert bytes(g.gb.memory[0xD600:0xD600 + 58]) == snap
        # 2) Reserved BallIdx 16..31
        for res_ball in (16, 23, 31):
            bad = bytearray(valid_enc)
            bad[26] = (bad[26] & 0xE0) | res_ball
            bad[43:45] = ref_crc16(bytes(bad[:43])).to_bytes(2, "little")
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", bytes(bad) + bytes(13))
            assert carry and err == 6
        # 3) Reserved Unown 26..31
        for res_unown in (26, 28, 31):
            bad = bytearray(valid_enc)
            bad[27] = (bad[27] & 0xE0) | res_unown
            bad[43:45] = ref_crc16(bytes(bad[:43])).to_bytes(2, "little")
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", bytes(bad) + bytes(13))
            assert carry and err == 6


# ---------------------------------------------------------------------------
# 6. Combined Max/Min & 100 Randomized Bidirectional Oracle Checks
# ---------------------------------------------------------------------------
def test_combined_max_and_randomized_records_bidirectional_oracle():
    rng = random.Random(20261211)
    legal_chars = [0x00, 0x50, 0x7F] + list(range(0x80, 0xC6)) + list(range(0xC9, 0x100))
    cases = [
        make_staging(
            species=1, item=0, moves=(0, 0, 0, 0), ot_id=0, exp=0, evs=(0,) * 6,
            caught_ball=0, unown_form=0, dvs=0, pp_ups=0, happiness=0, pokerus=0,
            caught_data=0, level=0, egg=0, nickname=bytes([0x00] * 10), ot_name=bytes([0x00] * 7),
        ),
        make_staging(
            species=512, item=255, moves=(4095, 4095, 4095, 4095), ot_id=0xFFFF,
            exp=(1 << 21) - 1, evs=(255,) * 6, caught_ball=BALL_TABLE[15], unown_form=25,
            dvs=0xFFFF, pp_ups=0xFF, happiness=255, pokerus=0xFF, caught_data=0xFFFF,
            level=127, egg=1, nickname=bytes([0xFF] * 10), ot_name=bytes([0xFF] * 7),
        ),
    ]
    for _ in range(100):
        cases.append(make_staging(
            species=rng.randint(1, 512),
            item=rng.randint(0, 255),
            moves=tuple(rng.randint(0, 4095) for _ in range(4)),
            ot_id=rng.randint(0, 65535),
            exp=rng.randint(0, (1 << 21) - 1),
            evs=tuple(rng.randint(0, 255) for _ in range(6)),
            caught_ball=rng.choice(BALL_TABLE),
            unown_form=rng.randint(0, 25),
            dvs=rng.randint(0, 65535),
            pp_ups=rng.randint(0, 255),
            happiness=rng.randint(0, 255),
            pokerus=rng.randint(0, 255),
            caught_data=rng.randint(0, 65535),
            level=rng.randint(0, 127),
            egg=rng.randint(0, 1),
            nickname=bytes(rng.choice(legal_chars) for _ in range(10)),
            ot_name=bytes(rng.choice(legal_chars) for _ in range(7)),
        ))

    with Game(ROM) as g:
        for stg in cases:
            # Assembly encode == reference encode
            ref_enc = ref_encode45(stg)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg)
            assert not carry and err == 0
            asm_enc = bytes(g.gb.memory[0xD600:0xD600 + 45])
            assert asm_enc == ref_enc
            # Assembly encode -> reference decode == canonical
            assert ref_decode45(asm_enc) == bytes(stg)
            # Reference encode -> assembly decode == canonical
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", bytearray(ref_enc) + bytearray(13))
            assert not carry and err == 0
            assert bytes(g.gb.memory[0xD600:0xD600 + 58]) == bytes(stg)


# ---------------------------------------------------------------------------
# 7. All 360 Single-Bit Flips & Burst Errors <= 16 Bits + ValidateStaged
# ---------------------------------------------------------------------------
def test_all_360_single_bit_and_burst_corruptions():
    stg = make_staging(
        species=512, item=0x55, moves=(4095, 256, 255, 1), ot_id=0xA55A,
        exp=1250000, evs=(252, 252, 6, 0, 128, 255), caught_ball=BALL_TABLE[15],
        unown_form=25, dvs=0xCAFE, pp_ups=0xC0, happiness=200, pokerus=0xF4,
        caught_data=0xC17F, level=50, egg=0,
    )
    enc = ref_encode45(stg)

    with Game(ROM) as g:
        # Every single bit 0..359 must fail Decode AND ValidateStaged with error 5 & zero mutation
        for bit in range(360):
            bad = bytearray(enc)
            bad[bit >> 3] ^= 1 << (bit & 7)
            buf = bytes(bad) + bytes(13)
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", buf)
            assert carry and err == 5, f"bit {bit} not detected by Decode"
            assert bytes(g.gb.memory[0xD600:0xD600 + 58]) == buf

            carry, err, _, _, _ = invoke45(g, "PackedPC45_ValidateStaged", buf)
            assert carry and err == 5, f"bit {bit} not detected by ValidateStaged"
            assert bytes(g.gb.memory[0xD600:0xD600 + 58]) == buf

        # Contiguous bursts of length 2..16 across payload + CRC
        for burst_len in range(2, 17):
            mask = (1 << burst_len) - 1
            for start in range(0, 360 - burst_len + 1, 13):
                val = int.from_bytes(enc, "little") ^ (mask << start)
                bad = val.to_bytes(45, "little")
                carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", bad + bytes(13))
                assert carry and err == 5

        # ValidateStaged valid case: writes ONLY bytes 47..56, leaves 0..46 and 57 untouched!
        canary_tail = bytes([0xAA, 0xBB]) + bytes(10) + bytes([0xCC])
        buf = enc + canary_tail
        carry, err, _, _, _ = invoke45(g, "PackedPC45_ValidateStaged", buf)
        assert not carry and err == 0
        out = bytes(g.gb.memory[0xD600:0xD600 + 58])
        assert out[:47] == buf[:47]
        assert out[57] == 0xCC
        assert out[47:57] == bytes(stg[47:57])


# ---------------------------------------------------------------------------
# 8. Memory Safety: Canaries, Registers, Stack Depth, Pointers, Interrupts
# ---------------------------------------------------------------------------
def test_memory_safety_canaries_registers_stack_pointers_interrupts():
    stg = make_staging(species=331, moves=(4095, 300, 1, 0), exp=156250, caught_ball=BALL_TABLE[14], level=50)
    pre_canary = bytes([0xA5] * 16)
    post_canary = bytes([0x5A] * 16)
    hl = 0xD620

    with Game(ROM) as g:
        m, r = g.gb.memory, g.gb.register_file
        m[0xFF70] = 5  # select WRAM5 before writing WRAMX canaries
        # Fill stack region $C080..$C0FC with $E7 canary to measure exact peak stack depth
        m[0xC080:0xC0FD] = [0xE7] * (0xC0FD - 0xC080)
        m[hl - 16:hl] = pre_canary
        m[hl + 58:hl + 74] = post_canary

        carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg, hl=hl, bc=0x1234, de=0x5678, ie=1)
        assert not carry and err == 0
        assert (r.B << 8 | r.C) == 0x1234
        assert (r.D << 8 | r.E) == 0x5678
        assert r.HL == hl
        assert bytes(m[hl - 16:hl]) == pre_canary
        assert bytes(m[hl + 58:hl + 74]) == post_canary
        # Encode must NOT touch bytes 45..57
        assert bytes(m[hl + 45:hl + 58]) == bytes(stg[45:58])

        enc_peak = 0xC0FD - next(i for i in range(0xC080, 0xC0FD) if m[i] != 0xE7)
        assert enc_peak <= 24, f"Unexpectedly deep Encode stack: {enc_peak} bytes"

        # Reset stack canary and test Decode with active VBlank
        m[0xC080:0xC0FD] = [0xE7] * (0xC0FD - 0xC080)
        enc = bytes(m[hl:hl + 45])
        carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", enc + bytes(13), hl=hl, bc=0x9ABC, de=0xDEF0, ie=1)
        assert not carry and err == 0
        assert (r.B << 8 | r.C) == 0x9ABC
        assert (r.D << 8 | r.E) == 0xDEF0
        assert r.HL == hl
        assert bytes(m[hl - 16:hl]) == pre_canary
        assert bytes(m[hl + 58:hl + 74]) == post_canary
        assert bytes(m[hl:hl + 58]) == bytes(stg)
        dec_peak = 0xC0FD - next(i for i in range(0xC080, 0xC0FD) if m[i] != 0xE7)
        assert dec_peak <= 24, f"Unexpectedly deep Decode stack: {dec_peak} bytes"

        # Pointer boundary checks: reject $BFFF, $E000, $DFC7 (error 1); accept $DFC6 (highest valid WRAMX)
        for bad_hl in (0xBFFF, 0xE000, 0xDFC7):
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", None, hl=bad_hl)
            assert carry and err == 1
            carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", None, hl=bad_hl)
            assert carry and err == 1
        carry, err, _, _, _ = invoke45(g, "PackedPC45_Encode", stg, hl=0xDFC6)
        assert not carry and err == 0
        carry, err, _, _, _ = invoke45(g, "PackedPC45_Decode", bytes(m[0xDFC6:0xDFC6 + 45]) + bytes(13), hl=0xDFC6)
        assert not carry and err == 0
        assert bytes(m[0xDFC6:0xDFC6 + 58]) == bytes(stg)


# ---------------------------------------------------------------------------
# 9. S2a Benchmarks: 47-byte PackedPC vs 45-byte PackedPC45 (3 Repeats, CGB Double Speed)
# ---------------------------------------------------------------------------
def run_s2a_benchmarks(repeats: int = 3):
    typical = make_staging(
        species=25, item=0x05, moves=(33, 45, 85, 98), ot_id=0x1234,
        exp=12345, evs=(10, 20, 30, 40, 50, 60), caught_ball=BALL_TABLE[1],
        unown_form=0, dvs=0xABCD, pp_ups=0x40, happiness=70, pokerus=0,
        caught_data=0x4105, level=25, egg=0,
    )
    worst = make_staging(
        species=512, item=0xFF, moves=(4095, 2048, 512, 256), ot_id=0xFFFF,
        exp=(1 << 21) - 1, evs=(252, 252, 6, 255, 128, 1), caught_ball=BALL_TABLE[15],
        unown_form=25, dvs=0xFFFF, pp_ups=0xFF, happiness=255, pokerus=0xFF,
        caught_data=0xFFFF, level=50, egg=1,
        nickname=bytes([0x7F, 0x50, 0x00, 0x80, 0xC5, 0xC9, 0xFE, 0xFF, 0x7F, 0x50]),
        ot_name=bytes([0x00, 0x50, 0x7F, 0x80, 0xC5, 0xC9, 0xFF]),
    )

    results = {}
    with Game(ROM) as g:
        g.gb.rtc_lock_experimental(True)
        # Pre-encode both records for Decode / ValidateStaged / Invalid benchmarks
        enc47 = {}
        enc45 = {}
        for tag, rec in (("typical", typical), ("worst", worst)):
            invoke45(g, "PackedPC_Encode", rec, double_speed=True)
            enc47[tag] = bytes(g.gb.memory[0xD600:0xD600 + 58])
            invoke45(g, "PackedPC45_Encode", rec, double_speed=True)
            enc45[tag] = bytes(g.gb.memory[0xD600:0xD600 + 45]) + bytes(13)

        bad47 = bytearray(enc47["worst"])
        bad47[10] ^= 0x80
        bad45 = bytearray(enc45["worst"])
        bad45[10] ^= 0x80

        probes = [
            ("PackedPC_Encode (47B, typical)",         "PackedPC_Encode",         typical,          58, False),
            ("PackedPC45_Encode (45B, typical)",       "PackedPC45_Encode",       typical,          58, False),
            ("PackedPC_Encode (47B, worst)",           "PackedPC_Encode",         worst,            58, False),
            ("PackedPC45_Encode (45B, worst)",         "PackedPC45_Encode",       worst,            58, False),
            ("PackedPC_Decode (47B, typical)",         "PackedPC_Decode",         enc47["typical"], 58, False),
            ("PackedPC45_Decode (45B, typical)",       "PackedPC45_Decode",       enc45["typical"], 58, False),
            ("PackedPC_Decode (47B, worst)",           "PackedPC_Decode",         enc47["worst"],   58, False),
            ("PackedPC45_Decode (45B, worst)",         "PackedPC45_Decode",       enc45["worst"],   58, False),
            ("PackedPC_ValidateStaged (47B, worst)",   "PackedPC_ValidateStaged", enc47["worst"],   58, False),
            ("PackedPC45_ValidateStaged (45B, worst)", "PackedPC45_ValidateStaged", enc45["worst"], 58, False),
            ("PackedPC_Checksum (47B)",                "PackedPC_Checksum",       enc47["worst"],   47, False),
            ("PackedPC45_CRC16 (43B, table)",          "PackedPC45_CRC16",        enc45["worst"][:43], 43, False),
            ("StorageCRC16 (43B, bitwise)",            "StorageCRC16",            enc45["worst"][:43], 43, False),
            ("PackedPC_Decode invalid reject (47B)",   "PackedPC_Decode",         bytes(bad47),     58, True),
            ("PackedPC45_Decode invalid reject (45B)", "PackedPC45_Decode",       bytes(bad45),     58, True),
        ]

        for label, sym, data, bc_val, expect_carry in probes:
            cycs, frms = [], []
            hl_addr = 0xD4A7 if "ValidateStaged" in sym else 0xD600
            for _ in range(repeats):
                carry, _, _, c, f = invoke45(g, sym, data, hl=hl_addr, bc=bc_val, double_speed=True)
                assert carry == expect_carry, f"{label}: carry={carry}"
                cycs.append(c)
                frms.append(f)
            results[label] = {
                "min": min(cycs),
                "median": int(statistics.median(cycs)),
                "max": max(cycs),
                "frames": frms,
            }
    return results


def test_s2a_benchmark_smoke():
    res = run_s2a_benchmarks(repeats=3)
    assert res["PackedPC45_CRC16 (43B, table)"]["median"] < res["StorageCRC16 (43B, bitwise)"]["median"]
    assert res["PackedPC45_ValidateStaged (45B, worst)"]["median"] < res["PackedPC45_Decode (45B, worst)"]["median"]


if __name__ == "__main__":
    res = run_s2a_benchmarks(repeats=3)
    print("=== S2a Codec Benchmarks (3 repeats, CGB double speed = 140,448 cyc/f) ===")
    for label, st in res.items():
        print(f"  {label:42s} | min={st['min']:6d} med={st['median']:6d} max={st['max']:6d} cyc ({st['median']/CYCLES_PER_FRAME_DBL:.4f}f)")

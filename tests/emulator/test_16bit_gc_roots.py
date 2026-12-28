"""Every RAM label that holds a species or move ID is a garbage-collection root.

The ID tables' collection (engine/16/table_functions.asm) keeps only the IDs it
finds in the RAM it scans: an ID held anywhere else across an allocation can be
freed and reused for another index. This test lists the RAM labels the build
defines (ram/*.asm, struct macro fields included) whose names say they hold a
species or move, and fails unless each one's bytes are scanned by the
collection, or the label is in ALLOWED below with the reason it needs no scan.

A new label named like a species or move field must be added to the
collection's roots, or to ALLOWED with its reason (it holds a 16-bit index, a
slot number, a copy of a root, or an ID that never lives across an allocation).
Names are the only signal: a field named otherwise is not caught (see
TESTING.md)."""

import re
from functools import cache

from harness import ROOT, ROM

SYM = ROM.with_suffix(".sym")
GC = ROOT / "engine/16/table_functions.asm"
NUM_MOVES = 4
PARTY_LENGTH = 6

# Names that say a label holds a species or move ID. Fields with "Index" in
# their name hold 16-bit indexes and are left out.
NAME = re.compile(r"(Species|Move|Moves|MoveStruct|MoveStructAnimation)$|Species(?!High)|Mon\d*Moves")
SKIP = re.compile(r"Index|Indexes|Name|End$")

ALLOWED = {
    # IDs that never live across an allocation
    "wBufferMonAltSpecies": "the ID or EGG of wBufferMon (a root), or a PC icon's species, "
                            "stored in the icon list before the next allocation",
    "wPokeAnimSpeciesOrUnown": "wPokeAnimSpecies (a root), or an Unown's letter",
    # 16-bit indexes, never IDs
    "wDebugGiveSpecies": "a big-endian 16-bit index",
    "wDebugGiveMoves": "big-endian 16-bit indexes",
    "wPokepicWildSpecies": "a 16-bit index",
    "wDexTrackerSpecies": "a 16-bit index",
    "wLastKOWildSpecies": "a 16-bit index",
    "wDexGridCellSpecies": "a 16-bit index",
    "wGuideSpecies": "a 16-bit index (Field Guide)",
    "wEncodedBufferMonAltSpecies": "index high bits and the Egg bit (the saved form)",
    "wTempMailSpecies": "an index low byte (the mail's Nationality holds the high byte)",
    "wLinkPartySpecies": "the link payload's species list: 0 per mon (engine/link/link_indexes.asm)",
    # copies of roots
    "wPartySpecies": "mirrors wPartyMon1-6Species (and $ff list end)",
    "wOTPartySpecies": "mirrors wOTPartyMon1-6Species",
    # numbers, flags and slots, not IDs
    "wTrainerInfoShowPlayerMoves": "a page flag",
    "wNumMoves": "a move count",
    "wSwappingMove": "a move slot",
    "wAIPredictMoves": "a bit field of move slots",
}

# Labels by pattern: (regular expression, reason)
ALLOWED_PATTERNS = (
    (r"wHallOfFame(PokemonList|Temp)Mon\dSpecies", "a 16-bit index (GetHallOfFameParty)"),
    (r"wLinkPlayerPartyMon\d(Species|Moves)", "link payload: index low bytes, their high bits "
     "packed apart (engine/link/link_indexes.asm)"),
    (r"w3_d(202|742)Mon\d(Species|Moves)", "an unused Battle Tower struct: no code reads or writes it"),
    (r"wBT_OTTempMon[23](Species|Moves)", "copies of wBT_OTTrainer's records (roots while BT_RECORDS_F "
     "is set), read into the battle's party"),
)

# Struct lengths of the collection's struct scans, as (label, label) differences.
STRUCT_FIELDS = {
    "PARTYMON_STRUCT_LENGTH": ("wPartyMon2", "wPartyMon1"),
    "NICKNAMED_MON_STRUCT_LENGTH": ("wBT_OTMon2", "wBT_OTMon1"),
}


@cache
def symbols():
    """name -> (bank, address) for RAM labels (WRAM, SRAM, HRAM)."""
    out = {}
    for line in SYM.read_text().splitlines():
        m = re.match(r"([0-9a-f]+):([0-9a-f]{4}) (\S+)$", line)
        if not m:
            continue
        bank, address, name = int(m.group(1), 16), int(m.group(2), 16), m.group(3)
        if 0xA000 <= address < 0xE000 or 0xFF80 <= address < 0xFFFF:
            out.setdefault(name, (bank, address))
    return out


def value(expr):
    """Evaluate an operand of the collection's macros: symbols and constants."""
    syms = symbols()
    consts = {"PARTY_LENGTH": PARTY_LENGTH, "NUM_MOVES": NUM_MOVES,
              "BATTLETOWER_ENEMY_PARTY_LENGTH": 6}
    for name, (a, b) in STRUCT_FIELDS.items():
        consts[name] = syms[a][1] - syms[b][1]

    def word(m):
        name = m.group(0)
        if name in consts:
            return str(consts[name])
        if name in syms:
            return str(syms[name][1])
        raise KeyError(f"unknown name in the roots: {name}")
    return eval(re.sub(r"[A-Za-z_]\w*", word, expr), {})


def bank_of(expr):
    for name in re.findall(r"[A-Za-z_]\w*", expr):
        if name in symbols():
            return symbols()[name][0]
    return 0


@cache
def roots():
    """(bank, address) of every byte the collection scans."""
    text = GC.read_text().replace("\\\n", " ")
    out = set()
    moves = range(NUM_MOVES)
    for line in text.splitlines():
        code = line.split(";")[0].strip()
        repeat = moves if "___move" in code else (0,)
        for move in repeat:
            c = code.replace("___move", str(move))
            m = re.match(r"___conversion_bitmap_check_structs\s+(.+?),\s*(.+?),\s*(.+?),\s*\.set_bit", c)
            if m:
                start, length, count = (value(g) for g in m.groups())
                out |= {(bank_of(m.group(1)), start + i * length) for i in range(count)}
                continue
            m = re.match(r"___conversion_bitmap_check_values\s+\.set_bit,\s*(.+)", c)
            if m:
                for operand in m.group(1).split(","):
                    out.add((bank_of(operand), value(operand)))
                continue
            m = re.match(r"ld a, \[(w\w+(?:\s*\+\s*\d+)?)\]$", c)
            if m and m.group(1) != "wStateFlags":
                out.add((bank_of(m.group(1)), value(m.group(1))))
    # Bill's PC: wBillsPC_PartyList, PARTY_LENGTH + MONS_PER_BOX + 2 bytes, while it is open
    assert "ld hl, wBillsPC_PartyList" in text and "PARTY_LENGTH + MONS_PER_BOX + 2" in text
    bank, start = symbols()["wBillsPC_PartyList"]
    out |= {(bank, start + i) for i in range(PARTY_LENGTH + 20 + 2)}
    return frozenset(out)


def width(name):
    return NUM_MOVES if name.endswith("Moves") else 1


def candidates():
    return sorted(name for name in symbols() if NAME.search(name) and not SKIP.search(name)
                  and "." not in name)


def uncovered():
    out = []
    for name in candidates():
        bank, address = symbols()[name]
        if 0xA000 <= address < 0xC000:
            continue  # SRAM: saved fields hold 16-bit indexes (test_16bit_saved_species)
        if not all((bank, address + i) in roots() for i in range(width(name))):
            out.append(name)
    return out


def test_roots_parse():
    # the scan is read from the collection's source: it must find the usual roots
    found = roots()
    for name in ("wPartyMon1Species", "wPartyMon6Moves", "wOTPartyMon3Species", "wBreedMon2Moves",
                 "wBattleMonSpecies", "wCurMove", "wDexGridSpecies", "wPokeAnimSpecies",
                 "wEggMonMoves", "wRoamMon3Species", "wBillsPC_BoxList"):
        bank, address = symbols()[name]
        assert (bank, address) in found, name


def allowed(name):
    return name in ALLOWED or any(re.fullmatch(p, name) for p, _ in ALLOWED_PATTERNS)


def test_every_id_label_is_a_root_or_allowed():
    missing = [name for name in uncovered() if not allowed(name)]
    assert not missing, ("labels that hold species or move IDs but are not collection roots: "
                         "add them to engine/16/table_functions.asm, or to ALLOWED with a reason: "
                         + ", ".join(missing))


def ram_source():
    return "\n".join(p.read_text() for p in sorted((ROOT / "ram").glob("*.asm")))


def test_allowed_labels_are_needed():
    # every allow-list entry names a label that is not a root; one this build
    # lacks must still be in ram/*.asm (debug-only labels)
    gone = [name for name in ALLOWED if name not in symbols() and name + "::" not in ram_source()]
    roots_now = [name for name in ALLOWED if name in symbols() and name not in uncovered()]
    assert not gone, f"ALLOWED labels that no longer exist: {gone}"
    assert not roots_now, f"ALLOWED labels that are roots now: {roots_now}"
    for pattern, _ in ALLOWED_PATTERNS:
        assert any(re.fullmatch(pattern, name) for name in uncovered()), pattern


def test_battle_tower_records_are_scanned():
    # the six records of wBT_OTTrainer, though only three have labels, and the
    # scratch record wBT_OTTempMon1
    bank, start = symbols()["wBT_OTMon1Species"]
    stride = symbols()["wBT_OTMon2"][1] - symbols()["wBT_OTMon1"][1]
    moves = symbols()["wBT_OTMon1Moves"][1]
    for n in range(6):
        assert (bank, start + n * stride) in roots(), n
        for m in range(NUM_MOVES):
            assert (bank, moves + n * stride + m) in roots(), (n, m)
    for name, width in (("wBT_OTTempMon1Species", 1), ("wBT_OTTempMon1Moves", NUM_MOVES)):
        bank, address = symbols()[name]
        assert all((bank, address + m) in roots() for m in range(width)), name

"""Make the identity-mode home conversion routines map a few indexes above 255.

ID16_IDENTITY is on, so no real species or move index passes 255. To test the
code that stores 16-bit indexes, these hooks answer for the given pairs and
return at once; every other value runs the identity routine:

- GetPokemonIDFromIndex (also GetMoveIDFromIndex in identity mode) turns a
  fake index into its stand-in ID, wherever it is called from.
- GetPokemonIndexFromID and GetMoveIndexFromID turn a stand-in ID into its
  fake index only when called from the "Stored Mon Indexes" section (the
  pack routines). Everywhere else the stand-in stays the real species or move
  with that ID, so base data, pics and learnsets still work.

Pick stand-in IDs that a test does not use for anything else.
"""

import re

SPECIES = {300: 0xF0}  # 16-bit species index: its stand-in 8-bit ID
MOVES = {301: 0xF1}
SECTION = "Stored Mon Indexes"


def section_range(game, name=SECTION):
    """(bank, first, last) address of a ROMX section, from the map file."""
    bank = None
    for line in game.rom.with_suffix(".map").read_text().splitlines():
        m = re.match(r"ROMX bank #(\d+)", line)
        if m:
            bank = int(m.group(1))
        m = re.search(r'SECTION: \$(\w+)-\$(\w+) .*\["(.*)"\]', line)
        if m and m.group(3) == name:
            return bank, int(m.group(1), 16), int(m.group(2), 16)
    raise AssertionError(f"section {name} not in the map")


def install(game, species=None, moves=None):
    species = SPECIES if species is None else species
    moves = MOVES if moves is None else moves
    rf = game.gb.register_file
    mem = game.gb.memory
    hrom = game.symbol("hROMBank")[1]
    bank, first, last = section_range(game)
    to_id = {**species, **moves}
    assert len(to_id) == len(species) + len(moves), "an index is both a species and a move"
    species_index = {v: k for k, v in species.items()}
    move_index = {v: k for k, v in moves.items()}

    def return_address():
        return mem[rf.SP] | mem[rf.SP + 1] << 8

    def ret():
        rf.PC = return_address()
        rf.SP += 2

    def index_from(table):
        def hook(_):
            if rf.A in table and mem[hrom] == bank and first <= return_address() <= last + 1:
                rf.HL = table[rf.A]
                ret()
        return hook

    def id_from_index(_):
        if rf.HL in to_id:
            rf.A = to_id[rf.HL]
            ret()

    assert game.symbol("GetPokemonIDFromIndex") == game.symbol("GetMoveIDFromIndex")
    for name, hook in (("GetPokemonIndexFromID", index_from(species_index)),
                       ("GetMoveIndexFromID", index_from(move_index)),
                       ("GetPokemonIDFromIndex", id_from_index)):
        game.gb.hook_register(*game.symbol(name), hook, None)

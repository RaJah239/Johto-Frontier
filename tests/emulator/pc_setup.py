"""Fixtures for Bill's PC: fill every box and open the real PC screen."""

from battle_setup import queue_script

NUM_BOXES = 25
MONS_PER_BOX = 20
MONDB_ENTRIES = 174  # per PokeDB bank
# entries used in each PokeDB bank (500 total)
DB_ENTRIES = (174, 174, 152)
assert sum(DB_ENTRIES) == NUM_BOXES * MONS_PER_BOX


def _sram(game, name):
    return game.symbol(name)


def db_location(index):
    """PokeDB bank (0-based) and 1-based entry fill_pc gives mon index."""
    for db, count in enumerate(DB_ENTRIES):
        if index < count:
            return db, index + 1
        index -= count
    raise IndexError(index)


def slot_db(game, box, slot):
    """0-based PokeDB bank of 0-based box slot, from its Banks/BanksHi bits."""
    stride = _sram(game, "sNewBox2Entries")[1] - _sram(game, "sNewBox1Entries")[1]
    mem = game.gb.memory
    db = 0
    for bit, name in enumerate(("sNewBox1Banks", "sNewBox1BanksHi")):
        bank, addr = _sram(game, name)
        db |= (mem[bank, addr + box * stride + slot // 8] >> (slot % 8) & 1) << bit
    return db


def fill_pc(game):
    """Store 500 distinct-looking mons (25 boxes x 20) directly in SRAM.

    Only what a box screen reads is written: species (an index low byte),
    AltSpecies (index high bits and the Egg bit),
    DVs, the box entry/bank tables and the WRAM used-entry flags. Checksums are
    not written, so these mons would show as Bad Eggs if opened with Stats.
    """
    entries0 = _sram(game, "sNewBox1Entries")
    bank_bits = (_sram(game, "sNewBox1Banks"), _sram(game, "sNewBox1BanksHi"))
    stride = _sram(game, "sNewBox2Entries")[1] - entries0[1]
    mon1 = _sram(game, "sNewBoxMons1Mon1Species")
    length = _sram(game, "sNewBoxMons1Mon2Species")[1] - mon1[1]
    dv_off = _sram(game, "sNewBoxMons1Mon1DVs")[1] - mon1[1]
    alt_off = _sram(game, "sNewBoxMons1Mon1AltSpecies")[1] - mon1[1]
    level_off = alt_off - 1
    bank_bases = [_sram(game, f"sNewBoxMons{n + 1}Mon1Species") for n in range(len(DB_ENTRIES))]
    used = [bytearray((MONDB_ENTRIES + 7) // 8) for _ in DB_ENTRIES]

    mem = game.gb.memory
    for index in range(NUM_BOXES * MONS_PER_BOX):
        box, slot = divmod(index, MONS_PER_BOX)
        db, entry = db_location(index)
        species = index % 251 + 1
        sbank, saddr = bank_bases[db]
        base = saddr + (entry - 1) * length
        mem[sbank, base] = species
        mem[sbank, base + level_off] = 5
        mem[sbank, base + alt_off] = 0  # index high bits 0, not an Egg
        mem[sbank, base + dv_off:base + dv_off + 2] = bytes((0x55, 0x55))
        used[db][(entry - 1) // 8] |= 1 << ((entry - 1) % 8)
        mem[entries0[0], entries0[1] + box * stride + slot] = entry
        for bit, (fbank, faddr) in enumerate(bank_bits):
            flag = faddr + box * stride + slot // 8
            value = mem[fbank, flag]
            mask = 1 << (slot % 8)
            mem[fbank, flag] = value | mask if db >> bit & 1 else value & ~mask
    for n, data in enumerate(used):
        game.write(f"wPokeDB{n + 1}UsedEntries", bytes(data))


def open_bills_pc(game, limit=2400):
    """Run the real pocket-PC script and pick Bill's PC (first entry).

    Returns once the storage screen's main loop is running.
    """
    game.hook("ManageBoxes")
    game.hits.discard("ManageBoxes")
    queue_script(game, "Script_LoadPocketPC_Register")
    game.until(lambda: "ManageBoxes" in game.hits, limit=limit, button="a")
    # ManageBoxes shares its address with ManageBoxes.loop, which benchmarks hook.
    game.gb.hook_deregister(*game.symbol("ManageBoxes"))
    game._hooks.discard("ManageBoxes")
    game.tick(120)  # fade-in finishes

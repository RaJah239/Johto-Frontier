"""Fixtures for Bill's PC: fill every box and open the real PC screen."""

from battle_setup import queue_script

NUM_BOXES = 16
MONS_PER_BOX = 20
DB_ENTRIES = (174, 146)  # entries used in PokeDB bank 1 / bank 2 (320 total)


def _sram(game, name):
    return game.symbol(name)


def fill_pc(game):
    """Store 320 distinct-looking mons (16 boxes x 20) directly in SRAM.

    Only what a box screen reads is written: species (an index low byte),
    AltSpecies (index high bits and the Egg bit),
    DVs, the box entry/bank tables and the WRAM used-entry flags. Checksums are
    not written, so these mons would show as Bad Eggs if opened with Stats.
    """
    entries0, banks0 = _sram(game, "sNewBox1Entries"), _sram(game, "sNewBox1Banks")
    stride = _sram(game, "sNewBox2Entries")[1] - entries0[1]
    mon1 = _sram(game, "sNewBoxMons1Mon1Species")
    length = _sram(game, "sNewBoxMons1Mon2Species")[1] - mon1[1]
    dv_off = _sram(game, "sNewBoxMons1Mon1DVs")[1] - mon1[1]
    alt_off = _sram(game, "sNewBoxMons1Mon1AltSpecies")[1] - mon1[1]
    level_off = alt_off - 1
    bank_bases = (mon1, _sram(game, "sNewBoxMons2Mon1Species"))
    used = [bytearray((n + 7) // 8) for n in DB_ENTRIES]

    mem = game.gb.memory
    for index in range(NUM_BOXES * MONS_PER_BOX):
        box, slot = divmod(index, MONS_PER_BOX)
        db = 0 if index < DB_ENTRIES[0] else 1
        entry = index + 1 if db == 0 else index - DB_ENTRIES[0] + 1
        species = index % 251 + 1
        sbank, saddr = bank_bases[db]
        base = saddr + (entry - 1) * length
        mem[sbank, base] = species
        mem[sbank, base + level_off] = 5
        mem[sbank, base + alt_off] = 0  # index high bits 0, not an Egg
        mem[sbank, base + dv_off:base + dv_off + 2] = bytes((0x55, 0x55))
        used[db][(entry - 1) // 8] |= 1 << ((entry - 1) % 8)
        mem[entries0[0], entries0[1] + box * stride + slot] = entry
        flag = banks0[1] + box * stride + slot // 8
        value = mem[banks0[0], flag]
        mem[banks0[0], flag] = value | (1 << (slot % 8)) if db else value & ~(1 << (slot % 8))
    for name, data in (("wPokeDB1UsedEntries", used[0]), ("wPokeDB2UsedEntries", used[1])):
        game.write(name, bytes(data))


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

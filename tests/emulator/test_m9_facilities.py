"""M9 Section 7: Interactive Battle Factory exchange and Battle Tower defeat/reload acceptance tests."""
import sys
from pathlib import Path
import pytest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))

from harness import Game, ROM, read_identity
from test_debug_gift_save import continue_game
from benchmark_facilities import prepare_base_states, seed_rng, call_probe
from benchmark_storage import CycleProfiler
from test_m8b2 import _queue_script, _seed_in_progress_challenge, _boot_overworld, _script_opcodes

MOVEDEV_ROM = ROOT / "johtofrontier_movedev.gbc"


def _parse_factory_team(raw: bytes):
    """Parse 428-byte sBattleFactoryTeam / sBattleFactoryOffers snapshot.

    Layout (see ram/sram.asm & engine/events/battle_tower/factory.asm):
      byte 0: count (0..6)
      bytes 1..6: species high bytes (6)
      byte 7: terminator ($ff)
      bytes 8..8+6*48-1: 6 * PARTYMON_STRUCT_LENGTH (48B) party structs
        (in each struct: +0 species low byte, +1 item, +2..5 move low bytes,
         +23..26 PP, +31 level; move high bytes stored in trailing 24B/section)
    """
    count = raw[0]
    hi_bytes = raw[1:7]
    mons = []
    base = 8
    for i in range(count):
        st = raw[base + i * 48 : base + (i + 1) * 48]
        sp_word = st[0] | (hi_bytes[i] << 8)
        item = st[1]
        moves_lo = tuple(st[2:6])
        pp = tuple(st[23:27])
        level = st[31]
        mons.append({
            "species_word": sp_word,
            "item": item,
            "moves_lo": moves_lo,
            "pp": pp,
            "level": level,
            "struct": st,
        })
    return count, mons


def _enter_factory_menu(g):
    g.hook("BattleFactory_Menu")
    g.hits.discard("BattleFactory_Menu")
    bank, addr = g.symbol("BattleTowerHallway_MapEvents")
    group, number = g.gb.memory[bank, addr + 9 : addr + 11]
    from battle_setup import queue_warp
    queue_warp(g, group, number, 3, 7)
    g.until(lambda: "BattleFactory_Menu" in g.hits, limit=6000)
    g.tick(30)


@pytest.fixture(scope="module")
def base_states():
    return prepare_base_states()


def test_m9_factory_interactive_summary_cancel_accept_and_cold_reload(base_states):
    """Exercise real BattleFactory_Menu: view summary, cancel exchange (no mutation),
    then perform exchange, verify exact slot replacement/field preservation/no duplication,
    exit to restore original party, and verify cold-boot reload from cartridge SRAM."""
    with Game(ROM) as g:
        g.load_state(base_states["empty"])
        seed_rng(g, 17, 83)
        party_before = read_identity(g, "wPartySpecies", 4)
        # Read original party held items from saved baseline so restoration matches SRAM
        mon_len = 48
        p1_bank, p1_addr = g.symbol("wPartyMon1Item")
        items_before = [g.gb.memory[p1_bank, p1_addr + idx * mon_len] for idx in range(3)]

        g.write("wBattleFactoryMode", b"\x01")
        g.write("sNrOfBeatenBattleTowerTrainers", b"\x00")
        g.write("sBTTrainers", b"\xFF" * 3)

        watch = ("BattleFactory_SaveTeam", "StorageProdLoadPokemonData")
        prof = CycleProfiler(g, watch)
        try:
            g.hook("FactoryMenu_Summary")
            g.hits.discard("FactoryMenu_Summary")
            _enter_factory_menu(g)
            team_before = bytes(g.read("sBattleFactoryTeam", 428))
            offers_before = bytes(g.read("sBattleFactoryOffers", 428))
            cnt_before, mons_before = _parse_factory_team(team_before)
            cnt_offers, offers = _parse_factory_team(offers_before)
            assert cnt_before == 6
            assert cnt_offers == 6

            # 1. Open Summary screen (Move cursor to slot 0, press START) and verify tilemap renders
            g.press("down", 2, 20)  # cursor 6 -> 7 (Exchange)
            g.press("down", 2, 20)  # cursor 7 -> 0 (slot 0)
            g.press("start", 2, 40)
            assert "FactoryMenu_Summary" in g.hits
            # Verify tilemap is non-blank (Pokémon/move summary rendered)
            tm_bank, tm_addr = g.symbol("wTilemap")
            tilemap = bytes(g.gb.memory[tm_bank, tm_addr : tm_addr + 360])
            assert any(b != 0x7F and b != 0x00 for b in tilemap)
            # Exit Summary back to BattleFactory_Menu
            for _ in range(4):
                g.press("b", 2, 25)

            # 2. Enter Exchange -> select outgoing 0 -> enter replacements -> press B twice to CANCEL
            # First focus Continue (cursor=6) via B, then Right -> Exchange (7)
            g.press("b", 2, 20)
            for btn in ("right", "a", "a", "up", "a"):
                g.press(btn, 2, 20)
            # Now in FACTORY_SELECT_REPLACEMENTS: press B twice to back out completely
            g.press("b", 2, 25)  # back to FACTORY_SELECT_OUTGOING
            g.press("b", 2, 25)  # back to FACTORY_REVIEW_TEAM (cancelled!)
            assert bytes(g.read("sBattleFactoryTeam", 428)) == team_before
            assert prof.snapshot()["BattleFactory_SaveTeam"]["calls"] == 1  # only initial entry save

            # 3. Perform actual interactive exchange: swap outgoing slot 0 with offer 0
            # Cursor is on Exchange (7) after cancelling
            for btn in ("a", "a", "up", "a", "a", "up", "a"):
                g.press(btn, 2, 20)
            g.until(lambda: prof.stats["BattleFactory_SaveTeam"]["calls"] >= 2, limit=2000)
            # Continue out of FACTORY_REVIEW_FINAL_TEAM
            g.press("a", 2, 20)
            g.until(lambda: prof.stats["StorageProdLoadPokemonData"]["calls"] >= 1, limit=2000, button="a")
            snap = prof.snapshot()
        finally:
            prof.close()

        team_after = bytes(g.read("sBattleFactoryTeam", 428))
        cnt_after, mons_after = _parse_factory_team(team_after)
        assert cnt_after == 6
        assert snap["BattleFactory_SaveTeam"]["calls"] == 2
        # Slot 0 must now match Offer 0's species, item, moves, PP, level
        assert mons_after[0]["species_word"] == offers[0]["species_word"]
        assert mons_after[0]["item"] == offers[0]["item"]
        assert mons_after[0]["moves_lo"] == offers[0]["moves_lo"]
        assert mons_after[0]["pp"] == offers[0]["pp"]
        assert mons_after[0]["level"] == offers[0]["level"]
        # Slots 1..5 preserved intact
        for idx in range(1, 6):
            assert mons_after[idx]["struct"] == mons_before[idx]["struct"]
            assert mons_after[idx]["species_word"] == mons_before[idx]["species_word"]
        # No rental duplication or loss (6 distinct species)
        assert len({m["species_word"] for m in mons_after}) == 6
        # Original player party & held items restored
        assert read_identity(g, "wPartySpecies", 4) == party_before
        for idx, itm in enumerate(items_before):
            assert g.gb.memory[p1_bank, p1_addr + idx * mon_len] == itm

        ram2, rtc2 = g.export_cartridge()

    # 4. Cold boot from cartridge SRAM verifies exchanged team and original party
    with _boot_overworld(ram2, rtc2) as g:
        assert bytes(g.read("sBattleFactoryTeam", 428)) == team_after
        assert read_identity(g, "wPartySpecies", 4) == party_before
        for idx, itm in enumerate(items_before):
            assert g.gb.memory[p1_bank, p1_addr + idx * mon_len] == itm


@pytest.mark.skipif(not MOVEDEV_ROM.exists(), reason="requires johtofrontier_movedev.gbc")
def test_m9_factory_interactive_exchange_movedev_extended():
    """Verify interactive BattleFactory_Menu exchange preserves extended species (>255)
    and extended moves (>255) on movedev through commit and cold-boot reload."""
    from opening import reach_town
    with Game(MOVEDEV_ROM) as g:
        g.gb.rtc_lock_experimental(True)
        reach_town(g)
        seed_rng(g, 17, 83)
        party_before = read_identity(g, "wPartySpecies", 4)
        call_probe(g, "StorageProdSaveFull")
        ram_init, rtc_init = g.export_cartridge()

    with Game(MOVEDEV_ROM, ram=ram_init, rtc=rtc_init) as g:
        g.gb.rtc_lock_experimental(True)
        continue_game(g)
        g.tick(10)
        seed_rng(g, 17, 83)
        g.write("wBattleFactoryMode", b"\x01")
        g.write("sNrOfBeatenBattleTowerTrainers", b"\x00")
        g.write("sBTTrainers", b"\xFF" * 3)

        watch = ("BattleFactory_SaveTeam", "StorageProdLoadPokemonData")
        prof = CycleProfiler(g, watch)
        try:
            _enter_factory_menu(g)
            # Patch Offer 0 in sBattleFactoryOffers to extended species 256 ($0100) and
            # extended move 256 ($0100) + 4095 ($0FFF) + Tackle (33) + 0
            # First inspect where move high bytes live in sBattleFactoryOffers
            off_bank, off_addr = g.symbol("sBattleFactoryOffers")
            # Species 256: low byte = 0x00, high byte = 0x01
            g.gb.memory[off_bank, off_addr + 1] = 0x01  # species high byte for slot 0
            g.gb.memory[off_bank, off_addr + 8 + 0] = 0x00  # species low byte for slot 0
            # Move low bytes for slot 0: 0x00 (256), 0xFF (4095), 33 (Tackle), 0
            g.gb.memory[off_bank, off_addr + 8 + 2] = 0x00
            g.gb.memory[off_bank, off_addr + 8 + 3] = 0xFF
            g.gb.memory[off_bank, off_addr + 8 + 4] = 33
            g.gb.memory[off_bank, off_addr + 8 + 5] = 0x00
            # Move high nibbles are packed in struct bytes +18 (moves 0,1) and +19 (moves 2,3)
            g.gb.memory[off_bank, off_addr + 8 + 18] = 0xF1  # move0 hi=1 (256), move1 hi=0xF (4095)
            g.gb.memory[off_bank, off_addr + 8 + 19] = 0x00  # move2 hi=0, move3 hi=0

            # Perform interactive exchange: outgoing slot 0 <-> offer 0
            for btn in ("right", "a", "a", "up", "a", "a", "up", "a"):
                g.press(btn, 2, 20)
            g.until(lambda: prof.stats["BattleFactory_SaveTeam"]["calls"] >= 2, limit=2000)
            g.press("a", 2, 20)
            g.until(lambda: prof.stats["StorageProdLoadPokemonData"]["calls"] >= 1, limit=2000, button="a")
        finally:
            prof.close()

        team_after = bytes(g.read("sBattleFactoryTeam", 428))
        cnt_after, mons_after = _parse_factory_team(team_after)
        assert cnt_after == 6
        assert mons_after[0]["species_word"] == 256
        assert mons_after[0]["moves_lo"][:3] == (0x00, 0xFF, 33)
        assert mons_after[0]["struct"][18] == 0xF1
        assert mons_after[0]["struct"][19] == 0x00
        assert read_identity(g, "wPartySpecies", 4) == party_before
        ram2, rtc2 = g.export_cartridge()

    # Cold boot on movedev verifies extended species & move words persisted
    with Game(MOVEDEV_ROM, ram=ram2, rtc=rtc2) as g:
        g.gb.rtc_lock_experimental(True)
        for name in ("StorageProdLoad", "StorageRepairAndRecover", "PlayerEvents", "TryLoadSaveFile", "StorageReferenceFailure", "StorageLoadGame", "StorageSelectCommittedImage"):
            g.hook(name)
        for _ in range(400):
            if "PlayerEvents" in g.hits:
                break
            g.press("start", 2, 20)
            g.press("a", 2, 30)
        assert "StorageProdLoad" in g.hits and "PlayerEvents" in g.hits, (
            f"hits={sorted(g.hits)} map={g.read('wMapGroup', 2).hex()} pc={g.gb.register_file.PC:04x} "
            f"team0={bytes(g.read('sBattleFactoryTeam', 16)).hex()}"
        )
        g.tick(10)
        assert bytes(g.read("sBattleFactoryTeam", 428)) == team_after
        _, mons_reloaded = _parse_factory_team(bytes(g.read("sBattleFactoryTeam", 428)))
        assert mons_reloaded[0]["species_word"] == 256
        assert mons_reloaded[0]["moves_lo"][:3] == (0x00, 0xFF, 33)
        assert mons_reloaded[0]["struct"][18] == 0xF1
        assert mons_reloaded[0]["struct"][19] == 0x00
        assert read_identity(g, "wPartySpecies", 4) == party_before


def test_m9_tower_defeat_reload_reentry_and_double_failure_ui_conclusion(base_states):
    """Verify full Battle Tower defeat route:
    1. Party + held items + defeat state persisted, cold boot recovers cleanly,
       BattleTower1F re-entry cannot resume defeated challenge or award rewards.
    2. Double-failure defeat (both full save and fallback fail): player-facing script
       still reaches PlayerEvents cleanly (no softlock/Reset) and SRAM rolls back to IN_PROGRESS.
    """
    with Game(ROM) as g:
        g.load_state(base_states["empty"])
        # Give party distinct held items before committing IN_PROGRESS challenge
        items_before = [0x92, 0x3C, 0xAD]
        p1_bank, p1_addr = g.symbol("wPartyMon1Item")
        for idx, itm in enumerate(items_before):
            g.gb.memory[p1_bank, p1_addr + idx * 48] = itm
        ram, rtc = _seed_in_progress_challenge(g)

    # Part 1: Normal defeat -> cold reload -> BattleTower1F re-entry check
    with _boot_overworld(ram, rtc) as g:
        seed_rng(g, 17, 83)
        start_map = g.read("wMapGroup", 2)
        party_before = read_identity(g, "wPartySpecies", 4)
        g.hook("PlayerEvents")
        g.hits.discard("PlayerEvents")
        prof = CycleProfiler(g, ("SavedTheGame",))
        try:
            _queue_script(g, "Script_FailedBattleTowerChallenge")
            g.until(
                lambda: g.read("wMapGroup", 2) != start_map
                and prof.stats["SavedTheGame"]["calls"] >= 1
                and "PlayerEvents" in g.hits,
                limit=6000,
                button="a",
            )
        finally:
            prof.close()
        ram2, rtc2 = g.export_cartridge()

    with _boot_overworld(ram2, rtc2) as g:
        assert g.read("sBattleTowerChallengeState")[0] == 0
        assert g.read("wBattleTowerNormalPoints")[0] == 0
        assert read_identity(g, "wPartySpecies", 4) == party_before
        for idx, itm in enumerate(items_before):
            assert g.gb.memory[p1_bank, p1_addr + idx * 48] == itm
        # Re-enter BattleTower1F with CHECKSTATE scene: must NOT resume or award reward
        g.write("wBattleTower1FSceneID", b"\x00")
        prof = CycleProfiler(g, ("BattleTower_GiveReward", "BattleTower_LeftWithoutSaving"))
        try:
            op = _script_opcodes(g)
            g.hook("PlayerEvents")
            g.hits.discard("PlayerEvents")
            g.gb.memory[0, 0x104:0x10A] = [op("warp"), 0x11, 0x04, 7, 7, op("end")]
            g.write("wMapReentryScriptQueueFlag", bytes((1, 1, 4, 1)))
            g.until(lambda: "PlayerEvents" in g.hits, limit=4000, button="a")
            snap = prof.snapshot()
        finally:
            prof.close()
        assert snap["BattleTower_GiveReward"]["calls"] == 0
        assert g.read("sBattleTowerChallengeState")[0] == 0

    # Part 2: Residual M8b item — double-failure defeat player-facing UI conclusion
    with _boot_overworld(ram, rtc) as g:
        seed_rng(g, 17, 83)
        start_map = g.read("wMapGroup", 2)
        b_g, a_g = g.symbol("StorageSealDraft.write_guard")

        def fail_guard_always(_):
            g.gb.memory[g.gb.memory[5, 0xD547], g.gb.register_file.HL - 1] ^= 0xFF

        g.gb.hook_register(b_g, a_g, fail_guard_always, None)
        for name in ("PlayerEvents", "Reset"):
            g.hook(name)
            g.hits.discard(name)
        prof = CycleProfiler(g, ("StorageAbortTransaction",))
        try:
            _queue_script(g, "Script_FailedBattleTowerChallenge")
            g.until(
                lambda: g.read("wMapGroup", 2) != start_map
                and prof.stats["StorageAbortTransaction"]["calls"] >= 2
                and "PlayerEvents" in g.hits,
                limit=8000,
                button="a",
            )
            snap = prof.snapshot()
        finally:
            prof.close()
        assert snap["StorageAbortTransaction"]["calls"] == 2
        assert "Reset" not in g.hits
        assert g.read("sBattleTowerChallengeState")[0] == 2  # rolled back cleanly
        ram_df, rtc_df = g.export_cartridge()

    with _boot_overworld(ram_df, rtc_df) as g:
        assert g.read("sBattleTowerChallengeState")[0] == 2


@pytest.mark.skipif(not MOVEDEV_ROM.exists(), reason="requires johtofrontier_movedev.gbc")
def test_m9_extended_species_cold_load_mail_palettes_and_tower_history():
    """Verify extended species (256 = $0100) persists and cold-loads cleanly through
    StorageProdLoad (StorageCheckStaticPayload + StorageLoadPalettes) for:
      1. Mail species fields (sPartyMon1Mail)
      2. Palette override keys (wMonPalOverrideIndexKeys / wMonPalOverrideEntries)
      3. Battle Tower history (sBTMonPrevTrainer1)
    (Battle Factory snapshots are verified in test_m9_factory_interactive_exchange_movedev_extended.)
    """
    from opening import reach_town
    with Game(MOVEDEV_ROM) as g:
        g.gb.rtc_lock_experimental(True)
        reach_town(g)
        # 1. Seed Mail slot 0 (sPartyMon1Mail: 48B = 33B msg + 10B author + 2B id + 1B species_lo + 1B type + 1B species_hi)
        # Party mon 1 must hold FLOWER_MAIL ($9E) so StorageCheckMailMessage admits slot 0.
        g.write("wPartyMon1Item", b"\x9e")
        mail_bank, mail_addr = g.symbol("sPartyMon1Mail")
        mail_bytes = bytearray(48)
        mail_bytes[32] = 0x50  # '@' terminator in message
        mail_bytes[33] = 0x50  # '@' terminator in author (within 8 bytes: 33..40)
        mail_bytes[45] = 0x00  # species low byte (256 = $0100)
        mail_bytes[46] = 0x9E  # FLOWER_MAIL
        mail_bytes[47] = 0x01  # species high byte (256 = $0100)
        g.gb.memory[mail_bank, mail_addr : mail_addr + 48] = bytes(mail_bytes)

        # 2. Seed Palette override slot 0 for species 256 ($0100)
        g.write("wMonPalOverrideCount", b"\x01")
        key_bank, key_addr = g.symbol("wMonPalOverrideIndexKeys")
        ent_bank, ent_addr = g.symbol("wMonPalOverrideEntries")
        g.gb.memory[key_bank, key_addr] = 0x00
        g.gb.memory[key_bank, key_addr + 1] = 0x01
        ent_bytes = bytes((0x00, 0x01, 0x1F, 0x00, 0xE0, 0x03, 0x00, 0x7C, 0xFF, 0x7F))
        g.gb.memory[ent_bank, ent_addr : ent_addr + 10] = ent_bytes

        # 3. Seed Battle Tower history slot 0 (sBTMonPrevTrainer1) with extended species 256 ($0100)
        bt_bank, bt_addr = g.symbol("sBTMonPrevTrainer1")
        g.gb.memory[bt_bank, bt_addr] = 0x00
        g.gb.memory[bt_bank, bt_addr + 1] = 0x01

        call_probe(g, "StorageProdSaveFull")
        ram_saved, rtc_saved = g.export_cartridge()

    # Genuine cold boot on movedev through Title -> Continue -> TryLoadSaveFile -> StorageProdLoad
    with Game(MOVEDEV_ROM, ram=ram_saved, rtc=rtc_saved) as g:
        g.gb.rtc_lock_experimental(True)
        continue_game(g)
        g.tick(10)
        # Verify Mail species word 256 preserved
        m_reloaded = bytes(g.read("sPartyMon1Mail", 48))
        assert (m_reloaded[45] | (m_reloaded[47] << 8)) == 256
        # Verify Palette override key word 256 preserved
        k_reloaded = bytes(g.read("wMonPalOverrideIndexKeys", 2))
        assert int.from_bytes(k_reloaded, "little") == 256
        assert bytes(g.read("wMonPalOverrideEntries", 10))[1:] == ent_bytes[1:]
        # Verify Battle Tower history word 256 preserved
        bt_reloaded = bytes(g.read("sBTMonPrevTrainer1", 2))
        assert int.from_bytes(bt_reloaded, "little") == 256


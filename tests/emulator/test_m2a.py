"""M2a layout, bulk-write watchpoints and frame-by-frame canaries.

The probe is injected into a private emulator ROM, never the release image.
"""
import importlib.util
import sys

import pytest
from harness import Game, IS_DYNAMIC, ROM, ROOT, live_species, species_word
from opening import reach_town
from test_battle import call_rom_routine
from battle_setup import queue_warp

START, END = 0xD300, 0xD623
PATTERN = bytes((i * 73 + (i >> 8) * 19 + 0x35) & 255
                for i in range(END - START))


class Guard:
    def __init__(self, game):
        # Handle builds use the reservation as the live index tables, which
        # legitimately rewrite it (and re-initialise it when the pattern
        # makes it invalid): the canary only applies to the static build.
        self.game, self.raw = game, game.gb
        if not IS_DYNAMIC:
            self.raw.memory[3, START:END] = PATTERN
        self.bulk_checks = 0
        self.overlaps = []
        self.interrupts = False
        for name, dest in (("ByteFill", "HL"), ("CopyBytes", "DE")):
            self.raw.hook_register(*self.raw.symbol_lookup(name), self.bulk, dest)
        game.gb = self

    def __getattr__(self, name):
        return getattr(self.raw, name)

    def bulk(self, dest):
        r = self.raw.register_file
        address = r.HL if dest == "HL" else (r.D << 8 | r.E)
        length = r.B << 8 | r.C
        self.bulk_checks += 1
        if not IS_DYNAMIC and (self.raw.memory[0xFF70] & 7) == 3:
            if address < END and address + length > START:
                self.overlaps.append((dest, hex(address), length))

    def check(self):
        if IS_DYNAMIC:
            return
        assert not self.overlaps, self.overlaps
        actual = bytes(self.raw.memory[3, START:END])
        assert actual == PATTERN, next(
            (hex(START + i) for i, (a, b) in enumerate(zip(actual, PATTERN))
             if a != b), "length")

    def tick(self, frames=1, *args, **kwargs):
        self.check()
        for _ in range(frames):
            if self.interrupts:
                self.raw.memory[0xFFFF] = 1
            self.raw.tick(1, *args, **kwargs)
            self.check()


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def test_layout_and_private_probe(town):
    with Game() as game:
        game.load_state(town)
        assert game.symbol("wIndexInfrastructure") == (3, START)
        assert game.symbol("wIndexInfrastructureEnd") == (3, END)
        for label, address in (("wPokemonIndexTableEnd", 0xD400),
                               ("wMoveIndexTable", 0xD400),
                               ("wMoveIndexTableEnd", 0xD600),
                               ("wConversionTableBitmap", 0xD600),
                               ("w3_d662", 0xD662), ("w3_d800", 0xD800)):
            assert game.symbol(label) == (3, address)
        rom = game.rom.read_bytes()
        assert len(rom) == 2 * 1024 * 1024
        assert rom[0x147:0x14A] == bytes((0x10, 6, 3))
        # Private CPU probe at $0104. Preserve AF/BC/DE/HL and rSVBK.
        # Push registers, save bank, write $0323 bytes, restore and return.
        probe = bytes.fromhex(
            "f5 c5 d5 e5 f0 70 f5 3e 03 e0 70 "
            "3e 01 e0 ff e0 0f fb 00 21 00 d3 01 23 03 3e a7 22 0b 78 b1 20 f8 "
            "f1 e0 70 e1 d1 c1 f1 c9")
        game.gb.memory[0, 0x104:0x104 + len(probe)] = probe
        game.gb.memory[0, 0x40:0x43] = [0xC3, 0x40, 1]
        game.gb.memory[0, 0x140:0x149] = bytes.fromhex(
            "f5 c5 d5 e5 e1 d1 c1 f1 d9")
        depths = []
        game.gb.hook_register(0, 0x144,
                             lambda _: depths.append(game.gb.register_file.SP), None)
        game.gb.memory[3, START - 1] = 0x91
        game.gb.memory[3, END] = 0x62
        stack = game.symbol("wStackTop")[1]
        # A bank-0 test symbol is unnecessary. Use the ordinary helper setup,
        # then enter the private probe through a patched bank-0 entry point.
        bank, addr = game.symbol("ClearsScratch")
        game.gb.memory[bank, addr:addr + 3] = [0xC3, 4, 1]
        call_rom_routine(game, "ClearsScratch", a=0x56, bc=0x1234,
                         de=0x789A, hl=0xBCDE, wram_bank=5)
        assert bytes(game.gb.memory[3, START:END]) == b"\xa7" * (END - START)
        assert game.gb.memory[3, START - 1] == 0x91
        assert game.gb.memory[3, END] == 0x62
        r = game.gb.register_file
        assert (r.A, r.B, r.C, r.D, r.E, r.HL, r.SP) == (
            0x56, 0x12, 0x34, 0x78, 0x9A, 0xBCDE, stack)
        assert game.gb.memory[0xFF70] & 7 == 5
        assert game.gb.memory[game.symbol("hROMBank")[1]] == 0
        # Probe return/pushes use 12 bytes. Interrupt entry plus four ISR
        # pushes add 10, measured at the synthetic ISR deepest point.
        assert min(depths) == stack - 22


@pytest.mark.skipif(IS_DYNAMIC, reason='the canary guard only applies to the dormant static reservation')
def test_bulk_watchpoint_detects_overlap(town):
    with Game() as game:
        game.load_state(town)
        guard = Guard(game)
        with pytest.raises(AssertionError):
            call_rom_routine(game, "ByteFill", a=0, bc=1, hl=START, wram_bank=3)


@pytest.mark.parametrize("routine", [
    "LoadOpponentTrainerAndPokemon", "CopyBTTrainer_FromBT_OT_TowBT_OTTemp",
    "BattleTower_GenerateRandomPlayerParty", "ClearWindowData",
    "DecompressMetatiles", "SaveGameData", "Pokedex_InitGridScreen",
])
def test_computed_routes_preserve_reservation(town, routine):
    with Game() as game:
        game.load_state(town)
        game.write("wBTChoiceOfLvlGroup", b"\x01")
        game.write("sBTTrainers", b"\xff" * 7)
        game.write("sNrOfBeatenBattleTowerTrainers", b"\x00")
        guard = Guard(game)
        guard.interrupts = routine == "Pokedex_InitGridScreen"
        call_rom_routine(game, routine)
        guard.check()


def test_factory_six_records_exchange_and_resume(town):
    with Game() as game:
        game.load_state(town)
        game.write("wBTChoiceOfLvlGroup", b"\x01")
        guard = Guard(game)
        call_rom_routine(game, "BattleTower_GenerateRandomPlayerParty")
        call_rom_routine(game, "BattleFactory_SaveTeam")
        original = game.read("wPartySpecies", 6)
        call_rom_routine(game, "BattleFactory_SaveOffers")
        call_rom_routine(game, "BattleFactory_LoadBattleParty")
        assert game.read("wPartySpecies", 6) == original
        # Distinct full records in all six Tower slots, including slots 4–6.
        _, base = game.symbol("wBT_OTMon1")
        stride = game.symbol("wBT_OTMon2")[1] - base
        party_len = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
        for slot in range(6):
            record = bytearray(game.read("wPartyMon1", party_len))
            record[0] = live_species(game, slot + 1)
            game.gb.memory[3, base + slot * stride:base + slot * stride + party_len] = record
        call_rom_routine(game, "BattleFactory_CopyOpponentParty")
        assert [species_word(game, b) for b in game.read("wPartySpecies", 6)] == list(range(1, 7))
        call_rom_routine(game, "BattleFactory_SaveOffers")
        game.write("sFactoryOutCount", b"\x01")
        game.write("sFactoryInCount", b"\x01")
        game.write("sFactoryOutSlots", b"\x05")
        game.write("sFactoryInSlots", b"\x05")
        # Force the outgoing team distinct so the real exchange can succeed.
        call_rom_routine(game, "BattleFactory_SaveTeam")
        call_rom_routine(game, "BattleFactory_CommitExchange")
        assert not game.gb.register_file.F & 0x10
        call_rom_routine(game, "BattleFactory_LoadBattleParty")
        assert [species_word(game, b) for b in game.read("wPartySpecies", 6)] == list(range(1, 7))
        guard.check()
        assert guard.bulk_checks > 0


def test_gameplay_menus_and_warp(town):
    with Game() as game:
        game.load_state(town)
        guard = Guard(game)
        game.press("start", 2, 40)
        game.press("a", 2, 60)
        for _ in range(6):
            game.press("b", 2, 30)
        queue_warp(game, 15, 3, 5, 5)
        game.tick(240)
        guard.check()


def test_tower_arrivals_with_canaries():
    sys.path.insert(0, str(ROOT / "tools"))
    spec = importlib.util.spec_from_file_location("m2a_tower", ROOT / "tools/test_tower_arrival.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    state = mod.prepare_room(ROM)
    previous = []
    for _ in range(3):
        previous.append(mod.arrival(ROM, state, previous,
                                    observer=Guard))




def test_new_game_and_cold_save_routes(monkeypatch):
    import test_save_reload

    class WatchedGame(Game):
        def tick(self, frames):
            if not isinstance(self.gb, Guard):
                if (self.read("wPartyCount")[0] in range(1, 7)
                        and self.read("wMapGroup")[0] != 0):
                    Guard(self)
            return super().tick(frames)

    monkeypatch.setattr(test_save_reload, "Game", WatchedGame)
    test_save_reload.test_save_reload()


def test_factory_start_and_nested_menu(town):
    with Game() as game:
        game.load_state(town)
        game.write("wBTChoiceOfLvlGroup", b"\x01")
        guard = Guard(game)
        game.hook("FactoryMenu_LoadScreen")
        game.hook("FactoryMenu_Summary")
        bank, address = game.symbol("ScriptCommandTable")
        dispatch = bytes(game.gb.memory[bank, address:address + 512])
        def opcode(name):
            target = game.symbol("Script_" + name)[1].to_bytes(2, "little")
            return next(i // 2 for i in range(0, 512, 2)
                        if dispatch[i:i + 2] == target)
        script = bytearray()
        for name in ("SaveGameData", "BattleFactory_Start"):
            b, a = game.symbol(name)
            script.extend((opcode("callasm"), b, a & 255, a >> 8))
        script.append(opcode("end"))
        game.gb.memory[0, 0x104:0x104 + len(script)] = script
        game.write("wMapReentryScriptQueueFlag", bytes((1, 1, 4, 1)))
        game.until(lambda: "FactoryMenu_LoadScreen" in game.hits,
                   limit=4000, step=1)
        game.tick(120)
        game.press("up", 2, 30)
        game.press("start", 2, 90)
        game.press("b", 2, 90)
        assert "FactoryMenu_Summary" in game.hits
        guard.check()


def test_boot_clear_is_explicit_and_before_live_state(town):
    with Game() as game:
        game.load_state(town)
        game.gb.memory[3, START:END] = PATTERN
        call_rom_routine(game, "ClearWRAM")
        assert bytes(game.gb.memory[3, START:END]) == bytes(END - START)

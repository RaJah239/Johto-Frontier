"""Exact-cycle isolated V2 save-stage profile (three RTC-locked repetitions)."""
from collections import defaultdict
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests/emulator"))
from harness import Game, rom_has_symbol
from test_s2b_layout_pools import V2_ROM
from test_s2c_alloc_cow import V2_STAGE, invoke_v2, make_test_mon
from test_s2e_domains_2pc import clear_all_sram


class CycleProfile:
    """Nested CALL/RET profiling; inclusive/exclusive cycles exclude caller CALL."""
    NAMES = ("StorageV2_ValidateD3", "StorageV2_ValidateUnpublishedD3",
             "StorageV2_CopySRAMBytes", "StorageV2_CopySRAMBodyBytes",
             "StorageV2_WriteWorkingBodyDelta",
             "StorageV2_SealAndPublishD3", "StorageV2_SealStreamedD3",
             "StorageV2_SealStreamedD3Expected",
             "StorageV2_ApplyIncrementalPoolsToDraft", "StorageV2_BuildAllocationMap",
             "StorageCRC32Update")

    def __init__(self, game, root):
        self.game = game
        self.stack, self.hooks = [], {}
        self.entries = {game.symbol(name): name for name in self.NAMES
                        if name != root and rom_has_symbol(game.rom, name)}
        self.results = defaultdict(lambda: {"calls": 0, "inclusive": 0, "exclusive": 0})

    def hook(self, key):
        if key in self.hooks:
            return
        def callback(_):
            gb = self.game.gb
            now, sp = gb._cycles(), gb.register_file.SP
            while self.stack and (self.stack[-1][1], self.stack[-1][2]) == (key, sp):
                name, _, _, started, children = self.stack.pop()
                elapsed = now - started
                result = self.results[name]
                result["calls"] += 1
                result["inclusive"] += elapsed
                result["exclusive"] += elapsed - children
                if self.stack:
                    self.stack[-1][4] += elapsed
            if key in self.entries:
                ret = gb.memory[sp] | gb.memory[sp + 1] << 8
                returned = (0 if ret < 0x4000 else key[0], ret)
                assert returned != (0, 0x180), "Do not profile the invoked root's own return hook"
                self.hook(returned)
                self.stack.append([self.entries[key], returned, sp + 2, now, 0])
        self.game.gb.hook_register(*key, callback, None)
        self.hooks[key] = callback

    def __enter__(self):
        for key in self.entries:
            self.hook(key)
        return self

    def __exit__(self, *_):
        for key in self.hooks:
            self.game.gb.hook_deregister(*key)
        assert not self.stack, self.stack


def profile(rom=V2_ROM):
    reports = []
    for _ in range(3):
        with Game(rom) as g:
            g.gb.rtc_lock_experimental(True)
            clear_all_sram(g)
            invoke_v2(g, "StorageV2_InitBoxes")
            invoke_v2(g, "StorageV2_CommitD3", double_speed=True)
            for slot in range(360):
                assert not invoke_v2(g, "StorageV2_WriteBoxSlot", bc=((slot // 20 + 1) << 8) | (slot % 20 + 1),
                                     data=make_test_mon(3000 + slot), hl=V2_STAGE)[0]
            assert not invoke_v2(g, "StorageV2_CommitD3", limit=500)[0]
            with CycleProfile(g, "StorageV2_CommitD3") as measured:
                result = invoke_v2(g, "StorageV2_CommitD3")
            assert not result[0]
            stages = dict(measured.results)
            stages["outside_tracked_routines"] = {
                "exclusive": result[-1] - sum(row["exclusive"] for row in stages.values())}
            assert stages["outside_tracked_routines"]["exclusive"] >= 0
            reports.append({"total_cycles": result[-1], "frames": result[-1] / 140448, "stages": stages})
    assert reports[0] == reports[1] == reports[2]
    return {"repetitions": 3, "min_equals_median_equals_max": True, **reports[0]}


if __name__ == "__main__":
    print(json.dumps(profile(Path(sys.argv[1])) if len(sys.argv) > 1 else profile(), indent=2))

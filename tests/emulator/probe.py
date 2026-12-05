"""Check the built ROM's MBC3, banks, state, and hooks before running gameplay tests."""

from io import BytesIO
from pathlib import Path

from pyboy import PyBoy


ROM = Path(__file__).resolve().parents[2] / "johtofrontier.gbc"


def main():
    data = ROM.read_bytes()
    assert len(data) == 2 * 1024 * 1024, len(data)
    assert data[0x147] == 0x10, f"mapper={data[0x147]:02x}"
    assert data[0x148] == 0x06, f"ROM size code={data[0x148]:02x}"
    seen = []
    gb = PyBoy(BytesIO(data), symbols=str(ROM.with_suffix(".sym")),
               window="null",
               cgb=True, fast_mode=False, log_level="ERROR")
    try:
        gb.set_emulation_speed(0)
        assert gb.memory[0, 0x100] == data[0x100]
        assert gb.memory[127, 0x4000] == data[127 * 0x4000]
        assert gb.symbol_lookup("wMapGroup") == (1, 0xDCB2)
        gb.hook_register(*gb.symbol_lookup("_TitleScreen"), seen.append, "title")
        for _ in range(3000):
            if seen:
                break
            gb.button("a", 2)
            gb.tick(1, False)
        assert seen == ["title"], "title hook not reached in 3000 frames"
        state = BytesIO()
        gb.save_state(state)
        state.seek(0)
        gb.load_state(state)
        print("PyBoy compatible: 2 MiB MBC3 ROM, bank 127, symbols, title hook, save state")
    finally:
        gb.stop(save=False)


if __name__ == "__main__":
    main()

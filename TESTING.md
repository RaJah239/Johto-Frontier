# Emulator smoke tests

Run these commands in this repository under WSL. The existing RGBDS 0.7.0
toolchain and Python 3.12 are used; no emulator binary or system packages are
installed by the test target.

## One-time setup

```sh
python3 -m venv .venv
.venv/bin/pip install -r tests/emulator/requirements.txt
```

If WSL Python lacks `ensurepip`, create the same ignored environment with a
local `virtualenv` bootstrap instead:

```sh
python3 -m pip install --target /tmp/ja-virtualenv-bootstrap virtualenv==20.35.4
PYTHONPATH=/tmp/ja-virtualenv-bootstrap python3 -m virtualenv .venv
.venv/bin/pip install -r tests/emulator/requirements.txt
```

## Build and test

```sh
make test
```

This builds `johtofrontier.gbc` and its matching `.sym` file, checks the actual
2 MiB MBC3 ROM with `tests/emulator/probe.py`, then runs the two Phase 1 tests.
After setup, `make test` needs no network access. The probe checks the top ROM
bank, symbol lookup, a title hook, and save-state support. The tests exercise
banked ROM and WRAM reads, WRAM writes, state restore, a PNG screenshot, the
opening, all three starters, and outdoor movement.

The harness in `tests/emulator/harness.py` provides `press`, `tick`, `until`,
`read`, `write`, `symbol`, `hook`, `save_state`, `load_state`, and `screenshot`.
Use `Game()` as a context manager. `read` and `write` use the symbol's bank;
plain 16-bit addresses are ambiguous for switchable ROM and WRAM. For example:

```python
from harness import Game

with Game() as game:
    game.hook("_TitleScreen")
    game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
    print(game.read("wMapGroup", 2))
```

Every instance loads the ROM from memory, runs without a display or throttling,
and closes without saving. No `.sav` or `.rtc` beside the ROM is read or written.
Save states are byte strings in memory. For optional screenshots, call
`game.screenshot("/tmp/johto-screen.png")`; Pillow is included in the pinned
requirements. `until` raises with map, coordinates and hook hits on timeout.
Hooks apply to executable routines; do not place one on data. The initial
compatibility probe is required before the gameplay tests because unsupported
mapper, ROM size, or hook behavior invalidates their results.

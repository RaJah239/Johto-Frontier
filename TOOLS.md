# Offline content tools

The initial Phase 4 tools validate the species/base-stat table and safely edit
one base stat. They run locally, require no network, and do not rebuild the
ROM. The editor previews a unified diff by default; `--apply` writes it.

## Validate species base data

From the repository root:

```sh
.venv/bin/python tools/content_tools.py validate
```

The validator reuses `tools/consts.py` to read the species enum. It checks that
each base-stat include exists exactly once, every species file declares the
matching constant and numeric ID, the included IDs match the species enum,
base stats fit the `db` byte range (0–255), and the six EV yields satisfy the
`evs` macro's 0–3 limit. Unsupported include syntax and ambiguous declarations
are reported as errors rather than guessed.

## Edit one base stat

Preview a change:

```sh
.venv/bin/python tools/content_tools.py stat data/pokemon/base_stats/jolteon.asm JOLTEON speed 131
```

Apply the displayed change:

```sh
.venv/bin/python tools/content_tools.py stat data/pokemon/base_stats/jolteon.asm JOLTEON speed 131 --apply
```

The editor checks the species constant and declared ID, requires exactly one
matching species declaration and one six-decimal-value base-stat row, limits
the new value to 0–255, and changes only that value while preserving the row's
spacing, comment, line endings and other file contents. Pass `--root PATH` when
running from outside the repository root.

## Fixture checks

```sh
.venv/bin/python tools/test_content_tools.py
make test-tools
```

These tests use temporary fixture trees for validation errors, dry-run safety,
application, formatting preservation and out-of-range/ambiguous input.

## Code checks

`tools/optimize.py` (ported from Polished Crystal) lists runs of code lines that match
slow or long patterns: `python3 tools/optimize.py --summary engine home` counts each
pattern, `--pattern NAME` lists one. A finding is a candidate: check that the flags or
registers a fix changes are unused, or keep the code with a `; no-optimize <pattern>`
comment on its line.

From Polished Crystal too, run from the repository root after a build:

- `tools/unreferenced.py johtofrontier.sym`: labels nothing in the source names (tests and
  computed pointers can still use them: check before deleting).
- `tools/farcheck.py johtofrontier.sym`: `call`/`jp`/`dw` across banks, `call`s of rst
  routines, and `farcall`s of a routine in the same bank (a plain `call` is safe only if
  `layout.link` pins both sections to that bank; add an `assert BANK(X) == BANK(@)`).
  `; far-ok` on a line or label keeps it quiet.
- `tools/used_space.py [johtofrontier.map] [used_space.png]` and `tools/coverage.py`: a
  picture of the ROM's used space.
- `tools/dupe_blocks.py`: identical blocks in each tileset.
- `tools/find_unused_tiles.py`: each tileset's unused tiles and blocks.
- `tools/dedup.py NAME...`: rewrites gfx/tilesets/NAME.png and its metatiles/attributes
  without duplicate tiles. It changes those files in place: run it on a clean tree, then
  build and check the maps.

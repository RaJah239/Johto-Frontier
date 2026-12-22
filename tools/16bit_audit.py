#!/usr/bin/env python3
"""Audit hardcoded 8-bit species and move IDs for the 16-bit index upgrade.

Usage:
    python3 tools/16bit_audit.py           # write docs/16bit_sites.md
    python3 tools/16bit_audit.py --check   # list 8-bit uses left; exit 1 if any

See docs/16bit_upgrade_plan.md (Phase 0 and Phase 6).
"""

import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'docs' / '16bit_sites.md'
MAP = ROOT / 'johtofrontier.map'

SCAN_DIRS = ['engine', 'home', 'data', 'maps', 'macros', 'ram', 'constants', 'audio', 'gfx', 'mobile']
DEF_FILES = {Path('constants/pokemon_constants.asm'), Path('constants/move_constants.asm')}
CODE_AREAS = {'engine', 'home', 'macros', 'ram', 'constants', 'mobile'}
# Bounds, sentinels and sizes that depend on the species/move count
INDIRECT = ['NUM_POKEMON', 'NUM_ATTACKS', 'NUM_REAL_MOVES', 'EGG', 'NUM_BATTLE_ANIMS']
# mnemonics that only hold 8 bits; these must be gone after the upgrade
R8 = r'(?:[abcdehl]|\[hli?\]|\[hld\]|\[hl[+-]\]|\[bc\]|\[de\])'
EIGHT_BIT = re.compile(r'^(?:cp|db|dbw|lb|loadmem|and|or|xor|sub|add|adc|sbc|ld\s+' + R8 + r'\s*,|ldh?\s+a\s*,)(?=\s|,)', re.I)
HALF = re.compile(r'\b(HIGH|LOW)\(\s*(\w+)\s*\)', re.I)
PAIR_SPAN = 6  # lines either side to find a half's other half
INSTRUCTIONS = re.compile(r'^(?:cp|db|dw|dbw|dwb|lb|ld|ldh|and|or|xor|sub|add|adc|sbc|call|jp|jr|jmp|def|if|elif|assert|ds)$', re.I)


def enum_names(path, stop):
	"""const names from the first const_def in path up to the DEF stop line."""
	names = []
	for line in (ROOT / path).read_text(encoding='utf-8').splitlines():
		if line.strip().startswith(f'DEF {stop}'):
			break
		m = re.match(r'\s*const\s+(\w+)', line)
		if m:
			names.append(m.group(1))
	return names


def code_part(line):
	"""line without comment and string contents."""
	out, quote = [], False
	for ch in line:
		if ch == '"':
			quote = not quote
			out.append(ch)
		elif quote:
			continue
		elif ch == ';':
			break
		else:
			out.append(ch)
	return ''.join(out)


def statement(code):
	"""code with any leading label removed."""
	return re.sub(r'^\s*\.?[\w.]+:{1,2}', '', code).strip()


def mnemonic(stmt):
	m = re.match(r'(ld\s+\[?[\w+-]+\]?|ldh|[a-z_]\w*)', stmt, re.I)
	return re.sub(r'\s+', ' ', m.group(1)).lower() if m else '?'


def scan():
	mons = [n for n in enum_names('constants/pokemon_constants.asm', 'NUM_POKEMON')]
	moves = [n for n in enum_names('constants/move_constants.asm', 'NUM_ATTACKS') if n != 'NO_MOVE']
	ids = re.compile(r'\b(' + '|'.join(sorted(mons + moves, key=len, reverse=True)) + r')\b')
	ind = re.compile(r'\b(' + '|'.join(INDIRECT) + r')\b')
	direct, indirect = [], []
	for d in SCAN_DIRS:
		for f in sorted((ROOT / d).rglob('*.asm')):
			rel = f.relative_to(ROOT)
			if rel in DEF_FILES:
				continue
			for n, line in enumerate(f.read_text(encoding='utf-8', errors='replace').splitlines(), 1):
				code = code_part(line)
				stmt = statement(code)
				hits = ids.findall(code)
				if hits:
					direct.append((rel, n, mnemonic(stmt), hits, stmt))
				ihits = ind.findall(code)
				if ihits:
					indirect.append((rel, n, mnemonic(stmt), ihits, stmt))
	return mons, moves, direct, indirect


_lines = {}


def nearby(rel, n):
	"""Code of the lines within PAIR_SPAN of line n of rel (comments and strings removed)."""
	if rel not in _lines:
		_lines[rel] = [code_part(l) for l in (ROOT / rel).read_text(encoding='utf-8', errors='replace').splitlines()]
	lines = _lines[rel]
	return '\n'.join(lines[max(0, n - 1 - PAIR_SPAN):n + PAIR_SPAN])


def eight_bit(hit):
	"""An 8-bit use, unless each constant in it is a HIGH() or LOW() half whose
	other half is used or asserted nearby (a 16-bit compare in parts)."""
	rel, n, _, names, stmt = hit
	if not EIGHT_BIT.match(stmt):
		return False
	rest = stmt
	for m in HALF.finditer(stmt):
		other = 'LOW' if m.group(1).upper() == 'HIGH' else 'HIGH'
		if re.search(rf'\b{other}\(\s*{m.group(2)}\s*\)', nearby(rel, n), re.I):
			rest = rest.replace(m.group(0), '')
	return any(re.search(rf'\b{name}\b', rest) for name in names)


def is_macro(hit):
	return not INSTRUCTIONS.match(hit[2].split()[0])


def map_space():
	if not MAP.exists():
		return None, []
	lines = MAP.read_text(encoding='utf-8', errors='replace').splitlines()
	start = max(i for i, l in enumerate(lines) if l.startswith('SUMMARY:'))
	summary = [l.strip() for l in lines[start + 1:start + 7] if l.strip()]
	sections, bank = defaultdict(list), None
	for l in lines:
		m = re.match(r'(WRAM0|WRAMX|SRAM) bank #(\d+)', l)
		if m:
			bank = f'{m.group(1)} {m.group(2)}'
			continue
		if not l.startswith('\t'):
			bank = None
		if not bank:
			continue
		m = re.search(r'SECTION: \$(\w+)-\$\w+ \(\$(\w+) bytes?\) \["(.+)"\]', l)
		if m:
			sections[bank].append((int(m.group(2), 16), m.group(3), m.group(1)))
		m = re.search(r'EMPTY: \$(\w+)-\$\w+ \(\$(\w+) bytes?\)', l)
		if m:
			sections[bank].append((int(m.group(2), 16), '(free)', m.group(1)))
	return summary, sections


def area(rel):
	return rel.parts[0]


def write_report(mons, moves, direct, indirect):
	o = []
	w = o.append
	w('# 16-bit upgrade: hardcoded ID sites\n')
	w('Generated by `tools/16bit_audit.py`. Do not edit by hand; rerun the script.\n')
	w('Historical: this list drove the 8-bit to 16-bit conversion (docs/16bit_upgrade_plan.md), which is '
	  'done. It is kept as a map of where species and move constants appear. New 8-bit uses fail '
	  '`--check` and `tests/emulator/test_16bit_audit.py`; rerun the script to refresh the list.\n')
	w(f'Species constants: {len(mons)} (`NUM_POKEMON`). Move constants: {len(moves)} (`NUM_ATTACKS`, excluding `NO_MOVE`).\n')
	w('Columns: line, mnemonic, constants, statement. "8-bit" marks uses that hold the ID in one byte '
	  '(`cp`, `db`, `dbw`, `lb`, `ld r8`, ALU); these must all go before the upgrade is done (`--check`). '
	  '"macro" marks macro calls: check what the macro emits, then convert the macro once.\n')

	w('## Summary\n')
	w('| Area | Lines | 8-bit lines | Files |')
	w('|---|---|---|---|')
	by_area = defaultdict(list)
	for h in direct:
		by_area[area(h[0])].append(h)
	for a in sorted(by_area):
		hs = by_area[a]
		w(f'| {a} | {len(hs)} | {sum(map(eight_bit, hs))} | {len({h[0] for h in hs})} |')
	w(f'| **total** | {len(direct)} | {sum(map(eight_bit, direct))} | {len({h[0] for h in direct})} |\n')

	w('### By mnemonic (code areas only)\n')
	c = Counter(h[2] for h in direct if area(h[0]) in CODE_AREAS)
	w('| Mnemonic | Lines |')
	w('|---|---|')
	for k, v in c.most_common():
		w(f'| `{k}` | {v} |')
	w('')

	w('## Code sites (engine, home, macros, ram, constants, mobile)\n')
	files = defaultdict(list)
	for h in direct:
		if area(h[0]) in CODE_AREAS:
			files[h[0]].append(h)
	for f in sorted(files, key=lambda f: (-len(files[f]), str(f))):
		hs = files[f]
		w(f'### `{f.as_posix()}` ({len(hs)})\n')
		for rel, n, mn, hits, stmt in hs:
			h = (rel, n, mn, hits, stmt)
			tag = ' 8-bit' if eight_bit(h) else ' macro' if is_macro(h) else ''
			w(f'- {n}{tag}: `{stmt}`')
		w('')

	w('## Data sites (data, maps, audio, gfx)\n')
	w('Mostly table entries. Convert per table type with a script (Phase 2).\n')
	w('| File | Lines | Mnemonics |')
	w('|---|---|---|')
	dfiles = defaultdict(list)
	for h in direct:
		if area(h[0]) not in CODE_AREAS:
			dfiles[h[0]].append(h)
	for f in sorted(dfiles, key=lambda f: (-len(dfiles[f]), str(f))):
		mc = Counter(h[2] for h in dfiles[f])
		w(f'| `{f.as_posix()}` | {len(dfiles[f])} | ' + ', '.join(f'`{k}` {v}' for k, v in mc.most_common()) + ' |')
	w('')

	w('## Indirect uses (counts, sentinels, sizes)\n')
	w('`' + '`, `'.join(INDIRECT) + '`. Each needs a decision: index count, ID-table size, or reserved ID.\n')
	ifiles = defaultdict(list)
	for h in indirect:
		ifiles[h[0]].append(h)
	for f in sorted(ifiles, key=str):
		w(f'### `{f.as_posix()}`\n')
		for rel, n, mn, hits, stmt in ifiles[f]:
			w(f'- {n}: `{stmt}`')
		w('')

	summary, sections = map_space()
	w('## Space (from `johtofrontier.map`)\n')
	if summary is None:
		w('Map not found; build first.\n')
	else:
		w('```')
		o.extend(summary)
		w('```\n')
		w('Largest sections per RAM bank:\n')
		for b in sorted(sections):
			top = sorted(sections[b], reverse=True)[:6]
			w(f'- **{b}**: ' + ', '.join(f'{name} {size}' for size, name, _ in top))
		w('')
	OUT.write_text('\n'.join(o) + '\n', encoding='utf-8', newline='\n')
	print(f'wrote {OUT.relative_to(ROOT).as_posix()}: {len(direct)} direct, {len(indirect)} indirect lines')


def main():
	mons, moves, direct, indirect = scan()
	if '--check' in sys.argv:
		left = [h for h in direct if eight_bit(h)]
		for rel, n, mn, hits, stmt in left:
			print(f'{rel.as_posix()}:{n}: {stmt}')
		print(f'{len(left)} 8-bit ID uses left')
		sys.exit(1 if left else 0)
	write_report(mons, moves, direct, indirect)


if __name__ == '__main__':
	main()

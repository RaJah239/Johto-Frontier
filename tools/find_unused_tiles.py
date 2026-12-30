#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
Find unused tiles and blocks.
Usage: tools/find_unused_tiles.py > unused-tiles.txt (from Polished Crystal)
"""

import sys
from collections import defaultdict

code_directory         = './'
tileset_filename       = 'constants/tileset_constants.asm'
map_headers_filename   = 'data/maps/maps.asm'
map_headers_2_filename = 'data/maps/attributes.asm'
block_data_filename    = 'data/maps/blocks.asm'
block_filename_fmt     = '%s'  # from blocks.asm's INCBINs
metatile_filename_fmt  = 'data/tilesets/%s_metatiles.bin'
attribute_filename_fmt = 'data/tilesets/%s_attributes.bin'

def read_tileset_names():
	"""Each tileset's file prefix (johto for data/tilesets/johto_metatiles.bin),
	in TILESET_* order: data/tilesets.asm lists TilesetFoo, gfx/tilesets.asm
	INCBINs TilesetFooMeta's file."""
	order = []
	with open(code_directory + 'data/tilesets.asm', 'r') as f:
		for line in f:
			parts = line.split()
			if len(parts) == 2 and parts[0] == 'tileset':
				order.append(parts[1])
	files = {}
	label = None
	with open(code_directory + 'gfx/tilesets.asm', 'r') as f:
		for line in f:
			line = line.strip()
			if line.endswith('Meta::'):
				label = line.removesuffix('Meta::')
			elif label and line.startswith('INCBIN "data/tilesets/') and line.endswith('_metatiles.bin"'):
				files[label] = line.removeprefix('INCBIN "data/tilesets/').removesuffix('_metatiles.bin"')
				label = None
	return [files.get(name, name) for name in order[1:]]  # TILESET_* start at 1

tileset_names = read_tileset_names()

def read_attribute_files():
	"""{metatiles prefix: attributes prefix}: a tileset may use another's attributes."""
	attrs, metas = {}, {}
	label = kind = None
	with open(code_directory + 'gfx/tilesets.asm', 'r') as f:
		for line in f:
			line = line.strip()
			for suffix in ('Meta::', 'Attr::'):
				if line.endswith(suffix):
					label, kind = line.removesuffix(suffix), suffix
			if label and line.startswith('INCBIN "data/tilesets/'):
				name = line.removeprefix('INCBIN "data/tilesets/').removesuffix('"')
				if kind == 'Meta::' and name.endswith('_metatiles.bin'):
					metas[label] = name.removesuffix('_metatiles.bin')
				elif kind == 'Attr::' and name.endswith('_attributes.bin'):
					attrs[label] = name.removesuffix('_attributes.bin')
				label = None
	return {metas[k]: attrs.get(k, metas[k]) for k in metas}

attribute_files = read_attribute_files()

# {'TILESET_PC_JOHTO_1': 'johto1', ...}
tileset_ids = {}
# {'NewBarkTown': 'johto1', ...}
map_tilesets = {}
# {'johto1': {'NewBarkTown', ...}, ...}
tileset_maps = defaultdict(lambda: set())

# {'OlivineTimsHouse': 'House1', ...}
map_block_data_exceptions = {}

# {tileset 'johto1': {tile '01', tile '02', tile '03', ...}, ...}
tileset_used_tile_ids = defaultdict(lambda: set())
# {tileset 'johto1': {block '01', block '02', block '03', ...}, ...}
tileset_used_block_ids = defaultdict(lambda: set())

# {tileset 'johto1': {tile '01', tile '02', tile '03', ...}, ...}
tileset_unused_tile_ids = defaultdict(lambda: set())
# {tileset 'johto1': {block '01', block '02', block '03', ...}, ...}
tileset_unused_block_ids = defaultdict(lambda: set())

def pretty(n):
	return hex(n)[2:].zfill(2)

def pretty_join(s, g, x='none!'):
	return g.join(sorted(s)) if s else x

def build_unused_ids(used_ids, domain=None, limit=0xff):
	domain = set(range(limit + 1)) if domain is None else domain
	unused_ids = set()
	first, last = None, None
	for id in sorted(domain - used_ids):
		if first is None:
			first = last = id
			continue
		if last == id - 1:
			last = id
			continue
		if last - first < 2:
			unused_ids.add(pretty(first))
			unused_ids.add(pretty(last))
		else:
			if last == limit:
				unused_ids.add(pretty(first) + '+')
			else:
				unused_ids.add(pretty(first) + '-' + pretty(last))
		first = last = id
	if first is not None:
		if last - first < 2:
			unused_ids.add(pretty(first))
			unused_ids.add(pretty(last))
		else:
			if last == limit:
				unused_ids.add(pretty(first) + '+')
			else:
				unused_ids.add(pretty(first) + '-' + pretty(last))
	return unused_ids

def read_tileset_ids():
	tileset_id = 1
	with open(code_directory + tileset_filename, 'r') as f:
		for line in f:
			line = line.strip()
			if line.startswith('const TILESET_'):
				parts = line.split()
				tileset_name = parts[1]
				tileset_ids[tileset_name] = tileset_names[tileset_id - 1]
				tileset_id += 1

def read_map_tilesets():
	with open(code_directory + map_headers_filename, 'r') as f:
		for line in f:
			line = line.strip()
			if line.startswith('map '):
				parts = line.split()
				map_name = parts[1].rstrip(',')
				tileset_name = parts[2].rstrip(',')
				tileset_id = tileset_ids[tileset_name]
				map_tilesets[map_name] = tileset_id
				tileset_maps[tileset_id].add(map_name)

def read_block_filenames():
	# Johto Frontier: Foo_Blocks: / INCBIN "maps/.../Foo.ablk" (several labels may share one)
	with open(code_directory + block_data_filename, 'r') as f:
		map_names = []
		for line in f:
			line = line.strip()
			if line.endswith('_Blocks:'):
				map_names.append(line.removesuffix('_Blocks:'))
			elif line.startswith('INCBIN "maps/') and line.endswith('.ablk"'):
				block_data_name = line.removeprefix('INCBIN "').removesuffix('"')
				for map_name in map_names:
					map_block_data_exceptions[map_name] = block_data_name
				map_names[:] = []

def read_used_block_ids():
	for map_name, tileset_id in map_tilesets.items():
		block_data_name = map_block_data_exceptions.get(map_name)
		if block_data_name is None:
			print('no blocks for', map_name, file=sys.stderr)
			continue
		with open(code_directory + block_filename_fmt % block_data_name, 'rb') as f:
			used_block_ids = set(f.read())
			tileset_used_block_ids[tileset_id].update(used_block_ids)

def read_used_block_ids_2():
	with open(code_directory + map_headers_2_filename, 'r') as f:
		for line in f:
			line = line.strip()
			if line.startswith('map_attributes '):
				parts = line.split()
				map_name = parts[1].rstrip(',')
				used_block_id = parts[3].rstrip(',')
				if used_block_id.startswith('$'):
					used_block_id = int(used_block_id.removeprefix('$'), 16)
				else:
					used_block_id = int(used_block_id)
				tileset_id = map_tilesets[map_name]
				tileset_used_block_ids[tileset_id].add(used_block_id)

def read_used_tile_ids():
	for tileset_id in tileset_ids.values():
		tileset_used_tile_ids[tileset_id] = set()
		with open(code_directory + metatile_filename_fmt % tileset_id, 'rb') as f, open(code_directory + attribute_filename_fmt % attribute_files.get(tileset_id, tileset_id), 'rb') as g:
			block_id = 0
			while True:
				used_tile_ids = bytearray(f.read(16))
				used_tile_attrs = bytearray(g.read(16))
				if not used_tile_ids or not used_tile_attrs:
					break
				used_tile_indexes = [b + (0x80 if c & 0b1000 else 0) for (b, c) in zip(used_tile_ids, used_tile_attrs)]
				if block_id in tileset_used_block_ids[tileset_id]:
					tileset_used_tile_ids[tileset_id].update(used_tile_indexes)
				block_id += 1

def find_unused_block_ids():
	for tileset_id, used_block_ids in tileset_used_block_ids.items():
		try:
			unused_block_ids = build_unused_ids(used_block_ids)
		except ValueError:
			unused_block_ids = set()
		tileset_unused_block_ids[tileset_id].update(unused_block_ids)

def find_unused_tile_ids():
	for tileset_id, used_tile_ids in tileset_used_tile_ids.items():
		domain = set(range(0x100)) - {0x7F}
		unused_tile_ids = build_unused_ids(used_tile_ids, domain)
		tileset_unused_tile_ids[tileset_id].update(unused_tile_ids)

def main():
	print('Reading tileset IDs from %s...' % tileset_filename, file=sys.stderr)
	read_tileset_ids()
	print('Reading map tilesets from %s...' % map_headers_filename, file=sys.stderr)
	read_map_tilesets()
	print('Reading block file names from %s...' % block_data_filename, file=sys.stderr)
	read_block_filenames()
	print('Reading used block IDs from each %s...' % (block_filename_fmt % '<name>'), file=sys.stderr)
	read_used_block_ids()
	print('Reading used block IDs from %s...' % map_headers_2_filename, file=sys.stderr)
	read_used_block_ids_2()
	print('Reading used tile IDs from each %s and %s...' % (metatile_filename_fmt % '##', attribute_filename_fmt % '##'), file=sys.stderr)
	read_used_tile_ids()
	print('Finding unused block IDs...', file=sys.stderr)
	find_unused_block_ids()
	print('Finding unused tile IDs...', file=sys.stderr)
	find_unused_tile_ids()
	print('Printing results...', file=sys.stderr)
	for tileset_id in sorted(tileset_unused_tile_ids, key=tileset_names.index):
		print('tileset %s:' % tileset_id)
		print('\tmaps = %s' % pretty_join(tileset_maps[tileset_id], ', '))
		print('\tunused tiles = %s' % pretty_join(tileset_unused_tile_ids[tileset_id], ' '))
		print('\tunused blocks = %s' % pretty_join(tileset_unused_block_ids[tileset_id], ' '))
		print()

if __name__ == '__main__':
	main()

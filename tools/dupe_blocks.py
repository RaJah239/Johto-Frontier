#!/usr/bin/env python3
# -*- coding: utf-8 -*-

import glob
from itertools import batched

def read_attribute_files():
	"""{metatiles prefix: attributes prefix}: a tileset may use another's attributes."""
	attrs, metas = {}, {}
	label = kind = None
	with open('gfx/tilesets.asm', 'r') as f:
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

for metatiles_path in glob.iglob("data/tilesets/*_metatiles.bin"):
	name = metatiles_path.split("/")[-1].removesuffix("_metatiles.bin")
	with open(metatiles_path, "rb") as file:
		metatiles = file.read()
	attributes_path = f"data/tilesets/{attribute_files.get(name, name)}_attributes.bin"
	with open(attributes_path, "rb") as file:
		attributes = file.read()
	collision_path = metatiles_path.removesuffix("_metatiles.bin") + "_collision.asm"
	assert len(metatiles) == len(attributes)
	assert len(metatiles) % 16 == 0
	try:
		with open(collision_path, "r", encoding="utf-8") as file:
			collisions = [line.split(";")[0].strip() for line in file if line.startswith("\ttilecoll")]
		assert len(metatiles) // 16 == len(collisions)
	except FileNotFoundError:
		# shares another tileset's collision: compare tiles and attributes only
		collisions = [None] * (len(metatiles) // 16)
	tileset = list(zip(batched(metatiles, 16), batched(attributes, 16), collisions))
	for i in range(len(tileset)):
		for j in range(i+1, len(tileset)):
			if tileset[i] == tileset[j]:
				print(f"{name}: blocks ${i:02X} and ${j:02X} are duplicates")

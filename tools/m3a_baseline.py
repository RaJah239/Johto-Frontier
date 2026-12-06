"""Baseline-only fixture builder; never derive expectations from converted code.

Uses legacy M2b table origins and bank selection, including the icon split
at $80 and frame split at $98. Payload spans end at the next symbol or
containing section end, excluding free ROM padding.
"""
from pathlib import Path
import json,hashlib,re
import argparse
parser = argparse.ArgumentParser(description="Freeze approved M2b species/asset expectations for M3a tests")
parser.add_argument("baseline", type=Path, help="directory containing the approved M2b ROM, symbols and map")
parser.add_argument("--output", type=Path, required=True)
args = parser.parse_args()
base=args.baseline
rom=(base/'johtofrontier.gbc').read_bytes()
assert hashlib.sha256(rom).hexdigest() == '6d54fa2feb33f5ae25eb31b62b73b66b5aa7b4f0068c616d9d29ae476d07a61b', 'requires approved M2b ROM'
syms={l.split()[1]:tuple(int(x,16) for x in l.split()[0].split(':')) for l in (base/'johtofrontier.sym').read_text().splitlines() if l and not l.startswith(';')}
maptext=(base/'johtofrontier.map').read_text()
def read(label,offset,n):
 b,a=syms[label];p=b*0x4000+(a&0x3fff)+offset;return rom[p:p+n]
def asset(bank,addr):
 if bank==255:return None
 names=[k for k,v in syms.items() if v==(bank,addr) and '.' not in k]
 assert names,(i,k,bank,hex(addr))
 name=sorted(names)[0];end=min([a for b,a in syms.values() if b==bank and a>addr]+[0x8000])
 section=maptext.split('ROMX bank #'+str(bank)+':')[1].split('ROMX bank #')[0]
 bounds=[int(hi,16)+1 for lo,hi in re.findall(r'SECTION: \$([0-9a-f]+)-\$([0-9a-f]+)',section) if int(lo,16)<=addr<=int(hi,16)]
 if bounds: end=min(end,*bounds)
 data=read(name,0,end-addr)
 return [name,len(data),hashlib.sha256(data).hexdigest()]
def far(label,offset):
 d=read(label,offset,3);return asset(d[0],d[1]|d[2]<<8)
def near(label,offset,bank=None):
 d=read(label,offset,2);return asset(bank or syms[label][0],d[0]|d[1]<<8)
# Match legacy readers, not the new generated table source.
records=[]
for i in range(1,254):
 r={}
 for k,label,n,offset in [('BaseData','BaseData',30,(i-1)*30),('Name','PokemonNames',10,(i-1)*10),('Cry','PokemonCries',6,(i-1)*6),('Palette','PokemonPalettes',8,i*8),('Footprint','Footprints',32,(i-1)*32)]:
  r[k]=read(label,offset,n).hex()
 for k,label,offset in [('Frontpic','PokemonPicPointers',(i-1)*6),('Backpic','PokemonPicPointers',(i-1)*6+3),('Mini','MiniIconPointers',i*3),('MiniMask','MiniMaskPointers',i*3),('Follower','FollowerGraphics',(i-1)*3)]:r[k]=far(label,offset)
 for k,label,bank in [('Icon','IconPointers',syms['QuilavaIcon' if i<128 else 'MrMimeIcon'][0]),('Animation','AnimationPointers',None),('IdleAnimation','AnimationIdlePointers',None),('Frames','FramesPointers',syms['KantoFrames' if i<152 else 'JohtoFrames'][0]),('Bitmask','BitmasksPointers',None)]:r[k]=near(label,(i if k=='Icon' else i-1)*2,bank)
 records.append(r)
forms=[]
for i in range(26):
 r={}
 for k,label,offset in [('Frontpic','UnownPicPointers',i*6),('Backpic','UnownPicPointers',i*6+3),('Mini','MiniUnownPointers',i*3),('MiniMask','MiniUnownMaskPointers',i*3),('Follower','UnownFollowerGraphics',i*3)]:r[k]=far(label,offset)
 for k,label,bank in [('Icon','UnownIconPointers',syms['UnownAIcon'][0]),('Animation','UnownAnimationPointers',None),('IdleAnimation','UnownAnimationIdlePointers',None),('Frames','UnownFramesPointers',syms['UnownsFrames'][0]),('Bitmask','UnownBitmasksPointers',None)]:r[k]=near(label,i*2,bank)
 forms.append(r)
# Sizes checked against layout constants from the content source.
assert read('BaseData',252*30,1) == bytes([253])
args.output.parent.mkdir(parents=True, exist_ok=True)
args.output.write_text(json.dumps({'commit':'2c7fb8825','rom_sha256':hashlib.sha256(rom).hexdigest(),'species':records,'unown':forms},separators=(',',':'))+'\n')

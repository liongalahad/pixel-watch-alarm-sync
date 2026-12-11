#!/usr/bin/env python3
"""Normalize Apktool resource file names containing '$' in an offline clone directory."""
from pathlib import Path
import re, sys
root=Path(sys.argv[1])/'res'
files=[p for p in root.rglob('*') if p.is_file()]
mapping={}
for p in files:
    if '$' not in p.name: continue
    # AAPT2 resource names use the part before the first dot, preserving .9.png.
    name=p.name.split('.',1)[0]
    replacement=name.replace('$','apk_dollar_')
    if replacement in mapping.values() and mapping.get(name)!=replacement:
        raise SystemExit('Resource-name collision')
    mapping[name]=replacement
if not mapping:
    print('No resource names to normalize'); raise SystemExit(0)
pattern=re.compile('|'.join(re.escape(s) for s in sorted(mapping,key=len,reverse=True))+r'(?![A-Za-z0-9_$])')
for p in files:
    if p.suffix != '.xml': continue
    text=p.read_text(encoding='utf-8')
    new=pattern.sub(lambda m:mapping[m.group()],text)
    if new!=text: p.write_text(new,encoding='utf-8')
for p in files:
    name=p.name.split('.',1)[0]
    if name in mapping:
        dest=p.with_name(mapping[name]+p.name[len(name):])
        if dest.exists(): raise SystemExit(f'File collision: {dest}')
        p.rename(dest)
print(f'Normalized {len(mapping)} resource names')

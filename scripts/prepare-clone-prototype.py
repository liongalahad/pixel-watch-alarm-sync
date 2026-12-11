#!/usr/bin/env python3
"""One-shot modification of prepared offline Apktool directories; never contacts devices."""
from pathlib import Path
import sys

if len(sys.argv) != 2:
    raise SystemExit("usage: prepare-clone-prototype.py DECODED_ROOT")
root = Path(sys.argv[1]).resolve()
new='dev.codex.clocklab'

def replace(path, old, new, expected=None):
    text=path.read_text()
    count=text.count(old)
    if expected is not None and count != expected:
        if count == 0 and text.count(new) == expected:
            print(f'{path.relative_to(root)}: already updated')
            return
        raise SystemExit(f'{path}: expected {expected} matches, found {count}; stop')
    if count:
        path.write_text(text.replace(old,new))
    print(f'{path.relative_to(root)}: {count} occurrences')

for name in ('phone','watch','phone-split'):
    manifest=root/name/'AndroidManifest.xml'
    replace(manifest, 'package="com.google.android.deskclock"', f'package="{new}"', 1)

for name in ('phone','watch'):
    manifest=root/name/'AndroidManifest.xml'
    for suffix in ('.provider','.androidx-startup'):
        old='android:authorities="com.google.android.deskclock'+suffix+'"'
        replace(manifest,old,'android:authorities="'+new+suffix+'"')
    for suffix in ('.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION','.permission.RECEIVE_ALERT_BROADCASTS'):
        replace(manifest,'"com.google.android.deskclock'+suffix+'"','"'+new+suffix+'"')

# The separately signed clone must not claim Google's historical app names.
phone_manifest = root / 'phone' / 'AndroidManifest.xml'
for alias in ('com.android.alarmclock', 'com.android.deskclock'):
    replace(phone_manifest, f'    <original-package android:name="{alias}"/>\n', '', 1)

# Changing the DEX makes the optional compiler profile checksums stale.
for profile in ('baseline.prof', 'baseline.profm'):
    (root / 'phone' / 'assets' / 'dexopt' / profile).unlink(missing_ok=True)

manifest=root/'watch/AndroidManifest.xml'
for suffix in ('.READ_PERMISSION','.permission.REMOVE_ALARM','.permission.DEBUG','.permission.MUTATE_TIMER'):
    replace(manifest,'"com.google.android.wearable.deskclock'+suffix+'"','"'+new+'.wear'+suffix+'"')

replace(root/'phone/smali_classes2/css.smali','"com.google.android.deskclock.permission.RECEIVE_ALERT_BROADCASTS"','"'+new+'.permission.RECEIVE_ALERT_BROADCASTS"',2)
for rel in ('smali_classes2/com/google/android/wearable/deskclock/retail/RetailDreamReceiver.smali','smali_classes2/idw.smali','smali/iyi.smali','smali/ive.smali'):
    replace(root/'watch'/rel,'content://com.google.android.deskclock.provider/','content://'+new+'.provider/',1)

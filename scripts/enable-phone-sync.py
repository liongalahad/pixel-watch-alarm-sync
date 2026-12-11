#!/usr/bin/env python3
"""Change the allowlist supplier only for the verified Clock APK build."""
import sys
from pathlib import Path

if len(sys.argv) != 2:
    raise SystemExit("usage: enable-phone-sync.py DECODED_PHONE")

smali_dir = Path(sys.argv[1]) / "smali_classes2"
target = smali_dir / "bcu.smali"
source = target.read_text()
start = source.index(".method public final a()Ljava/lang/Object;")
end = source.index(".end method", start)
method = source[start:end]

payload = method.split(".packed-switch 0x0", 1)[1].split(".end packed-switch", 1)[0]
labels = [line.strip() for line in payload.splitlines() if line.strip().startswith(":")]
if len(labels) != 15 or labels[14] != ":pswitch_0":
    raise SystemExit("Expected eligibility supplier selector 14")
section = method.split(":pswitch_0", 1)[1].split(":pswitch_1", 1)[0]
old = "Ljava/lang/Boolean;->FALSE:Ljava/lang/Boolean;"
new = "Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;"
if method.count(old) != 1 or section.count(old) != 1:
    raise SystemExit("Expected exactly one FALSE in eligibility supplier")
constructor = (smali_dir / "luq.smali").read_text().split(
    ".method public constructor <init>(Landroid/content/Context;[B)V", 1
)[1].split(".end method", 1)[0]
if "const/16 p2, 0xe" not in constructor or "Lbcu;-><init>(I)V" not in constructor:
    raise SystemExit("Expected eligibility supplier constructor")

target.write_text(source[:start] + method.replace(old, new, 1) + source[end:])

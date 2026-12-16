#!/usr/bin/env python3
"""Exercise the embedded UI adapter with lightweight Roblox mocks, not Roblox itself.

Runs against the adapter block as it sits in each shipped source, so the merged
`script` build is checked to carry the exact ornekmenu/Sonuc UI block byte-stable.
"""
import os
from pathlib import Path
import subprocess
import tempfile

root = Path(__file__).resolve().parent.parent
harness = (root / "tests/ui_compat_mock.luau").read_text(encoding="utf-8")

for name in ("Sonuc", "script", "v1.1"):
    source = (root / name).read_text(encoding="utf-8")
    try:
        start = source.index("-- UI adapted from ornekmenu")
    except ValueError:
        start = source.index("local UI = (function()")
    end = source.index("\nlocal Settings = {", start)
    script = harness.replace("-- INSERT UI HERE", source[start:end], 1)

    with tempfile.TemporaryDirectory() as directory:
        path = Path(directory) / "ui_compat.luau"
        path.write_text(script, encoding="utf-8")
        subprocess.run([os.environ.get("LUAU", "luau"), str(path)], check=True)
    print(f"{name}: UI adapter OK")

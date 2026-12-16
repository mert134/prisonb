#!/usr/bin/env python3
"""Load-test whole menu sources under the lightweight Roblox harness.

Runs the full `Sonuc` donor and the merged `script` through tests/full_load_mock.luau
so load-time regressions (nil names, broken port blocks, wiring errors) surface
outside Roblox. Prints LOADOK or a LOADFAIL traceback for each source.
"""
import os
from pathlib import Path
import subprocess
import tempfile
import sys

root = Path(__file__).resolve().parent.parent
harness = (root / "tests/full_load_mock.luau").read_text(encoding="utf-8")

failed = False
for name in ("Sonuc", "script", "v1.1"):
    source = (root / name).read_text(encoding="utf-8")
    combined = harness.replace("-- INSERT SCRIPT HERE", source, 1)
    with tempfile.TemporaryDirectory() as directory:
        path = Path(directory) / "full_load.luau"
        path.write_text(combined, encoding="utf-8")
        result = subprocess.run(
            [os.environ.get("LUAU", "luau"), str(path)],
            capture_output=True, text=True, timeout=120,
        )
    out = result.stdout + result.stderr
    if "LOADOK" in out and "LOADFAIL" not in out:
        print(f"{name}: LOAD OK")
    else:
        failed = True
        print(f"{name}: LOAD FAIL")
        for line in out.splitlines():
            if line.strip():
                print("   ", line)

sys.exit(1 if failed else 0)

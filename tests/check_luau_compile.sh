#!/usr/bin/env bash
# Compile-check every menu source at all optimization levels with luau-compile.
# Requires the Luau CLI: https://github.com/luau-lang/luau (target Luau.Compile.CLI)
set -euo pipefail
cd "$(dirname "$0")/.."
if ! command -v luau-compile >/dev/null 2>&1; then
    echo "luau-compile not found" >&2
    exit 1
fi
for f in Sonuc ornekmenu script v1.1; do
    for o in 0 1 2; do
        luau-compile -O$o "$f" > /dev/null
    done
    echo "$f: OK (O0 O1 O2)"
done

# The merged y0ungDare build must keep the spec's 9 tabs and the port markers.
for tab in Player Visuals Weapons Effects Combat Target Locations Vehicles Configs; do
    grep -q "Title = \"$tab\"" script || { echo "script: missing tab $tab" >&2; exit 1; }
done
grep -q "PORT SHIM LAYER" script || { echo "script: missing port shim layer" >&2; exit 1; }
grep -q "VALKYRIE UI (from \`Sonuc\`" script || { echo "script: missing provenance header" >&2; exit 1; }
echo "script: 9-tab layout + provenance markers OK"

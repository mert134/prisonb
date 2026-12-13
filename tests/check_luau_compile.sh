#!/bin/sh
# Set LUAU_COMPILE to the path of a Luau CLI compiler if it is not on PATH.
set -eu

compiler=${LUAU_COMPILE:-luau-compile}
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

if ! command -v "$compiler" >/dev/null 2>&1; then
    echo "Luau compiler not found: $compiler" >&2
    exit 1
fi

for optimization in 0 1 2; do
    "$compiler" "-O$optimization" "$root/Sonuc" >/dev/null
    echo "Sonuc compiled with -O$optimization"
done

#!/usr/bin/env bash
set -euo pipefail

BINARY="${BINARY:-$(dirname "$0")/../build/src/ini2json}"
OUTDIR="${OUTDIR:-$(dirname "$0")/../test_files}"
COUNT="${COUNT:-1000}"
SECTIONS="${SECTIONS:-3}"
KEYS="${KEYS:-4}"

if [ ! -x "$BINARY" ]; then
    echo "ini2json binary not found at $BINARY"
    echo "Set BINARY env var or build the project first: just build"
    exit 1
fi

mkdir -p "$OUTDIR"/valid "$OUTDIR"/invalid

echo "Generating $COUNT test files ($((COUNT / 2)) valid, $((COUNT / 2)) invalid)..."
echo "Binary: $BINARY"
echo "Output: $OUTDIR"
echo ""

valid_ok=0
valid_fail=0
invalid_ok=0
invalid_fail=0

for i in $(seq 0 $((COUNT / 2 - 1))); do
    seed="$i"
    vfile="$OUTDIR/valid/valid_${seed}.ini"
    ifile="$OUTDIR/invalid/invalid_${seed}.ini"

    "$BINARY" --generate valid --seed "$seed" --sections "$SECTIONS" --keys "$KEYS" > "$vfile"

    if "$BINARY" "$vfile" > /dev/null 2>&1; then
        valid_ok=$((valid_ok + 1))
    else
        valid_fail=$((valid_fail + 1))
        echo "WARNING: valid seed=$seed failed to parse" >&2
    fi

    "$BINARY" --generate invalid --seed "$seed" --sections "$SECTIONS" --keys "$KEYS" > "$ifile"

    if ! "$BINARY" "$ifile" > /dev/null 2>&1; then
        invalid_ok=$((invalid_ok + 1))
    else
        invalid_fail=$((invalid_fail + 1))
        echo "WARNING: invalid seed=$seed unexpectedly parsed successfully" >&2
    fi
done

echo "Done."
echo ""
echo "Results:"
echo "  Valid files:   $valid_ok parsed OK, $valid_fail failed (expected 0 failures)"
echo "  Invalid files: $invalid_ok rejected OK, $invalid_fail incorrectly accepted (expected 0 accepted)"
echo ""
echo "Files written to:"
echo "  $OUTDIR/valid/   (${valid_ok} files)"
echo "  $OUTDIR/invalid/ (${invalid_ok} files)"

if [ "$valid_fail" -gt 0 ] || [ "$invalid_fail" -gt 0 ]; then
    exit 1
fi

#!/usr/bin/env bash
set -euo pipefail

BINARY="${BINARY:-$(dirname "$0")/../build/src/ini2json}"
TESTDIR="${TESTDIR:-$(dirname "$0")/../test_files}"

R="\033[31m"
G="\033[32m"
Y="\033[33m"
B="\033[34m"
M="\033[35m"
C="\033[36m"
N="\033[0m"
BOLD="\033[1m"

if [ ! -x "$BINARY" ]; then
    echo -e "${R}ini2json binary not found at $BINARY${N}"
    exit 1
fi

valid_files=("$TESTDIR"/valid/*.ini)
invalid_files=("$TESTDIR"/invalid/*.ini)

if [ ${#valid_files[@]} -eq 0 ] || [ ! -f "${valid_files[0]}" ]; then
    echo -e "${Y}No test files found in $TESTDIR. Run generate_test_files.sh first.${N}"
    exit 1
fi

vtotal=${#valid_files[@]}
itotal=${#invalid_files[@]}

vpass=0
vfail=0
vok_parse=0
vok_hash=0
ipass=0
ifail=0

echo -e "${BOLD}============================${N}"
echo -e "${BOLD}  ini2json  tool  test suite ${N}"
echo -e "${BOLD}============================${N}"
echo ""
echo -e "${B}Valid files:${N}   $vtotal"
echo -e "${B}Invalid files:${N} $itotal"
echo ""

echo -e "${C}--- Valid files (expect: exit 0 + stable hash) ---${N}"
for f in "${valid_files[@]}"; do
    name=$(basename "$f")
    rc=0
    out=$("$BINARY" "$f" 2>&1) || rc=$?
    hash=$(echo "$out" | sha256sum | cut -d' ' -f1)

    if [ "$rc" -eq 0 ]; then
        if [[ "$out" == "{"* ]]; then
            vok_parse=$((vok_parse + 1))
            vok_hash=$((vok_hash + 1))
            echo -e "  ${G}OK${N}   $name  $hash"
        else
            vok_parse=$((vok_parse + 1))
            echo -e "  ${Y}WARN${N} $name  exit 0 but output doesn't start with '{'  $hash"
        fi
        vpass=$((vpass + 1))
    else
        vfail=$((vfail + 1))
        echo -e "  ${R}FAIL${N} $name  exit code $rc"
    fi
done

echo ""
echo -e "${C}--- Invalid files (expect: exit 1) ---${N}"
for f in "${invalid_files[@]}"; do
    name=$(basename "$f")
    rc=0
    out=$("$BINARY" "$f" 2>&1) || rc=$?
    errhash=$(echo "$out" | sha256sum | cut -d' ' -f1)

    if [ "$rc" -eq 1 ]; then
        ipass=$((ipass + 1))
        echo -e "  ${G}OK${N}   $name  $errhash"
    else
        ifail=$((ifail + 1))
        echo -e "  ${R}FAIL${N} $name  exit code $rc (expected 1)  $errhash"
    fi
done

echo ""
echo -e "${BOLD}============================${N}"
echo -e "${BOLD}  Summary${N}"
echo -e "${BOLD}============================${N}"
echo -e "  ${G}Valid:${N}   $vpass/$vtotal passed"
echo -e "  ${R}Invalid:${N} $ipass/$itotal correctly rejected"
echo ""

if [ "$vfail" -gt 0 ] || [ "$ifail" -gt 0 ]; then
    echo -e "${R}Some tests FAILED.${N}"
    exit 1
else
    echo -e "${G}All tests passed.${N}"
fi

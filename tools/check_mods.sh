#!/usr/bin/env bash
# Compile check for the mods: boots the game headless (no window, no sound
# UI), lets DefiladeSE load every mod, then stops it. Any GDScript parse or
# compile error, or a mod that disables itself, fails the check.
#
# usage: bash tools/check_mods.sh [seconds]   (default 75: the game needs ~35 s to boot)
# Run with the game closed. DEFILADE_MOD_CHECK=1 makes the mods compile every
# lib/*.gd at boot, not only the scripts they load straight away.

GAME="${DEFILADE_DIR:-/c/Program Files (x86)/Steam/steamapps/common/Defilade Demo}"
SECS="${1:-75}"
OUT="$(mktemp)"

cd "$GAME" || { echo "game not found: $GAME"; exit 2; }
DEFILADE_MOD_CHECK=1 timeout "$SECS" ./Defilade.exe --headless > "$OUT" 2>&1

grep -E "Loaded mod|ready" "$OUT" | grep -v "^\[perf\]"
BAD="$(grep -E "Parse Error|SCRIPT ERROR|Compile error|failed to compile|mod check:|cannot load|mod disabled" "$OUT")"
if [ -n "$BAD" ]; then
	echo
	echo "FAILED:"
	echo "$BAD"
	rm -f "$OUT"
	exit 1
fi
if ! grep -q "Loaded mod" "$OUT"; then
	echo "FAILED: no mods loaded within ${SECS}s (try a longer time)"
	rm -f "$OUT"
	exit 1
fi
echo
echo "OK: all mods compiled and loaded."
rm -f "$OUT"

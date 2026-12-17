#!/usr/bin/env bash
# Runs every Gravebound headless test scene and exits non-zero on any failure.
# Usage: tools/run_tests.sh [path-to-godot-binary]
set -u
GODOT="${1:-godot}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 1
FAIL=0

run_scene() {
  local scene="$1"; shift
  local out
  out=$("$GODOT" --headless --path . "res://scenes/${scene}.tscn" -- "$@" 2>&1)
  local code=$?
  echo "$out" | grep -E "_PASS|_FAIL|FAIL:|INVENTORY|SCRIPT ERROR|Parse Error" | sed "s/^/[${scene}] /"
  if [ $code -ne 0 ] || ! echo "$out" | grep -qE "_PASS|INVENTORY"; then
    echo "[${scene}] FAILED (exit ${code})"
    FAIL=1
  fi
}

run_scene CombatTest
run_scene EconomyTest
run_scene SaveTest
run_scene ComplexityTest
run_scene VariantsTest
run_scene RingTest
run_scene BearerTest
run_scene InventoryTest
run_scene PolishTest
run_scene DungeonTest
run_scene RunTest
run_scene InputTest
run_scene FullRunTest --floor=1
run_scene FullRunTest --floor=2
run_scene FullRunTest --floor=3
run_scene FullRunTest --floor=4
run_scene FullRunTest --floor=5
run_scene DeepTest
run_scene GrandTest

if [ $FAIL -ne 0 ]; then
  echo "TEST SUITE FAILED"
  exit 1
fi
echo "ALL TESTS PASSED"

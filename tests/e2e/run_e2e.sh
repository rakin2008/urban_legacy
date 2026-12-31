#!/usr/bin/env bash
set -uo pipefail

# URBAN LEGACY — 4-Tier E2E Test Suite Runner
# Usage: ./tests/e2e/run_e2e.sh [1|2|3|4|all] [--allow-unwired]
#
# Exit codes:
#   0 = All checks PASS (or FAIL=0 when --allow-unwired is passed)
#   1 = One or more real FAIL / SCRIPT ERROR / Parse Error / timeout
#   2 = Zero real failures, but one or more SKIP [NOT_YET_WIRED] remain (pending M1-M6)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
GODOT_BIN="${GODOT_BIN:-/home/antigravity/.local/bin/godot}"
E2E_TIMEOUT="${E2E_TIMEOUT:-45}"
TMP_ROOT="${E2E_TMP_ROOT:-$PROJECT_ROOT/.e2e_tmp}"

TIER="all"
ALLOW_UNWIRED=0

for arg in "$@"; do
  case "$arg" in
    1|2|3|4|all) TIER="$arg" ;;
    --allow-unwired) ALLOW_UNWIRED=1 ;;
    -h|--help)
      echo "Usage: $0 [1|2|3|4|all] [--allow-unwired]"
      exit 0
      ;;
    *)
      echo "Unknown argument: $arg" >&2
      echo "Usage: $0 [1|2|3|4|all] [--allow-unwired]" >&2
      exit 1
      ;;
  esac
done

if [[ ! -x "$GODOT_BIN" ]]; then
  echo "ERROR: Godot binary not found or not executable: $GODOT_BIN" >&2
  exit 1
fi

mkdir -p "$TMP_ROOT"
RUN_DIR="$(mktemp -d -p "$TMP_ROOT" "run_XXXXXX")"
cleanup() {
  rm -rf "$RUN_DIR"
  rmdir "$TMP_ROOT" 2>/dev/null || true
}
trap cleanup EXIT

# Suite registry: "tier|scene_path|save_mode"
# save_mode=save   -> run WITHOUT -- --test (verifies real disk persistence in isolated XDG_DATA_HOME)
# save_mode=nosave -> run WITH    -- --test (isolated XDG_DATA_HOME, save_enabled=false)
SUITES=(
  "1|tests/e2e/t1_core_assets.tscn|nosave"
  "1|tests/e2e/t1_saves_state.tscn|save"
  "2|tests/e2e/t2_boundaries.tscn|nosave"
  "2|tests/e2e/t2_save_corruption.tscn|save"
  "3|tests/e2e/t3_pairwise.tscn|save"
  "4|tests/e2e/t4_scenarios.tscn|save"
  "4|tests/e2e/t4_regression_sweep.tscn|nosave"
)

TOTAL_PASS=0
TOTAL_FAIL=0
TOTAL_SKIP=0
TOTAL_SCRIPT_ERRORS=0
SUITES_RUN=0

printf "=====================================================================\n"
printf "URBAN LEGACY E2E Runner | tier=%s | allow_unwired=%d | timeout=%ss\n" "$TIER" "$ALLOW_UNWIRED" "$E2E_TIMEOUT"
printf "=====================================================================\n"

for entry in "${SUITES[@]}"; do
  IFS='|' read -r s_tier s_scene s_mode <<< "$entry"
  if [[ "$TIER" != "all" && "$TIER" != "$s_tier" ]]; then
    continue
  fi
  SUITES_RUN=$((SUITES_RUN + 1))
  s_name="$(basename "$s_scene" .tscn)"
  s_xdg="$RUN_DIR/xdg_${s_name}"
  s_log="$RUN_DIR/${s_name}.log"
  mkdir -p "$s_xdg"

  cmd=("$GODOT_BIN" --headless --fixed-fps 60 "$s_scene")
  if [[ "$s_mode" == "nosave" ]]; then
    cmd+=(-- --test)
  fi

  printf "\n--- [Tier %s] %s (%s) ---\n" "$s_tier" "$s_name" "$s_mode"
  XDG_DATA_HOME="$s_xdg" timeout "$E2E_TIMEOUT" "${cmd[@]}" >"$s_log" 2>&1
  rc=$?

  # Detect fatal GDScript/engine errors regardless of exit code
  err_hits=$(grep -cE '^[[:space:]]*(SCRIPT ERROR:|Parse Error:|ERROR: Failed to load script|ERROR: Cannot open file)' "$s_log" || true)
  if [[ "$err_hits" -gt 0 ]]; then
    TOTAL_SCRIPT_ERRORS=$((TOTAL_SCRIPT_ERRORS + err_hits))
    echo "  [SCRIPT_ERROR] Detected $err_hits fatal error line(s):"
    grep -E '^[[:space:]]*(SCRIPT ERROR:|Parse Error:|ERROR: Failed to load script|ERROR: Cannot open file)' "$s_log" | head -n 10 | sed 's/^/    /'
  fi

  # Extract E2E_RESULT line
  result_line=$(grep -E '^E2E_RESULT ' "$s_log" | tail -n 1 || true)
  s_pass=0
  s_fail=0
  s_skip=0
  if [[ -n "$result_line" ]]; then
    s_pass=$(echo "$result_line" | sed -n 's/.*pass=\([0-9]*\).*/\1/p')
    s_fail=$(echo "$result_line" | sed -n 's/.*fail=\([0-9]*\).*/\1/p')
    s_skip=$(echo "$result_line" | sed -n 's/.*skip=\([0-9]*\).*/\1/p')
    s_pass=${s_pass:-0}
    s_fail=${s_fail:-0}
    s_skip=${s_skip:-0}
  else
    s_fail=1
    echo "  [NO_RESULT] Suite exited (rc=$rc) without E2E_RESULT summary!"
    tail -n 15 "$s_log" | sed 's/^/    /'
  fi

  if [[ "$rc" -eq 124 ]]; then
    s_fail=$((s_fail + 1))
    echo "  [TIMEOUT] Suite exceeded ${E2E_TIMEOUT}s limit!"
  elif [[ "$rc" -ne 0 && "$rc" -ne 2 && "$s_fail" -eq 0 ]]; then
    s_fail=$((s_fail + 1))
    echo "  [BAD_EXIT] Suite exited unexpectedly with rc=$rc"
  fi

  if [[ "$err_hits" -gt 0 ]]; then
    s_fail=$((s_fail + err_hits))
  fi

  TOTAL_PASS=$((TOTAL_PASS + s_pass))
  TOTAL_FAIL=$((TOTAL_FAIL + s_fail))
  TOTAL_SKIP=$((TOTAL_SKIP + s_skip))

  # Show failures and skips concisely
  if grep -q '^FAIL ' "$s_log"; then
    grep '^FAIL ' "$s_log" | sed 's/^/  /'
  fi
  if grep -q '^SKIP \[NOT_YET_WIRED\]' "$s_log"; then
    grep '^SKIP \[NOT_YET_WIRED\]' "$s_log" | sed 's/^/  /'
  fi

  printf "  Summary: PASS=%d  FAIL=%d  SKIP=%d  (exit=%d)\n" "$s_pass" "$s_fail" "$s_skip" "$rc"
done

printf "\n=====================================================================\n"
printf "TOTALS (%d suites): PASS=%d  FAIL=%d  SKIP=%d  SCRIPT_ERRORS=%d\n" \
  "$SUITES_RUN" "$TOTAL_PASS" "$TOTAL_FAIL" "$TOTAL_SKIP" "$TOTAL_SCRIPT_ERRORS"
printf "=====================================================================\n"

if [[ "$TOTAL_FAIL" -gt 0 || "$TOTAL_SCRIPT_ERRORS" -gt 0 ]]; then
  exit 1
fi
if [[ "$TOTAL_SKIP" -gt 0 && "$ALLOW_UNWIRED" -eq 0 ]]; then
  exit 2
fi
exit 0

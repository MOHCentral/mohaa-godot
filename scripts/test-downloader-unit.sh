#!/usr/bin/env bash
# test-downloader-unit.sh — Run MapDownloader + CacheManager unit tests headlessly.
#
# These tests verify the audit fixes:
#   - Path traversal sanitisation
#   - find_cached_file_by_name exact matching
#   - pr_downloads filelist parsing + queue size limits
#   - Reconnect loop prevention
#   - _fail() re-entry guard
#   - HTTP cancellation helper
#   - Dead variable removal
#
# Prerequisites:
#   - godot in PATH (CI uses Godot 4.6.1), plus timeout
#   - No native extension or game data required
#
# Usage:
#   ./scripts/test-downloader-unit.sh
#
# Exit codes:
#   0  All tests passed
#   1  One or more tests failed
#   2  Setup/infrastructure error

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PROJECT_DIR="$REPO_ROOT/project"
LOG_DIR="$REPO_ROOT/test-results"
SUMMARY_FILE="$LOG_DIR/downloader-unit-test-latest.summary"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"

mkdir -p "$LOG_DIR"

# Colours
if [[ -t 1 ]]; then
    RED=$'\033[0;31m'; GREEN=$'\033[0;32m'; BOLD=$'\033[1m'; RESET=$'\033[0m'
else
    RED=''; GREEN=''; BOLD=''; RESET=''
fi

echo "${BOLD}========================================"
echo " MapDownloader + CacheManager Unit Tests"
echo "========================================${RESET}"
echo ""

# Check prerequisites.
if ! command -v godot &>/dev/null; then
    echo "${RED}ERROR: 'godot' not found in PATH${RESET}" >&2
    exit 2
fi

LOG_FILE="$LOG_DIR/downloader-unit-test-$TIMESTAMP.log"

TEST_DATA_DIR="$(mktemp -d)"
trap 'rm -rf -- "$TEST_DATA_DIR"' EXIT
export XDG_DATA_HOME="$TEST_DATA_DIR/data"
export XDG_CONFIG_HOME="$TEST_DATA_DIR/config"
export XDG_CACHE_HOME="$TEST_DATA_DIR/cache"

cd "$PROJECT_DIR"

# Run headlessly with a 30-second timeout.
set +e
timeout 30s godot --headless res://TestDownloaderUnit.tscn 2>&1 | tee "$LOG_FILE"
RUN_STATUS=("${PIPESTATUS[@]}")
EXIT_CODE=${RUN_STATUS[0]}
set -e

echo ""

# Parse results from log.
PASS_COUNT=$(grep -c '\[✓\]' "$LOG_FILE" 2>/dev/null) || PASS_COUNT=0
FAIL_COUNT=$(grep -c '\[✗\]' "$LOG_FILE" 2>/dev/null) || FAIL_COUNT=0

echo "Passed:  $PASS_COUNT"
echo "Failed:  $FAIL_COUNT"
echo ""

RESULT=FAIL
if [[ $EXIT_CODE -eq 0 && ${RUN_STATUS[1]} -eq 0 && $FAIL_COUNT -eq 0 && $PASS_COUNT -gt 0 ]] &&
    grep -Fxq 'DownloaderUnitTest: OVERALL PASS' "$LOG_FILE" &&
    ! grep -q '^SCRIPT ERROR:' "$LOG_FILE"; then
    RESULT=PASS
fi

{
    echo "downloader-unit-test $TIMESTAMP"
    echo "pass=$PASS_COUNT fail=$FAIL_COUNT"
    echo "exit=$EXIT_CODE"
    echo "result=$RESULT"
} > "$SUMMARY_FILE"

if [[ $RESULT == PASS ]]; then
    echo "${GREEN}RESULT: PASS${RESET}"
    exit 0
fi
echo "${RED}RESULT: FAIL (Godot exit $EXIT_CODE)${RESET}"
exit 1

#!/usr/bin/env bash

# Smoke test for gh-issue-copy
# Quick sanity check that the script works

set -e

echo "🧪 Running smoke tests for gh-issue-copy..."
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT="$SCRIPT_DIR/gh-issue-copy"

# Test 1: Script exists and is executable
echo -n "✓ Script exists and is executable... "
if [[ -x "$SCRIPT" ]]; then
  echo "PASS"
else
  echo "FAIL"
  exit 1
fi

# Test 2: Shows help without arguments
echo -n "✓ Shows help without arguments... "
if bash "$SCRIPT" | grep -q "Usage: gh issue-copy"; then
  echo "PASS"
else
  echo "FAIL"
  exit 1
fi

# Test 3: Shows help with --help
echo -n "✓ Shows help with --help flag... "
if bash "$SCRIPT" --help | grep -q "Copy a GitHub issue"; then
  echo "PASS"
else
  echo "FAIL"
  exit 1
fi

# Test 4: Handles invalid arguments
echo -n "✓ Handles invalid arguments... "
if bash "$SCRIPT" invalid-format 2>&1 | grep -q "Invalid issue format"; then
  echo "PASS"
else
  echo "FAIL"
  exit 1
fi

# Test 5: Rejects unknown options
echo -n "✓ Rejects unknown options... "
if bash "$SCRIPT" --unknown-option 2>&1 | grep -q "Unknown option"; then
  echo "PASS"
else
  echo "FAIL"
  exit 1
fi

echo ""
echo "✅ All smoke tests passed!"
echo ""
echo "To run the full test suite:"
echo "  ./run-tests.sh"

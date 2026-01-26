#!/usr/bin/env bash

# Test runner script for gh-issue-copy
# Runs all bats tests using the bats submodule

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "========================================="
echo "  gh-issue-copy Test Suite"
echo "========================================="
echo ""

# Get the directory of this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEST_DIR="$SCRIPT_DIR/test"
BATS_BIN="$TEST_DIR/bats/bin/bats"

# Check if bats submodule is initialized
if [[ ! -f "$BATS_BIN" ]]; then
  echo -e "${RED}Error: bats submodule not initialized${NC}"
  echo ""
  echo "Please initialize git submodules:"
  echo "  git submodule update --init --recursive"
  exit 1
fi

# Check if test directory exists
if [[ ! -d "$TEST_DIR" ]]; then
  echo -e "${RED}Error: Test directory not found: $TEST_DIR${NC}"
  exit 1
fi

# Run tests
echo "Running tests..."
echo ""

if "$BATS_BIN" "$TEST_DIR"/*.bats; then
  echo ""
  echo -e "${GREEN}========================================="
  echo "  All tests passed! ✓"
  echo -e "=========================================${NC}"
  exit 0
else
  echo ""
  echo -e "${RED}========================================="
  echo "  Some tests failed ✗"
  echo -e "=========================================${NC}"
  exit 1
fi

# Quick Test Reference

## Setup

Initialize bats submodules (one-time):
```bash
git submodule update --init --recursive
# or
make init
```

## Running Tests

```bash
# Run all tests
./run-tests.sh
# or
make test

# Run specific test file
test/bats/bin/bats test/argument_parsing.bats
test/bats/bin/bats test/issue_copying.bats
test/bats/bin/bats test/overrides.bats
test/bats/bin/bats test/error_handling.bats

# Run with verbose output
test/bats/bin/bats -t test/*.bats

# Run with TAP format
test/bats/bin/bats --tap test/*.bats
```

## Test Files

- **test_helper.bash** - Setup, teardown, and mock functions
- **argument_parsing.bats** - Tests for CLI arguments (23 tests)
- **issue_copying.bats** - Tests for copying issues/PRs (13 tests)
- **overrides.bats** - Tests for override options (15 tests)
- **error_handling.bats** - Tests for error cases (11 tests)

**Total: ~62 test cases**

## Mock Functions

```bash
# Simple mock that returns data
mock_gh_simple
export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
create_mock_issue_response "Title" "Body" "labels" "assignees" "milestone" > "$GH_MOCK_RESPONSE_FILE"

# Mock that fails
mock_gh_fail "Error message"

# Check if gh was called
gh_was_called

# Get arguments passed to gh
get_gh_args
```

## Example Test

```bash
@test "copies issue within same repository" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test Issue" "Body" "bug" "user1" "v1.0" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123
  
  assert_success
  assert_output --partial "Successfully copied issue"
  assert gh_issue_create_was_called
}
```

## Debugging

```bash
# Run single test
bats test/argument_parsing.bats --filter "shows help"

# Add debug output in test
echo "Debug: $output" >&3

# Check test temp directory
echo "$TEST_TEMP_DIR"
```

## CI/CD

Tests run automatically on GitHub Actions:
- Ubuntu latest
- macOS latest
- On push to main/master
- On pull requests

See `.github/workflows/test.yml`

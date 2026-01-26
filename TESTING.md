# Development Guide

## Testing

This project uses [bats-core](https://github.com/bats-core/bats-core) (Bash Automated Testing System) for testing.

### Setup

The project includes bats-core and related libraries as git submodules. Initialize them with:

```bash
git submodule update --init --recursive
```

Or use the Makefile:

```bash
make init
```

**No separate installation required!** The bats binary is included in the `test/bats/` directory as a git submodule.

### Running Tests

Run all tests:
```bash
./run-tests.sh
```

Or use Make:
```bash
make test
```

Run specific test file:
```bash
test/bats/bin/bats test/argument_parsing.bats
```

Run tests with verbose output:
```bash
test/bats/bin/bats -t test/*.bats
```

### Test Structure

The test suite is organized into several files:

- `test/test_helper.bash` - Helper functions and setup/teardown for all tests
- `test/argument_parsing.bats` - Tests for command-line argument parsing
- `test/issue_copying.bats` - Tests for issue/PR copying functionality
- `test/overrides.bats` - Tests for override options (--title, --label, etc.)
- `test/error_handling.bats` - Tests for error messages and edge cases

**Test Libraries (git submodules):**
- `test/bats/` - bats-core test framework
- `test/bats-support/` - Supporting library for bats tests
- `test/bats-assert/` - Assertion library for bats tests

### Writing Tests

Tests use the bats format with helper functions for mocking:

```bash
@test "description of what is being tested" {
  # Setup mocks
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "labels" "assignees" "milestone" > "$GH_MOCK_RESPONSE_FILE"
  
  # Run the command
  run bash "$SCRIPT_PATH" 123
  
  # Assert expectations
  assert_success
  assert_output --partial "expected text"
}
```

### Test Helpers

Available helper functions in `test_helper.bash`:

- `mock_gh_simple` - Creates a mock `gh` command
- `mock_gh_fail` - Creates a mock that fails
- `create_mock_issue_response` - Generates mock issue JSON
- `create_mock_pr_response` - Generates mock PR JSON
- `gh_was_called` - Checks if gh was invoked
- `gh_issue_create_was_called` - Checks if issue was created
- `get_gh_args` - Gets arguments passed to gh

### Continuous Integration

Tests run automatically on GitHub Actions for:
- Every push to main/master branches
- Every pull request
- Both Ubuntu and macOS environments

See `.github/workflows/test.yml` for CI configuration.

### Test Coverage

Current test coverage includes:

✅ Argument parsing and validation  
✅ Issue and pull request copying  
✅ Override options (title, body, labels, etc.)  
✅ Error handling and edge cases  
✅ URL parsing (issue and PR URLs)  
✅ Cross-repository copying  
✅ Metadata preservation (labels, assignees, milestones)  

### Debugging Tests

To debug a failing test:

1. Run the specific test file:
   ```bash
   bats test/argument_parsing.bats
   ```

2. Add debug output in your test:
   ```bash
   echo "Debug: $output" >&3
   ```

3. Check the temporary directory created during tests (printed in errors)

4. Run with tap output for more details:
   ```bash
   bats --tap test/argument_parsing.bats
   ```

### Contributing Tests

When adding new features:

1. Write tests first (TDD approach recommended)
2. Run tests locally before pushing
3. Ensure all tests pass on both macOS and Linux
4. Add tests for error cases and edge conditions
5. Update test documentation if adding new helpers

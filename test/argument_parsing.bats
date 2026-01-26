#!/usr/bin/env bats

load test_helper

@test "shows help when no arguments provided" {
  run bash "$SCRIPT_PATH"
  assert_success
  assert_output --partial "Usage: gh issue-copy"
}

@test "shows help with --help flag" {
  run bash "$SCRIPT_PATH" --help
  assert_success
  assert_output --partial "Usage: gh issue-copy"
  assert_output --partial "Copy a GitHub issue or pull request"
}

@test "shows help with -h flag" {
  run bash "$SCRIPT_PATH" -h
  assert_success
  assert_output --partial "Usage: gh issue-copy"
}

@test "accepts issue number as argument" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test Issue" "Test body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123
  assert gh_was_called
}

@test "accepts issue URL as argument" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test Issue" "Test body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" "https://github.com/owner/repo/issues/123"
  assert gh_was_called
}

@test "accepts PR URL as argument" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_pr_response "Test PR" "Test body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" "https://github.com/owner/repo/pull/456"
  assert gh_was_called
}

@test "accepts destination repository as second argument" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test Issue" "Test body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 "destowner/destrepo"
  assert gh_was_called
}

@test "fails with invalid issue format" {
  run bash "$SCRIPT_PATH" "invalid-format"
  assert_failure
  assert_output --partial "Invalid issue format"
}

@test "fails with too many positional arguments" {
  run bash "$SCRIPT_PATH" 123 repo1 repo2
  assert_failure
  assert_output --partial "Too many positional arguments"
}

@test "accepts --title option" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Original Title" "Test body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 --title "Custom Title"
  assert gh_was_called
  assert_output --partial "Using custom title"
}

@test "accepts -t option for title" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Original Title" "Test body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 -t "Custom Title"
  assert gh_was_called
  assert_output --partial "Using custom title"
}

@test "fails when --title has no argument" {
  run bash "$SCRIPT_PATH" 123 --title
  assert_failure
  assert_output --partial "Option --title requires an argument"
}

@test "accepts --body option" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test Title" "Original body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 --body "Custom body"
  assert gh_was_called
  assert_output --partial "Using custom body"
}

@test "accepts --label option" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test Title" "Test body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 --label "bug,enhancement"
  assert gh_was_called
}

@test "accepts multiple --label flags" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test Title" "Test body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 -l bug -l enhancement
  assert gh_was_called
  assert_output --partial "Using custom labels"
}

@test "accepts --assignee option" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test Title" "Test body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 --assignee "@me"
  assert gh_was_called
}

@test "accepts --milestone option" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test Title" "Test body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 --milestone "v1.0"
  assert gh_was_called
  assert_output --partial "Using custom milestone"
}

@test "accepts --project option" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test Title" "Test body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 --project "Sprint 1"
  assert gh_was_called
}

@test "accepts multiple --project flags" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test Title" "Test body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 -p "Sprint 1" -p "Roadmap"
  assert gh_was_called
}

@test "fails with unknown option" {
  run bash "$SCRIPT_PATH" 123 --unknown-option
  assert_failure
  assert_output --partial "Unknown option: --unknown-option"
}

@test "accepts mixed positional and optional arguments" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test Title" "Test body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 destowner/destrepo --title "New Title" --label bug
  assert gh_was_called
}

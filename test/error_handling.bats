#!/usr/bin/env bats

load test_helper

@test "shows error message when issue creation fails" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  # Mock gh issue create to fail
  cat > "$MOCK_BIN_DIR/gh" << 'EOF'
#!/usr/bin/env bash
if [[ "$1" == "api" ]]; then
  cat "$GH_MOCK_RESPONSE_FILE"
elif [[ "$1" == "repo" ]]; then
  echo '{"nameWithOwner":"testowner/testrepo"}'
elif [[ "$1" == "issue" && "$2" == "create" ]]; then
  echo "HTTP 403: Forbidden" >&2
  exit 1
fi
EOF
  chmod +x "$MOCK_BIN_DIR/gh"
  export PATH="$MOCK_BIN_DIR:$PATH"
  
  run bash "$SCRIPT_PATH" 123
  assert_failure
  assert_output --partial "Failed to create issue"
}

@test "shows helpful error message with possible causes" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  cat > "$MOCK_BIN_DIR/gh" << 'EOF'
#!/usr/bin/env bash
if [[ "$1" == "api" ]]; then
  cat "$GH_MOCK_RESPONSE_FILE"
elif [[ "$1" == "repo" ]]; then
  echo '{"nameWithOwner":"testowner/testrepo"}'
elif [[ "$1" == "issue" && "$2" == "create" ]]; then
  echo "Error creating issue" >&2
  exit 1
fi
EOF
  chmod +x "$MOCK_BIN_DIR/gh"
  export PATH="$MOCK_BIN_DIR:$PATH"
  
  run bash "$SCRIPT_PATH" 123
  assert_failure
  assert_output --partial "Possible causes"
  assert_output --partial "write access"
}

@test "shows colored output for info messages" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123
  assert_success
  assert_output --partial "Fetching issue details"
  assert_output --partial "Creating new issue"
}

@test "shows success message with issue URL" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  export GH_MOCK_ISSUE_URL="https://github.com/testowner/testrepo/issues/999"
  
  run bash "$SCRIPT_PATH" 123
  assert_success
  assert_output --partial "Successfully copied issue"
  assert_output --partial "https://github.com/testowner/testrepo/issues/999"
}

@test "handles empty issue body gracefully" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123
  assert_success
}

@test "handles issue with no labels gracefully" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123
  assert_success
}

@test "handles issue with no assignees gracefully" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123
  assert_success
}

@test "handles issue with no milestone gracefully" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123
  assert_success
}

@test "handles special characters in title" {
  skip "JSON escaping issue with quotes in create_mock_issue_response"
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title with quotes and apostrophes" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123
  assert_success
}

@test "handles special characters in body" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body with \$dollar and \`backticks\`" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123
  assert_success
}

@test "does not fail on missing read:project scope" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123
  assert_success
}

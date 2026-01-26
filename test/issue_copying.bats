#!/usr/bin/env bats

load test_helper

@test "copies issue within same repository" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test Issue" "This is the body" "bug,enhancement" "user1" "v1.0" > "$GH_MOCK_RESPONSE_FILE"
  export GH_MOCK_ISSUE_URL="https://github.com/testowner/testrepo/issues/999"
  
  run bash "$SCRIPT_PATH" 123
  assert_success
  assert gh_issue_create_was_called
  assert_output --partial "Found as issue"
  assert_output --partial "Successfully copied issue"
}

@test "copies pull request as issue" {
  # First call returns empty issue, second call returns PR data
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  
  # Create a mock that returns empty for issue, then PR data
  cat > "$MOCK_BIN_DIR/gh" << 'EOF'
#!/usr/bin/env bash
echo "1" > "$TEST_TEMP_DIR/gh_called"
echo "$@" >> "$TEST_TEMP_DIR/gh_args"

if [[ "$1" == "api" && "$2" == "graphql" ]]; then
  # Check if this is the first or second call based on query content
  if grep -q "issue(" <<< "$*"; then
    # First call - return empty issue
    echo '{"data":{"repository":{"issue":null}}}'
  elif grep -q "pullRequest(" <<< "$*"; then
    # Second call - return PR data
    cat << 'PRDATA'
{
  "data": {
    "repository": {
      "pullRequest": {
        "title": "Test PR",
        "body": "PR body",
        "labels": {"nodes": [{"name": "bug"}]},
        "assignees": {"nodes": []},
        "milestone": null,
        "projectsV2": {"nodes": []}
      }
    }
  }
}
PRDATA
  fi
elif [[ "$1" == "repo" ]]; then
  echo '{"nameWithOwner":"testowner/testrepo"}'
elif [[ "$1" == "issue" && "$2" == "create" ]]; then
  echo "1" > "$TEST_TEMP_DIR/gh_issue_called"
  echo "https://github.com/testowner/testrepo/issues/999"
fi
EOF
  chmod +x "$MOCK_BIN_DIR/gh"
  export PATH="$MOCK_BIN_DIR:$PATH"
  
  run bash "$SCRIPT_PATH" 456
  assert_success
  assert_output --partial "Found as pull request"
  assert gh_issue_create_was_called
}

@test "parses issue URL correctly" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "URL Issue" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" "https://github.com/owner/repo/issues/123"
  assert_success
  assert_output --partial "Copying issue #123"
}

@test "parses PR URL correctly" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  
  cat > "$MOCK_BIN_DIR/gh" << 'EOF'
#!/usr/bin/env bash
if [[ "$1" == "api" && "$2" == "graphql" ]]; then
  if grep -q "issue(" <<< "$*"; then
    echo '{"data":{"repository":{"issue":null}}}'
  elif grep -q "pullRequest(" <<< "$*"; then
    cat << 'PRDATA'
{
  "data": {
    "repository": {
      "pullRequest": {
        "title": "Test PR",
        "body": "PR body",
        "labels": {"nodes": []},
        "assignees": {"nodes": []},
        "milestone": null,
        "projectsV2": {"nodes": []}
      }
    }
  }
}
PRDATA
  fi
elif [[ "$1" == "issue" && "$2" == "create" ]]; then
  echo "https://github.com/owner/repo/issues/999"
fi
EOF
  chmod +x "$MOCK_BIN_DIR/gh"
  export PATH="$MOCK_BIN_DIR:$PATH"
  
  run bash "$SCRIPT_PATH" "https://github.com/owner/repo/pull/456"
  assert_success
  assert_output --partial "Copying issue #456"
}

@test "copies issue to different repository" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test Issue" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 "destowner/destrepo"
  assert_success
  assert_output --partial "from testowner/testrepo to destowner/destrepo"
}

@test "adds source reference to new issue body" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test Issue" "Original body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123
  assert_success
  # The script should add a reference to the original issue
  get_gh_args | grep -q "Copied from"
}

@test "fails when issue not found" {
  cat > "$MOCK_BIN_DIR/gh" << 'EOF'
#!/usr/bin/env bash
if [[ "$1" == "api" ]]; then
  echo '{"data":{"repository":{"issue":null}}}' 
  echo '{"data":{"repository":{"pullRequest":null}}}'
elif [[ "$1" == "repo" ]]; then
  echo '{"nameWithOwner":"testowner/testrepo"}'
fi
EOF
  chmod +x "$MOCK_BIN_DIR/gh"
  export PATH="$MOCK_BIN_DIR:$PATH"
  
  run bash "$SCRIPT_PATH" 99999
  assert_failure
  assert_output --partial "not found"
}

@test "fails when not in git repository and no URL provided" {
  cd "$TEST_TEMP_DIR"
  rm -rf .git
  
  mock_gh_fail "not a git repository"
  
  run bash "$SCRIPT_PATH" 123
  assert_failure
  assert_output --partial "Not in a git repository"
}

@test "preserves labels from source issue" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test" "Body" "bug,enhancement" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123
  assert_success
  get_gh_args | grep -q "\-l"
  get_gh_args | grep -q "bug,enhancement"
}

@test "preserves assignees from source issue" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test" "Body" "" "user1,user2" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123
  assert_success
  get_gh_args | grep -q "\-a"
}

@test "preserves milestone from source issue" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Test" "Body" "" "" "v1.0" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123
  assert_success
  get_gh_args | grep -q "\-m"
  get_gh_args | grep -q "v1.0"
}

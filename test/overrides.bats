#!/usr/bin/env bats

load test_helper

@test "overrides title when --title provided" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Original Title" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 --title "New Title"
  assert_success
  assert_output --partial "Using custom title"
  get_gh_args | grep -q "New Title"
}

@test "overrides body when --body provided" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Original Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 --body "New Body"
  assert_success
  assert_output --partial "Using custom body"
}

@test "does not add source reference when --body provided" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Original Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 --body "Custom Body"
  assert_success
  # Should NOT contain "Copied from" when custom body is provided
  if get_gh_args | grep -q "Copied from"; then
    echo "Should not add source reference with custom body"
    return 1
  fi
}

@test "overrides labels when --label provided" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "bug,wontfix" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 --label "enhancement"
  assert_success
  assert_output --partial "Using custom labels"
  get_gh_args | grep -q "enhancement"
  # Should NOT contain original labels
  if get_gh_args | grep -q "wontfix"; then
    echo "Should not include original labels when overridden"
    return 1
  fi
}

@test "combines multiple --label flags" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 -l bug -l enhancement -l urgent
  assert_success
  get_gh_args | grep -q "bug,enhancement,urgent"
}

@test "handles comma-separated labels" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 --label "bug,enhancement,urgent"
  assert_success
  get_gh_args | grep -q "bug,enhancement,urgent"
}

@test "overrides assignees when --assignee provided" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "" "originaluser" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 --assignee "@me"
  assert_success
  assert_output --partial "Using custom assignees"
  get_gh_args | grep -q "@me"
}

@test "combines multiple --assignee flags" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 -a user1 -a user2
  assert_success
  get_gh_args | grep -q "user1,user2"
}

@test "overrides milestone when --milestone provided" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "" "" "v1.0" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 --milestone "v2.0"
  assert_success
  assert_output --partial "Using custom milestone"
  get_gh_args | grep -q "v2.0"
}

@test "adds projects when --project provided" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 --project "Sprint 1"
  assert_success
  get_gh_args | grep -q "\-p"
  get_gh_args | grep -q "Sprint 1"
}

@test "adds multiple projects" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Title" "Body" "" "" "" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 -p "Sprint 1" -p "Roadmap" -p "Backlog"
  assert_success
  get_gh_args | grep -q "Sprint 1"
  get_gh_args | grep -q "Roadmap"
  get_gh_args | grep -q "Backlog"
}

@test "combines multiple overrides" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Old Title" "Old Body" "old-label" "olduser" "v0.1" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 \
    --title "New Title" \
    --body "New Body" \
    --label "new-label" \
    --assignee "@me" \
    --milestone "v2.0" \
    --project "New Project"
  
  assert_success
  assert_output --partial "Using custom title"
  assert_output --partial "Using custom body"
  assert_output --partial "Using custom labels"
  assert_output --partial "Using custom assignees"
  assert_output --partial "Using custom milestone"
}

@test "preserves original values when no overrides provided" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Original Title" "Original Body" "bug" "user1" "v1.0" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123
  assert_success
  get_gh_args | grep -q "Original Title"
  get_gh_args | grep -q "bug"
  get_gh_args | grep -q "user1"
  get_gh_args | grep -q "v1.0"
}

@test "partial overrides preserve non-overridden values" {
  mock_gh_simple
  export GH_MOCK_RESPONSE_FILE="$TEST_TEMP_DIR/response.json"
  create_mock_issue_response "Original Title" "Original Body" "bug" "user1" "v1.0" > "$GH_MOCK_RESPONSE_FILE"
  
  run bash "$SCRIPT_PATH" 123 --title "New Title"
  assert_success
  # New title
  get_gh_args | grep -q "New Title"
  # Original values preserved
  get_gh_args | grep -q "bug"
  get_gh_args | grep -q "user1"
  get_gh_args | grep -q "v1.0"
}

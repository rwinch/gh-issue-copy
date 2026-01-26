#!/usr/bin/env bash

# Test helper functions for mocking and setup

# Load bats libraries from submodules
load 'bats-support/load'
load 'bats-assert/load'

# Setup function run before each test
setup() {
  # Create a temporary directory for test isolation
  TEST_TEMP_DIR="$(mktemp -d)"
  export TEST_TEMP_DIR
  
  # Create a fake git repo for tests that need it
  GIT_REPO_DIR="$TEST_TEMP_DIR/repo"
  mkdir -p "$GIT_REPO_DIR"
  cd "$GIT_REPO_DIR"
  git init -q
  git config user.email "test@example.com"
  git config user.name "Test User"
  
  # Store the path to the actual gh-issue-copy script
  SCRIPT_PATH="$BATS_TEST_DIRNAME/../gh-issue-copy"
  export SCRIPT_PATH
  
  # Create a mock bin directory for fake commands
  MOCK_BIN_DIR="$TEST_TEMP_DIR/bin"
  mkdir -p "$MOCK_BIN_DIR"
  export MOCK_BIN_DIR
  
  # Track if gh command was called
  export GH_CALLED=0
  export GH_ARGS=""
  export GH_API_CALLED=0
  export GH_ISSUE_CALLED=0
}

# Teardown function run after each test
teardown() {
  # Clean up temporary directory
  if [[ -n "$TEST_TEMP_DIR" ]] && [[ -d "$TEST_TEMP_DIR" ]]; then
    rm -rf "$TEST_TEMP_DIR"
  fi
  
  # Return to original directory
  cd "$BATS_TEST_DIRNAME"
}

# Create a mock gh command that returns predefined data
# Usage: mock_gh_api_issue <owner> <repo> <number> <json_file>
mock_gh_api_issue() {
  local owner="$1"
  local repo="$2"
  local number="$3"
  local json_file="$4"
  
  cat > "$MOCK_BIN_DIR/gh" << 'EOF'
#!/usr/bin/env bash

# Track that gh was called
echo "1" > "$TEST_TEMP_DIR/gh_called"

# Capture arguments
echo "$@" >> "$TEST_TEMP_DIR/gh_args"

# Handle different gh commands
case "$1" in
  "api")
    if [[ "$2" == "graphql" ]]; then
      echo "$GH_API_CALLED" > "$TEST_TEMP_DIR/gh_api_called"
      # Return mock GraphQL response
      cat "$GH_MOCK_RESPONSE_FILE"
    fi
    ;;
  "repo")
    if [[ "$2" == "view" ]]; then
      # Return mock repo info - check if jq query is requested
      if [[ "$*" == *"-q .nameWithOwner"* ]]; then
        echo "testowner/testrepo"
      else
        echo '{"nameWithOwner":"testowner/testrepo"}'
      fi
    fi
    ;;
  "issue")
    if [[ "$2" == "create" ]]; then
      echo "1" > "$TEST_TEMP_DIR/gh_issue_called"
      # Return mock issue URL
      echo "$GH_MOCK_ISSUE_URL"
    elif [[ "$2" == "comment" ]]; then
      # Mock comment creation
      exit 0
    fi
    ;;
  *)
    echo "Unknown gh command: $*" >&2
    exit 1
    ;;
esac
EOF
  
  chmod +x "$MOCK_BIN_DIR/gh"
  export GH_MOCK_RESPONSE_FILE="$json_file"
  export PATH="$MOCK_BIN_DIR:$PATH"
}

# Create a simple mock gh command that just tracks calls
mock_gh_simple() {
  cat > "$MOCK_BIN_DIR/gh" << 'EOF'
#!/usr/bin/env bash
echo "1" > "$TEST_TEMP_DIR/gh_called"
echo "$@" >> "$TEST_TEMP_DIR/gh_args"

case "$1" in
  "api")
    if [[ -f "$GH_MOCK_RESPONSE_FILE" ]]; then
      cat "$GH_MOCK_RESPONSE_FILE"
    else
      echo '{"data":{"repository":{"issue":null},"pullRequest":null}}'
    fi
    ;;
  "repo")
    # Check if jq query is requested
    if [[ "$*" == *"-q .nameWithOwner"* ]]; then
      echo "testowner/testrepo"
    else
      echo '{"nameWithOwner":"testowner/testrepo"}'
    fi
    ;;
  "issue")
    if [[ "$2" == "create" ]]; then
      echo "1" > "$TEST_TEMP_DIR/gh_issue_called"
      echo "${GH_MOCK_ISSUE_URL:-https://github.com/testowner/testrepo/issues/999}"
    elif [[ "$2" == "comment" ]]; then
      exit 0
    fi
    ;;
  *)
    exit 0
    ;;
esac
EOF
  
  chmod +x "$MOCK_BIN_DIR/gh"
  export PATH="$MOCK_BIN_DIR:$PATH"
}

# Create a mock gh command that fails
mock_gh_fail() {
  local error_message="${1:-Command failed}"
  
  cat > "$MOCK_BIN_DIR/gh" << EOF
#!/usr/bin/env bash
echo "1" > "$TEST_TEMP_DIR/gh_called"
echo "$error_message" >&2
exit 1
EOF
  
  chmod +x "$MOCK_BIN_DIR/gh"
  export PATH="$MOCK_BIN_DIR:$PATH"
}

# Check if gh was called
gh_was_called() {
  [[ -f "$TEST_TEMP_DIR/gh_called" ]]
}

# Get the arguments passed to gh
get_gh_args() {
  if [[ -f "$TEST_TEMP_DIR/gh_args" ]]; then
    cat "$TEST_TEMP_DIR/gh_args"
  fi
}

# Check if gh issue create was called
gh_issue_create_was_called() {
  [[ -f "$TEST_TEMP_DIR/gh_issue_called" ]]
}

# Create a mock issue response JSON
create_mock_issue_response() {
  local title="$1"
  local body="$2"
  local labels="$3"
  local assignees="$4"
  local milestone="$5"
  
  cat << EOF
{
  "data": {
    "repository": {
      "issue": {
        "title": "$title",
        "body": "$body",
        "labels": {
          "nodes": [
            $(echo "$labels" | awk -v RS=',' '{if(NR>1)printf","; printf "{\"name\":\"%s\"}", $1}')
          ]
        },
        "assignees": {
          "nodes": [
            $(echo "$assignees" | awk -v RS=',' '{if(NR>1)printf","; printf "{\"login\":\"%s\"}", $1}')
          ]
        },
        "milestone": $(if [[ -n "$milestone" ]]; then echo "{\"title\":\"$milestone\"}"; else echo "null"; fi),
        "projectsV2": {
          "nodes": []
        }
      }
    }
  }
}
EOF
}

# Create a mock PR response JSON
create_mock_pr_response() {
  local title="$1"
  local body="$2"
  local labels="$3"
  local assignees="$4"
  local milestone="$5"
  
  cat << EOF
{
  "data": {
    "repository": {
      "pullRequest": {
        "title": "$title",
        "body": "$body",
        "labels": {
          "nodes": [
            $(echo "$labels" | awk -v RS=',' '{if(NR>1)printf","; printf "{\"name\":\"%s\"}", $1}')
          ]
        },
        "assignees": {
          "nodes": [
            $(echo "$assignees" | awk -v RS=',' '{if(NR>1)printf","; printf "{\"login\":\"%s\"}", $1}')
          ]
        },
        "milestone": $(if [[ -n "$milestone" ]]; then echo "{\"title\":\"$milestone\"}"; else echo "null"; fi),
        "projectsV2": {
          "nodes": []
        }
      }
    }
  }
}
EOF
}

# Create an empty response (issue not found)
create_mock_empty_response() {
  cat << EOF
{
  "data": {
    "repository": {
      "issue": null
    }
  }
}
EOF
}

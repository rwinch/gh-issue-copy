# gh-issue-copy

A GitHub CLI extension to copy issues or pull requests (as issues) within the same repository or across different repositories.

## Features

✨ **Copy issues and pull requests with all their metadata:**
- Title and description
- Labels
- Assignees
- Milestones
- Automatic source reference added to the new issue
- Optional comment added to the original issue when copying across repositories
- Pull requests are copied as issues (not as pull requests)

## Installation

```bash
gh extension install rwinch/gh-issue-copy
```

Or install from a local directory:

```bash
cd gh-issue-copy
gh extension install .
```

## Usage

### Basic Syntax

```bash
gh issue-copy <source-issue> [destination-repo] [options]
```

### Arguments

- `source-issue` - Issue or pull request number, or full GitHub URL
- `destination-repo` - (Optional) Target repository in `OWNER/REPO` format. If not provided, copies within the current repository.

### Options

Override values from the source issue with custom values:

- `-t, --title <string>` - Override the title
- `-b, --body <string>` - Override the body (source reference will not be added)
- `-l, --label <name>` - Override labels (can be comma-separated or use multiple times)
- `-a, --assignee <login>` - Override assignees (can be comma-separated or use multiple times)
- `-m, --milestone <name>` - Override the milestone
- `-p, --project <title>` - Add to project(s) (can be used multiple times)
- `-h, --help` - Show help message

**Note:** When override options are provided, they completely replace the values from the source issue.

### Examples

#### Copy within the same repository

```bash
# Copy issue #123 within the current repository
gh issue-copy 123
```

This creates a duplicate of issue #123 in the same repository with all labels, assignees, and milestone preserved.

#### Copy to a different repository

```bash
# Copy issue #123 to another repository
gh issue-copy 123 owner/repo

# Copy pull request #456 as an issue to another repository
gh issue-copy 456 owner/repo
```

This copies issue or pull request from the current repository to `owner/repo`.

#### Using issue URLs

```bash
# Copy using a full GitHub issue URL
gh issue-copy https://github.com/cli/cli/issues/123

# Copy using a pull request URL
gh issue-copy https://github.com/cli/cli/pull/456

# Copy to a different repository using URL
gh issue-copy https://github.com/cli/cli/issues/123 myorg/myrepo

# Copy a pull request to a different repository as an issue
gh issue-copy https://github.com/cli/cli/pull/456 myorg/myrepo
```

#### Using override options

```bash
# Copy with a custom title
gh issue-copy 123 --title "Updated: Bug in authentication flow"

# Copy with custom labels
gh issue-copy 123 --label "bug,urgent"
# or using multiple flags
gh issue-copy 123 -l bug -l urgent

# Copy and assign to yourself
gh issue-copy 123 --assignee "@me"

# Copy with custom body (no source reference will be added)
gh issue-copy 123 -b "This is a completely new description"

# Copy to another repo and add to projects
gh issue-copy 123 owner/repo -p "Sprint 1" -p "Roadmap"

# Copy with multiple overrides
gh issue-copy https://github.com/cli/cli/issues/123 myorg/myrepo \
  --title "New Title" \
  --label "enhancement" \
  --assignee "octocat" \
  --milestone "v2.0"
```

### Help

```bash
gh issue-copy --help
```

## How It Works

1. **Fetches** the source issue or pull request details using the GitHub GraphQL API
2. **Extracts** all metadata (title, body, labels, assignees, milestone)
3. **Creates** a new issue in the destination repository with the same metadata
4. **Adds** a reference to the original issue/PR in the new issue's description
5. **Comments** on the original issue (when copying across repositories) to link to the new copy

Note: If a number is provided and not found as an issue, the tool will automatically try to fetch it as a pull request.

## Requirements

- GitHub CLI (`gh`) version 2.0.0 or later
- Authenticated GitHub account (`gh auth login`)
- Write access to the destination repository
- Labels and milestones must exist in the destination repository (if they're used)

### Required GitHub CLI Token Scopes

The extension requires certain OAuth scopes to function properly:

- **`repo`** (default) - Required for reading and creating issues
- **`read:project`** - Required for reading project information from the source issue

To ensure you have the necessary scopes, run:

```bash
# Add read:project scope for reading project data
gh auth refresh -s 'read:project'
```

If you plan to use the `--project` flag to add issues to projects, you'll also need:

```bash
# Add project scope for adding issues to projects
gh auth refresh -s 'project'
```

You can verify your current scopes with:

```bash
gh auth status
```

## Permissions

The extension requires:
- Read access to the source repository/issue
- Write access (issues permission) to the destination repository
- `read:project` scope if the source issue has project associations
- `project` scope if using the `--project` flag to add issues to projects

See [Required GitHub CLI Token Scopes](#required-github-cli-token-scopes) for details on configuring authentication.

## Notes

- If labels or milestones don't exist in the destination repository, the issue will still be created but without those fields
- Comments and reactions are not copied (only the original issue/PR description)
- The new issue will include a reference to the source issue/PR at the bottom (unless `--body` is used)
- When copying across repositories, a comment is added to the original issue linking to the copy
- Override options (`--title`, `--body`, `--label`, `--assignee`, `--milestone`, `--project`) replace values from the source issue entirely
- Projects can only be added via the `--project` flag (they are not automatically copied from the source issue)
- Pull requests are always copied as issues, not as pull requests
- If a number is not found as an issue, the tool will automatically try to fetch it as a pull request

## Troubleshooting

### "Not in a git repository"

Make sure you're in a git repository when using issue numbers without specifying the source repository, or use full GitHub URLs instead.

### "Failed to create issue"

Check that:
1. You have write access to the destination repository
2. Labels exist in the destination repository
3. Milestones exist in the destination repository
4. You're properly authenticated (`gh auth status`)

### Permission errors

Run `gh auth refresh -s repo` to ensure you have the necessary repository permissions.

If you encounter errors related to projects, ensure you have the required project scopes:

```bash
# For reading projects from source issues
gh auth refresh -s 'read:project'

# For adding issues to projects (when using --project flag)
gh auth refresh -s 'project'
```

## Examples of Use Cases

### Migrating issues between repositories

When splitting a monorepo or moving features between projects:

```bash
gh issue-copy 42 neworg/newrepo
```

### Converting pull requests to issues

When a PR needs to be tracked as an issue (e.g., for better project management):

```bash
# Copy pull request #789 as an issue
gh issue-copy 789

# Or using a PR URL
gh issue-copy https://github.com/owner/repo/pull/789
```

### Creating templates

Copy a well-structured issue as a template:

```bash
gh issue-copy 100  # Creates a duplicate in the same repo
```

### Cross-repository task tracking

When the same work needs to be tracked in multiple repositories:

```bash
gh issue-copy 50 team-a/frontend
gh issue-copy 50 team-b/backend
```

## Development

### Testing

This project uses [bats-core](https://github.com/bats-core/bats-core) for automated testing.

**Setup (one-time):**
```bash
# Initialize bats submodules
git submodule update --init --recursive
# or
make init
```

**Run tests:**
```bash
./run-tests.sh
# or
make test
```

For detailed testing documentation, see [TESTING.md](TESTING.md).

### Test Coverage

- ✅ Argument parsing and validation
- ✅ Issue and pull request copying
- ✅ Override options (--title, --label, etc.)
- ✅ Error handling and edge cases
- ✅ Cross-repository copying
- ✅ Metadata preservation

### Continuous Integration

Tests run automatically on GitHub Actions for every push and pull request on both Ubuntu and macOS.

## Contributing

Contributions are welcome! Feel free to open issues or submit pull requests.

When contributing:
1. Initialize submodules: `make init`
2. Write tests for new features
3. Run `./run-tests.sh` to ensure all tests pass
4. Follow the existing code style
5. Update documentation as needed

## License

MIT License - see LICENSE file for details

## Author

Created by Rob Winch ([@rwinch](https://github.com/rwinch))

## Related

- [GitHub CLI](https://cli.github.com/)
- [Creating GitHub CLI extensions](https://docs.github.com/en/github-cli/github-cli/creating-github-cli-extensions)

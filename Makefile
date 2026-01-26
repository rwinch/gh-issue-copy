.PHONY: help test smoke-test init clean

help:
	@echo "gh-issue-copy - Makefile"
	@echo ""
	@echo "Available targets:"
	@echo "  make test          - Run full test suite with bats"
	@echo "  make smoke-test    - Run quick smoke tests"
	@echo "  make init          - Initialize git submodules"
	@echo "  make clean         - Clean up test artifacts"
	@echo "  make help          - Show this help message"

test:
	@echo "Running full test suite..."
	@./run-tests.sh

smoke-test:
	@echo "Running smoke tests..."
	@./smoke-test.sh

init:
	@echo "Initializing git submodules..."
	@git submodule update --init --recursive
	@echo "✓ Submodules initialized successfully"

clean:
	@echo "Cleaning up test artifacts..."
	@find test/fixtures -name "*.json" -type f -delete 2>/dev/null || true
	@find . -name "*.tmp" -type f -delete 2>/dev/null || true
	@find . -name "*.bak" -type f -delete 2>/dev/null || true
	@echo "✓ Clean complete"

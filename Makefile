.PHONY: local validate diagram

# The Skills CLI only refreshes the copy for the tools it detects, so the other
# copy can be stale. Use the most recently installed one.
ARCHIFY ?= $(shell ls -t $(HOME)/.claude/skills/archify/bin/archify.mjs $(HOME)/.agents/skills/archify/bin/archify.mjs 2>/dev/null | head -1)

# Run all checks for the Albino plugin.
local: validate

# Validate the Albino plugin and enforce AGENTS.md sync rules.
validate:
	claude plugin validate plugins/albino

# Render docs/architecture.json with archify and export docs/architecture.png for the README.
diagram:
	node $(ARCHIFY) finalize architecture docs/architecture.json .archify/architecture.html --repo-root . --quality showcase
	node scripts/export-diagram-png.mjs .archify/architecture.html docs/architecture.png

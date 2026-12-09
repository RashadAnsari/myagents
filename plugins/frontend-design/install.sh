#!/usr/bin/env bash
# Installs or updates Anthropic's frontend-design skill from
# https://github.com/anthropics/skills with the Skills CLI for every tool. Its
# README documents only the Claude Code plugin marketplace, which leaves Cursor
# and Codex out, so the Skills CLI installs it for all three the same way.
# Run by the root install.sh.
set -euo pipefail
# shellcheck source=../../scripts/install-lib.sh
source "$MYAGENTS_DIR/scripts/install-lib.sh"

skills_cli_skill https://github.com/anthropics/skills frontend-design

finish

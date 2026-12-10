#!/usr/bin/env bash
# Installs or updates blader's humanizer skill from
# https://github.com/blader/humanizer with the Skills CLI for every tool. Its
# README documents the Skills CLI for Codex and other agents, Cursor included,
# and as the Claude Code fallback, so one method covers all three. Run by the
# root install.sh.
set -euo pipefail
# shellcheck source=../../scripts/install-lib.sh
source "$MYAGENTS_DIR/scripts/install-lib.sh"

skills_cli_skill https://github.com/blader/humanizer humanizer

finish

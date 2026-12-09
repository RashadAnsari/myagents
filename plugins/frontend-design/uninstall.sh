#!/usr/bin/env bash
# Removes the frontend-design skill. Run by the root uninstall.sh.
set -euo pipefail
# shellcheck source=../../scripts/install-lib.sh
source "$MYAGENTS_DIR/scripts/install-lib.sh"

skills_cli_skill_remove frontend-design

finish

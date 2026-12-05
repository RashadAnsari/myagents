#!/usr/bin/env bash
# Installs or updates Google Chrome's third-party Modern Web Guidance skills
# (https://github.com/GoogleChrome/modern-web-guidance) with the Skills CLI, one
# of the install methods its README documents:
#   npx skills add GoogleChrome/modern-web-guidance
# Its own `install` wizard is interactive, so it cannot run unattended. Run by
# the root install.sh.
set -euo pipefail
# shellcheck source=../../scripts/install-lib.sh
source "$MYAGENTS_DIR/scripts/install-lib.sh"

skills_cli_repo https://github.com/GoogleChrome/modern-web-guidance

finish

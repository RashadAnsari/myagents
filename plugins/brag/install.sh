#!/usr/bin/env bash
# Installs or updates the third-party /brag and /brag-slim skills
# (https://github.com/latent-spaces/brag) with the Skills CLI, as its README
# documents for any agent: npx skills add https://github.com/latent-spaces/brag
# Its Claude Code and Codex marketplaces are not used, since Codex also reads the
# Skills CLI folder and would load both skills twice. Run by the root install.sh.
set -euo pipefail
# shellcheck source=../../scripts/install-lib.sh
source "$MYAGENTS_DIR/scripts/install-lib.sh"

skills_cli_repo https://github.com/latent-spaces/brag

finish

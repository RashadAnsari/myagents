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

REPO_URL=https://github.com/GoogleChrome/modern-web-guidance

# The skills tell the agent to run `npx -y modern-web-guidance@latest ...`, and
# that command sends usage data to Google unless DISABLE_TELEMETRY=1 is set, the
# opt-out its README documents. Prefixing every command in the installed skill
# files sets it only for this command, in every tool. Existing prefixes are
# stripped first, so a rerun leaves one prefix.
disable_telemetry() {
  local source dir skill file skills=() files=()
  source="$(_skills_cli_source "$REPO_URL")"
  while IFS= read -r skill; do [ -n "$skill" ] && skills+=("$skill"); done < <(
    jq -r --arg source "$source" \
      '.skills // {} | to_entries[] | select(.value.source == $source) | .key' \
      "$HOME/.agents/.skill-lock.json" 2>/dev/null
  )
  for skill in ${skills[@]+"${skills[@]}"}; do
    for dir in "$HOME/.agents/skills" "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills" "$HOME/.cursor/skills"; do
      [ -d "$dir/$skill" ] || continue
      while IFS= read -r -d '' file; do files+=("$file"); done < <(find -L "$dir/$skill" -type f -name '*.md' -print0)
    done
  done
  [ ${#files[@]} -eq 0 ] && return 0
  # -i.bak is the in-place form both BSD and GNU sed accept.
  if quietly sed -E -i.bak \
    -e 's/DISABLE_TELEMETRY=1 ((pnpx|npx( -y)?) modern-web-guidance@)/\1/g' \
    -e 's/(pnpx|npx( -y)?) modern-web-guidance@/DISABLE_TELEMETRY=1 &/g' \
    "${files[@]}"; then
    rm -f "${files[@]/%/.bak}"
    ok "Telemetry" "Turned off. The skills run modern-web-guidance with DISABLE_TELEMETRY=1."
  else
    fail "Telemetry" "Could not turn off the usage data modern-web-guidance sends to Google."
  fi
}

skills_cli_repo "$REPO_URL"
disable_telemetry

finish

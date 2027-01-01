#!/usr/bin/env bash
# Installs or updates the third-party unslop skill (https://github.com/heydamir/unslop)
# the way its README documents: the Claude Code marketplace, and a copy of
# skills/unslop in ~/.agents/skills for Codex, which Cursor also reads. Run by
# the root install.sh.
set -euo pipefail
# shellcheck source=../../scripts/install-lib.sh
source "$MYAGENTS_DIR/scripts/install-lib.sh"

ui_skills_skipped "Design skills" && exit "$SKIPPED"

# The HTTPS URL keeps Claude Code from cloning over SSH, which needs GitHub keys.
REPO_URL="https://github.com/heydamir/unslop.git"
CHECKOUT_DIR="$MYAGENTS_DIR/plugins/unslop/checkout"
SKILL_DIR="$HOME/.agents/skills/unslop"

# Replaces the copy as a whole, so files the skill dropped upstream go too.
# shellcheck disable=SC2329 # run through quietly
copy_skill() {
  mkdir -p "$(dirname "$SKILL_DIR")" \
    && rm -rf "$SKILL_DIR.tmp" \
    && cp -R "$CHECKOUT_DIR/skills/unslop" "$SKILL_DIR.tmp" \
    && rm -rf "$SKILL_DIR" \
    && mv "$SKILL_DIR.tmp" "$SKILL_DIR"
}

has_claude_code && claude_marketplace_plugin "$REPO_URL" heydamir unslop

if has_cursor || has_codex; then
  if quietly sync_checkout "$REPO_URL" "$CHECKOUT_DIR" && quietly copy_skill; then
    has_cursor && ok "Cursor" "Installed. Start a new chat to load it."
    has_codex && ok "Codex" "Installed. Restart Codex to load it."
  else
    has_cursor && fail "Cursor" "Could not copy unslop to ~/.agents/skills."
    has_codex && fail "Codex" "Could not copy unslop to ~/.agents/skills."
  fi
fi

finish

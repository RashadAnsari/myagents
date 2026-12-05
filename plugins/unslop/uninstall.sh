#!/usr/bin/env bash
# Removes the third-party unslop skill. Run by the root uninstall.sh.
set -euo pipefail
# shellcheck source=../../scripts/install-lib.sh
source "$MYAGENTS_DIR/scripts/install-lib.sh"

CHECKOUT_DIR="$MYAGENTS_DIR/plugins/unslop/checkout"
SKILL_DIR="$HOME/.agents/skills/unslop"

has_claude_code && claude_marketplace_plugin_remove heydamir unslop

# The copy is removed only while it matches the checkout it came from, so a
# copy the user changed or put there themselves is left alone.
report() { has_cursor && "$1" "Cursor" "$2"; has_codex && "$1" "Codex" "$2"; return 0; }
if [ ! -e "$SKILL_DIR" ]; then
  report ok "Already removed."
elif [ -d "$CHECKOUT_DIR/skills/unslop" ] && diff -rq "$CHECKOUT_DIR/skills/unslop" "$SKILL_DIR" &>/dev/null; then
  rm -rf "$SKILL_DIR"
  has_cursor && ok "Cursor" "Removed. Start a new chat to unload it."
  has_codex && ok "Codex" "Removed. Restart Codex to unload it."
else
  report note "Left ~/.agents/skills/unslop in place, since it differs from the copy myagents installed. Delete it yourself if you no longer want it."
fi

rm -rf "$CHECKOUT_DIR"

finish

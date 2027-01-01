#!/usr/bin/env bash
# Installs or updates every plugin in myagents. Safe to rerun at any time.
set -euo pipefail

REPO_URL="${MYAGENTS_REPO_URL:-https://github.com/sedhossein/myagents}"
export MYAGENTS_DIR="$HOME/.myagents"
export MYAGENTS_MARKETPLACE="myagents"

os="$(uname -s)"
if [[ "$os" != "Darwin" && "$os" != "Linux" ]]; then
  echo "✗ myagents supports macOS and Linux only."
  exit 1
fi

# On macOS, git and python3 come with the Xcode Command Line Tools.
if ! command -v git &>/dev/null; then
  echo "✗ git is not installed. Install it with your package manager (macOS: xcode-select --install)."
  exit 1
fi

# The folder is owned by the installer, so it is reset to the latest commit
# rather than pulled: local edits never block an update. Untracked files are
# kept. This also works when the folder exists but is not a clone yet.
mkdir -p "$MYAGENTS_DIR"
before="$(git -C "$MYAGENTS_DIR" rev-parse --short HEAD 2>/dev/null || true)"
if ! { git -C "$MYAGENTS_DIR" init --quiet \
  && { git -C "$MYAGENTS_DIR" remote set-url origin "$REPO_URL" 2>/dev/null \
    || git -C "$MYAGENTS_DIR" remote add origin "$REPO_URL"; } \
  && git -C "$MYAGENTS_DIR" fetch --quiet origin HEAD \
  && git -C "$MYAGENTS_DIR" reset --quiet --hard FETCH_HEAD; }; then
  echo "✗ Could not download myagents from $REPO_URL. Check your connection and try again."
  exit 1
fi
after="$(git -C "$MYAGENTS_DIR" rev-parse --short HEAD)"

# shellcheck source=scripts/install-lib.sh
source "$MYAGENTS_DIR/scripts/install-lib.sh"

section "myagents"
if [ -z "$before" ]; then
  ok "Download" "Saved to ~/.myagents (version $after)."
elif [ "$before" = "$after" ]; then
  ok "Update" "Already on the latest version ($after)."
else
  ok "Update" "Updated from $before to $after."
fi

# Remembers the apps and plugins chosen for this machine, so a plain rerun keeps them.
save_choice MYAGENTS_AGENTS agents
save_choice MYAGENTS_SKIP_PLUGINS skip-plugins
for agent in ${MYAGENTS_AGENTS//,/ }; do
  case "$agent" in
    claude | cursor | codex | copilot | opencode) ;;
    *)
      rm -f "$MYAGENTS_DIR/.choice-agents"
      fail "Apps" "Unknown app '$agent' in MYAGENTS_AGENTS. Use claude, cursor, codex, copilot, or opencode."
      finish
      ;;
  esac
done

# On macOS, installs with Homebrew each command in requirements.list that is not
# already on PATH, and Homebrew itself only when something is missing. On Linux
# nothing is installed: plugins that need a missing command are skipped.
find_missing() {
  missing=()
  while read -r command formula _; do
    case "$command" in "" | \#*) continue ;; esac
    command -v "$command" &>/dev/null || missing+=("$formula")
  done <"$MYAGENTS_DIR/requirements.list"
}

find_missing
if [ "$os" = "Darwin" ] && [ ${#missing[@]} -gt 0 ]; then
  # Putting Homebrew on PATH can reveal tools it already installed.
  ensure_homebrew || true
  find_missing
fi

# A shim (mise, asdf) passes `command -v` but cannot run without a version set.
ensure_node_works || { finish; exit 1; }

formulas="$(printf '%s, ' ${missing[@]+"${missing[@]}"})"
formulas="${formulas%, }"
if [ ${#missing[@]} -eq 0 ]; then
  ok "Requirements" "All installed."
elif [ "$os" = "Linux" ]; then
  note "Requirements" "Not installed: $formulas. Plugins that need them are skipped."
elif ! command -v brew &>/dev/null; then
  fail "Requirements" "Could not install $formulas, because Homebrew is not available."
elif quietly brew install "${missing[@]}"; then
  ok "Requirements" "Installed $formulas with Homebrew."
else
  fail "Requirements" "Could not install $formulas. Plugins that need them may fail below."
fi

found=()
has_claude_code && found+=("Claude Code")
has_cursor && found+=("Cursor")
has_codex && found+=("Codex")
has_copilot_cli && found+=("Copilot CLI")
has_copilot_jetbrains && found+=("Copilot for JetBrains")
has_opencode && found+=("OpenCode")
if [ ${#found[@]} -eq 0 ]; then
  note "Apps" "No supported app found. Install Claude Code, Cursor, Codex, or GitHub Copilot, then rerun."
else
  joined="$(printf '%s, ' "${found[@]}")"
  ok "Apps" "Found ${joined%, }."
fi

installed=()
failed=()
skipped=()
for script in "$MYAGENTS_DIR"/plugins/*/install.sh; do
  [ -f "$script" ] || continue
  name="$(basename "$(dirname "$script")")"
  section "$name"
  if listed "$name" "$MYAGENTS_SKIP_PLUGINS"; then
    note "$name" "Skipped: listed in MYAGENTS_SKIP_PLUGINS."
    skipped+=("$name")
    continue
  fi
  # stdin is /dev/null so that a plugin command cannot consume the rest of this script when it is piped in with curl.
  status=0
  bash "$script" </dev/null || status=$?
  case "$status" in
    0) installed+=("$name") ;;
    "$SKIPPED") skipped+=("$name") ;;
    *) failed+=("$name") ;;
  esac
done

section "Summary"
for name in ${installed[@]+"${installed[@]}"}; do
  ok "$name" "Ready."
done
for name in ${skipped[@]+"${skipped[@]}"}; do
  note "$name" "Skipped."
done
for name in ${failed[@]+"${failed[@]}"}; do
  fail "$name" "Some steps failed. See the details above, fix them, and rerun."
done
printf '\nRerun this command at any time to update.\n\n'

finish

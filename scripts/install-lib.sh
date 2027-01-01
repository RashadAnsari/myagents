#!/usr/bin/env bash
# Shared helpers for install.sh, uninstall.sh, and the plugins/<name>/ scripts of
# the same names. Source it, do not run it. Every helper is safe to run again:
# an install rerun updates instead of duplicating anything, and an uninstall
# rerun reports "Already removed." instead of failing.

MYAGENTS_DIR="${MYAGENTS_DIR:-$HOME/.myagents}"
MYAGENTS_MARKETPLACE="${MYAGENTS_MARKETPLACE:-myagents}"

if [ -t 1 ]; then
  _bold=$'\033[1m' _dim=$'\033[2m' _green=$'\033[32m' _red=$'\033[31m' _yellow=$'\033[33m' _reset=$'\033[0m'
else
  _bold="" _dim="" _green="" _red="" _yellow="" _reset=""
fi

_failed=0
# Exit status of a plugin script that installed nothing because something is missing.
SKIPPED=3
_output=""

# Output. Every line is "<icon> <label> <message>" with the label in a fixed
# column, so all plugins print the same shape.

section() { printf '\n%s%s%s\n' "$_bold" "$1" "$_reset"; }
ok() { printf '  %s✓%s %-20s %s\n' "$_green" "$_reset" "$1" "$2"; }
note() { printf '  %s!%s %-20s %s\n' "$_yellow" "$_reset" "$1" "$2"; }

# Prints the failure and the tail of the last quietly-run command's output.
fail() {
  printf '  %s✗%s %-20s %s\n' "$_red" "$_reset" "$1" "$2"
  if [ -n "$_output" ]; then
    printf '%s\n' "$_output" | tail -n 5 | sed "s/^/      ${_dim}/;s/\$/${_reset}/"
    _output=""
  fi
  _failed=1
}

# Runs a command with its output hidden. On success the output is left in
# quiet_output for the caller; on failure it is kept for fail.
quiet_output=""
quietly() {
  if quiet_output="$("$@" 2>&1)"; then
    _output=""
    return 0
  fi
  _output="$quiet_output"
  return 1
}

# Exits with status 1 if any step failed. Call it last in a plugin script.
finish() { exit "$_failed"; }

# Platform detection. Claude Code counts as present without the CLI on PATH,
# since the VS Code extension and the desktop app ship their own copy.

# listed <item> <comma or space separated list>
listed() { [[ " ${2//,/ } " == *" $1 "* ]]; }

# True when the app is not ruled out by MYAGENTS_AGENTS. Empty means every app.
wanted() { [ -z "${MYAGENTS_AGENTS:-}" ] || listed "$1" "$MYAGENTS_AGENTS"; }

# Saves an environment choice in ~/.myagents, or loads the saved one when the
# variable is unset. Setting it to an empty string clears the choice.
save_choice() {
  local var="$1" file="$MYAGENTS_DIR/.choice-$2"
  if [ -n "${!var+set}" ]; then
    echo "${!var}" >"$file"
  else
    printf -v "$var" '%s' "$(cat "$file" 2>/dev/null)"
  fi
  export "${var?}"
}

has_claude_code() { wanted claude && { command -v claude &>/dev/null || [ -d "$HOME/.claude" ]; }; }
has_cursor() { wanted cursor && [ -d "$HOME/.cursor" ]; }
has_codex() { wanted codex && command -v codex &>/dev/null; }
has_copilot_cli() { wanted copilot && { command -v copilot &>/dev/null || [ -d "${COPILOT_HOME:-$HOME/.copilot}" ]; }; }

# Copilot's JetBrains plugin keeps its MCP servers and global instructions in
# one user-level folder, which an absolute XDG_CONFIG_HOME moves (without the
# intellij folder). The plugin creates it on sign-in, so it also marks it as installed.
copilot_jetbrains_dir() {
  case "${XDG_CONFIG_HOME:-}" in
    /*) echo "$XDG_CONFIG_HOME/github-copilot" ;;
    *) echo "$HOME/.config/github-copilot/intellij" ;;
  esac
}
has_copilot_jetbrains() { wanted copilot && [ -d "$(copilot_jetbrains_dir)" ]; }
has_copilot() { has_copilot_cli || has_copilot_jetbrains; }

install_hint() {
  if [ "$(uname -s)" = "Darwin" ]; then
    echo "Install it with: brew install $1"
  else
    echo "Install $1, then rerun."
  fi
}

# Skips the plugin script with an install hint when a required tool is missing.
need() {
  if ! command -v "$1" &>/dev/null; then
    note "Requirements" "Skipped: $1 is not installed. $(install_hint "${2:-$1}")"
    exit "$SKIPPED"
  fi
}

# Brings a shallow checkout to the latest commit of the repo's default branch,
# cloning it on the first run. Same steps as the root install.sh uses for
# ~/.myagents: local edits are discarded so a rerun never fails on them.
sync_checkout() {
  local url="$1" dir="$2"
  mkdir -p "$dir" \
    && git -C "$dir" init --quiet \
    && { git -C "$dir" remote set-url origin "$url" 2>/dev/null \
      || git -C "$dir" remote add origin "$url"; } \
    && git -C "$dir" fetch --quiet --depth 1 origin HEAD \
    && git -C "$dir" reset --quiet --hard FETCH_HEAD
}

# Points a symlink at a directory. -n replaces an existing link to a directory
# instead of creating a second link inside it.
link_dir() {
  mkdir -p "$(dirname "$2")" && ln -sfn "$1" "$2"
}

# Installs or updates a plugin from a Claude Code marketplace hosted in a git repo.
claude_marketplace_plugin() {
  local url="$1" marketplace="$2" plugin="$3" id="$3@$2"
  if ! command -v claude &>/dev/null; then
    note "Claude Code" "The claude command is not on your PATH. In Claude Code, run: /plugin marketplace add $url, then /plugin install $id"
    return 0
  fi
  if quietly claude plugin marketplace add "$url" \
    && quietly claude plugin marketplace update "$marketplace" \
    && quietly claude plugin install "$id" --scope user \
    && quietly claude plugin update "$id" --scope user; then
    ok "Claude Code" "Installed. Restart open sessions to load it."
  else
    fail "Claude Code" "Could not install $plugin."
  fi
}

# Installs or updates a plugin from a Codex marketplace hosted in a git repo.
codex_marketplace_plugin() {
  local url="$1" marketplace="$2" plugin="$3" id="$3@$2"
  if quietly codex plugin marketplace add "$url" \
    && quietly codex plugin marketplace upgrade "$marketplace" \
    && quietly codex plugin add "$id"; then
    ok "Codex" "Installed. Restart Codex, then run /hooks once to trust its hooks."
  else
    fail "Codex" "Could not install $plugin."
  fi
}

# Checks whether a JSON array on stdin has an object whose <key> equals <value>.
_json_list_has() {
  python3 -c 'import json, sys; k, v = sys.argv[1:3]; sys.exit(0 if any(x.get(k) == v for x in json.load(sys.stdin)) else 1)' "$1" "$2"
}

# Removes a plugin and its marketplace from Claude Code. Each removal runs only
# when Claude Code still lists the item, since removing a missing one fails.
claude_marketplace_plugin_remove() {
  local marketplace="$1" plugin="$2" id="$2@$1" removed=false
  if ! command -v claude &>/dev/null; then
    note "Claude Code" "The claude command is not on your PATH. In Claude Code, run: /plugin uninstall $id, then /plugin marketplace remove $marketplace"
    return 0
  fi
  if claude plugin list --json 2>/dev/null | _json_list_has id "$id"; then
    quietly claude plugin uninstall "$id" --scope user || { fail "Claude Code" "Could not remove $plugin."; return 0; }
    removed=true
  fi
  if claude plugin marketplace list --json 2>/dev/null | _json_list_has name "$marketplace"; then
    quietly claude plugin marketplace remove "$marketplace" || { fail "Claude Code" "Could not remove the $marketplace marketplace."; return 0; }
    removed=true
  fi
  if [ "$removed" = true ]; then
    ok "Claude Code" "Removed. Restart open sessions to unload it."
  else
    ok "Claude Code" "Already removed."
  fi
}

codex_has_marketplace() {
  codex plugin marketplace list 2>/dev/null | awk -v m="$1" '$1 == m { found = 1 } END { exit !found }'
}

# Removes a plugin and its marketplace from Codex. Removing a plugin that is not
# installed succeeds, but removing a missing marketplace fails, so it is checked.
codex_marketplace_plugin_remove() {
  local marketplace="$1" plugin="$2" id="$2@$1"
  if ! codex_has_marketplace "$marketplace"; then
    ok "Codex" "Already removed."
  elif quietly codex plugin remove "$id" && quietly codex plugin marketplace remove "$marketplace"; then
    ok "Codex" "Removed. Restart Codex to unload it."
  else
    fail "Codex" "Could not remove $plugin."
  fi
}

# Skills CLI (https://skills.sh) agent ids for the detected tools, with the label
# and reload hint each status line uses.
_skills_cli_agents() {
  has_claude_code && echo "claude-code|Claude Code|Restart open sessions"
  has_cursor && echo "cursor|Cursor|Start a new chat"
  has_opencode && echo "opencode|OpenCode|Restart OpenCode"
  has_codex && echo "codex|Codex|Restart Codex"
  # Copilot CLI and the JetBrains plugin both read skills from ~/.agents/skills.
  { has_copilot_cli || has_copilot_jetbrains; } && echo "github-copilot|Copilot|Restart Copilot"
  return 0
}

# Prints one status line per detected tool: "<verb>." alone, or followed by
# "<hint> to <action> it." when an action is given.
_skills_cli_report() {
  local verb="$1" action="${2:-}" id label hint
  while IFS='|' read -r id label hint; do
    [ -z "$id" ] && continue
    if [ -n "$action" ]; then
      ok "$label" "$verb. $hint to $action it."
    else
      ok "$label" "$verb."
    fi
  done < <(_skills_cli_agents)
}

# Explains how to fix node when it is missing or is a version-manager shim with
# no version selected (command -v succeeds for those, but running them fails).
node_fix_hint() {
  if command -v node &>/dev/null; then
    if command -v mise &>/dev/null; then
      echo "node is on PATH but does not run (mise has no version set). Fix it with: mise use -g node@lts."
    else
      echo "node is on PATH but does not run. Check your version manager (asdf, nvm, ...) has a node version selected."
    fi
  else
    install_hint node
  fi
}

node_works() { node --version &>/dev/null && npx --version &>/dev/null; }

# Succeeds when node is absent or runs. When node is on PATH but cannot run and
# mise is available, selects the latest LTS globally; otherwise fails with a hint.
ensure_node_works() {
  command -v node &>/dev/null && ! node_works || return 0
  if command -v mise &>/dev/null && quietly mise use -g node@lts && node_works; then
    note "Requirements" "node had no version set in mise, so node@lts is now your global default."
  else
    fail "Requirements" "$(node_fix_hint) Then rerun this command."
    return 1
  fi
}

# npx_latest <package> <command> [args]. Some of the CLIs crash on Node older than
# 22. There, npx fetches Node 22 for this command only, leaving the user's Node as it is.
npx_latest() {
  local package="$1@latest" command="$2" run
  shift 2
  run=("$package")
  if node -e 'process.exit(parseInt(process.versions.node) < 22 ? 0 : 1)' 2>/dev/null; then
    run=(--package=node@22 "--package=$package" -- "$command")
  fi
  npx -y "${run[@]}" "$@"
}

_skills_cli() {
  DISABLE_TELEMETRY=1 DO_NOT_TRACK=1 npx_latest skills skills "$@"
}

# Runs `skills add` for every detected tool, reporting failure under <name>.
_skills_cli_add() {
  local name="$1" agents=()
  shift
  while IFS='|' read -r id _; do [ -n "$id" ] && agents+=("$id"); done < <(_skills_cli_agents)
  [ ${#agents[@]} -eq 0 ] && return 0
  if ! npx --version &>/dev/null; then
    fail "Requirements" "npx does not run, so $name was skipped. $(node_fix_hint)"
  elif quietly _skills_cli add "$@" --global --agent "${agents[@]}" -y; then
    _skills_cli_report "Installed" "load"
  else
    fail "Skills" "Could not install $name."
  fi
}

# Runs `skills remove` for the given skills, reporting failure under <name>.
_skills_cli_remove() {
  local name="$1"
  shift
  if ! npx --version &>/dev/null; then
    fail "Requirements" "npx does not run, so $name could not be removed. $(node_fix_hint)"
  elif quietly _skills_cli remove "$@" --global -y; then
    has_copilot && unlink_skills "$(copilot_skills_dir)" "$@"
    _skills_cli_report "Removed" "unload"
  else
    fail "Skills" "Could not remove $name."
  fi
}

# Installs or updates a skill with the Skills CLI for every detected tool. The
# CLI writes ~/.agents/skills (Cursor, Codex) only when one of them is detected,
# and ~/.claude/skills only when Claude Code is. Extra arguments are passed to
# `skills add`, for flags a skill's own install command uses, such as --copy.
# Rerunning reinstalls the latest version. Install telemetry is turned off.
skills_cli_skill() {
  local url="$1" skill="$2"
  shift 2
  _skills_cli_add "$skill" "$url" --skill "$skill" "$@"
  _skills_cli_link "$url"
}

# Removes a skill the Skills CLI installed, from every tool.
skills_cli_skill_remove() {
  local skill="$1"
  # -L also catches a Claude Code link whose target is already gone.
  if [ ! -e "$HOME/.agents/skills/$skill" ] && [ ! -e "$HOME/.claude/skills/$skill" ] \
    && [ ! -L "$HOME/.claude/skills/$skill" ]; then
    has_copilot && unlink_skills "$(copilot_skills_dir)" "$skill"
    _skills_cli_report "Already removed"
  else
    _skills_cli_remove "$skill" "$skill"
  fi
}

# Installs or updates every skill in a GitHub repository with the Skills CLI,
# the same way as skills_cli_skill. Skills the repository adds later come in on
# the next run.
skills_cli_repo() {
  local url="$1"
  shift
  _skills_cli_add "$(_skills_cli_source "$url")" "$url" --skill '*' "$@"
  _skills_cli_link "$url"
}

# Removes every skill the Skills CLI installed from a GitHub repository. The
# CLI's lock file records each skill's source, so skills from other
# repositories are left alone.
skills_cli_repo_remove() {
  local source skills=()
  source="$(_skills_cli_source "$1")"
  while IFS= read -r skill; do [ -n "$skill" ] && skills+=("$skill"); done < <(
    jq -r --arg source "$source" \
      '.skills // {} | to_entries[] | select(.value.source == $source) | .key' \
      "$HOME/.agents/.skill-lock.json" 2>/dev/null
  )
  if [ ${#skills[@]} -eq 0 ]; then
    _skills_cli_report "Already removed"
  else
    _skills_cli_remove "$source" "${skills[@]}"
  fi
}

# Links the skills the Skills CLI installed from a repository into the folder
# Copilot reads. The lock file records each skill's source.
_skills_cli_link() {
  has_copilot || return 0
  local source name names=()
  source="$(_skills_cli_source "$1")"
  while IFS= read -r name; do [ -n "$name" ] && names+=("$HOME/.agents/skills/$name"); done < <(
    jq -r --arg source "$source" \
      '.skills // {} | to_entries[] | select(.value.source == $source) | .key' \
      "$HOME/.agents/.skill-lock.json" 2>/dev/null
  )
  [ ${#names[@]} -eq 0 ] && return 0
  quietly link_skills "$(copilot_skills_dir)" "${names[@]}" \
    || fail "Copilot" "Could not link the skills into $(copilot_skills_dir)."
}

# Turns a GitHub URL into the owner/repo form the Skills CLI records as source.
_skills_cli_source() {
  local source="${1#https://github.com/}"
  source="${source%/}"
  echo "${source%.git}"
}

_homebrew_bin() {
  local bin
  for bin in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    [ -x "$bin" ] && echo "$bin" && return 0
  done
  return 1
}

# Makes brew available, installing Homebrew first when it is missing (its
# installer may ask for your password). Also adds Homebrew to PATH for new
# shells, as its installer asks you to, so the apps find what it installs.
ensure_homebrew() {
  command -v brew &>/dev/null && return 0
  local bin profile line
  if ! bin="$(_homebrew_bin)"; then
    note "Homebrew" "Installing Homebrew to install the missing tools. It may ask for your password."
    if ! /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" </dev/tty \
      || ! bin="$(_homebrew_bin)"; then
      fail "Homebrew" "Could not install Homebrew. Install it from https://brew.sh, then rerun."
      return 1
    fi
    ok "Homebrew" "Installed."
  fi
  eval "$("$bin" shellenv)"

  profile="$HOME/.zprofile"
  [ "$(basename "${SHELL:-zsh}")" = "bash" ] && profile="$HOME/.bash_profile"
  line="eval \"\$($bin shellenv)\""
  if ! grep -qF "$line" "$profile" 2>/dev/null; then
    printf '\n%s\n' "$line" >>"$profile"
    ok "Homebrew" "Added to PATH in ~/${profile##*/}."
  fi
}

# Helpers for hosts that read skills, instructions, and MCP servers from folders:
# Copilot, and the Cursor agent when it runs outside the Cursor app.
# shellcheck source=install-lib-hosts.sh
source "$(dirname "${BASH_SOURCE[0]}")/install-lib-hosts.sh"

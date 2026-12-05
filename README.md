# myagents

[![Build](https://github.com/RashadAnsari/myagents/actions/workflows/build.yml/badge.svg)](https://github.com/RashadAnsari/myagents/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Platforms](https://img.shields.io/badge/works%20with-Claude%20Code%20%7C%20Cursor%20%7C%20Codex-555)

**One command to give every AI coding agent you use the same memory, reviewers, and working rules.**

Coding agents start every session from zero. They forget what your team decided last week, skip the conventions in `AGENTS.md`, guess at library versions, and review code in one generic pass. myagents fixes that across Claude Code, Cursor, and Codex at once:

- **Memory that persists.** Agents look up project decisions and your preferences before they start, and save new ones when they finish. Memory follows the repository across clones and machines.
- **14 specialist reviewers.** Security, performance, architecture, tests, accessibility, database, dead code, and more. Run all of them in parallel, pick one, or point them at a GitHub pull request.
- **Rules that stay on.** Research before guessing, the simplest change that works, no filler in answers. Hooks load them at the start of every session and repeat them on every prompt, so they hold up in long conversations.
- **One install, three tools.** The installer finds the tools you have and sets up each one the way that tool expects. Rerun it to update.

---

## Quick start

On macOS, run this. It installs any missing tools it needs with Homebrew, and installs Homebrew first if you don't have it:

```bash
curl -fsSL https://raw.githubusercontent.com/RashadAnsari/myagents/master/install.sh | bash
```

```
myagents
  ✓ Download             Saved to ~/.myagents (version 65f708b).
  ✓ Requirements         All installed.
  ✓ Apps                 Found Claude Code, Cursor, Codex.

albino
  ✓ Claude Code          Installed. Restart open sessions to load it.
  ✓ Cursor               Installed. Run 'Developer: Reload Window' to load it.
  ✓ Codex                Installed. Restart Codex, then run /hooks once to trust its hooks.

...

Summary
  ✓ agent-memory         Ready.
  ✓ albino               Ready.
  ...
```

Then try it in any project:

```
/reviewcrew                       # every reviewer in parallel, report in REVIEW_REPORT.md
/audit security src/api           # one reviewer, one folder
/pr-review https://github.com/org/repo/pull/42
/remember we deploy from the release branch, never from master
```

To update, run the same install command again.

---

## Architecture

![myagents architecture](docs/architecture.png)

The diagram is generated with [archify](docs/third-party-plugins.md#archify) from [docs/architecture.json](docs/architecture.json). Run `make diagram` to render and export it again.

---

## Contents

- [Architecture](#architecture)
- [Plugins](#plugins)
- [Installing, updating, and uninstalling](#installing-updating-and-uninstalling)
- [Contributing](#contributing)
- [License](#license)

---

## Plugins

### agent-memory

[agent-memory](https://github.com/RashadAnsari/agent-memory) gives agents memory that persists across sessions. They look up project decisions and your preferences before they start, and save new ones when they finish, telling you each one in the chat. Project memory follows the repository across clones and machines; user memory applies to every project. It adds `/remember`, `/forget`, and `/enrich`, which mines recent pull requests for decisions and conventions. The albino reviewers and `/reviewcrew`, `/audit`, and `/pr-review` read from it before they review.

Memory is stored in `~/.agent-memory/memory.sqlite`, and uninstalling keeps it.

### albino

The main plugin: review agents, workflow skills such as `/reviewcrew`, `/pr-review`, and `/commit-pr`, always-on knowledge skills, session hooks, and rules. See the [albino README](plugins/albino/README.md) for the full list and how each piece works on Claude Code, Cursor, and Codex.

### Third-party plugins

myagents also installs nine plugins and skills from other authors: archify (architecture diagrams), brag (launch videos), context7 (current library docs), emil-skills (animation and interface polish), modern-web-guidance (modern browser APIs), ponytail (shortest working solution), security-audit (multi-agent security audit), ui-ux-pro-max (design database), and unslop (fixing AI-looking UI). See [docs/third-party-plugins.md](docs/third-party-plugins.md) for what each one does and what it needs.

Every plugin works in Claude Code, Cursor, and Codex. In Codex, plugins with hooks (agent-memory, albino, ponytail) start working after you run `/hooks` once to trust them.

---

## Installing, updating, and uninstalling

**Installing.** Run the command from [Quick start](#quick-start). The installer downloads this repository to `~/.myagents`, installs any missing tools from [`requirements.list`](requirements.list) with Homebrew (installing Homebrew first if needed, which may ask for your password), then sets up every plugin in each of Claude Code, Cursor, and Codex that it finds. Tools you already have are left alone. `git` and `python3` come with the Xcode Command Line Tools (`xcode-select --install`).

Each line of the output says what to do next, such as restarting a tool, signing in to Context7, or running `/hooks` once in Codex to trust the hooks.

**Updating.** Run the install command again. Every step is safe to repeat: a rerun updates what is there and never duplicates settings, hooks, or links. `~/.myagents` belongs to the installer, so a rerun resets it to the latest version and discards local edits to tracked files.

**Uninstalling.** This undoes every install step on every tool, including settings, hooks, and MCP servers, then deletes `~/.myagents`. Your own settings, hooks, skills, agents, and rules are left alone, including the text in `~/.codex/AGENTS.md` outside the albino block, and so is your memory in `~/.agent-memory`. Homebrew and the tools from `requirements.list` stay installed, since other software may use them; remove them with `brew uninstall` if you no longer need them.

```bash
curl -fsSL https://raw.githubusercontent.com/RashadAnsari/myagents/master/uninstall.sh | bash
```

Rerunning the uninstaller is safe: steps with nothing left to undo report "Already removed." If a step fails, `~/.myagents` is kept so you can fix the problem and rerun.

---

## Contributing

Repository rules for contributors and agents, including how to add a plugin, are in [`AGENTS.md`](AGENTS.md). Run `make local` before opening a pull request.

---

## License

[MIT](LICENSE) © Rashad Ansari

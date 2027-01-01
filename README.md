# myagents

[![Build](https://github.com/sedhossein/myagents/actions/workflows/build.yml/badge.svg)](https://github.com/sedhossein/myagents/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Platforms](https://img.shields.io/badge/works%20with-Claude%20Code%20%7C%20Cursor%20%7C%20Codex%20%7C%20Copilot%20%7C%20OpenCode-555)

**One command sets up Claude Code, Cursor, and Codex the same way.**

Each coding agent keeps its plugins, skills, hooks, MCP servers, and rules in its own place and its own format. Set up one by hand and the others fall behind. Use two at once and they work by different rules.

myagents is one installer for all three. It finds the agents on your Mac or Linux machine, installs the same set of plugins into each one the way that agent expects, and keeps them in step every time you run it again.

```bash
curl -fsSL https://raw.githubusercontent.com/sedhossein/myagents/master/install.sh | bash
```

## What you get

- **The same setup in every agent.** Skills, rules, hooks, and MCP servers land in Claude Code, Cursor, and Codex together, so switching tools changes nothing about how your agent works.
- **Memory that carries over.** Agents look up project decisions and your preferences before they start, and save new ones when they finish. Memory follows the repository across clones and machines.
- **Rules that stay on.** Research before guessing, the simplest change that works, answers without filler. Hooks load them at the start of every session and repeat them on every prompt, so they hold up in long conversations.
- **Plugins picked for you.** Current library docs, design and animation skills, security audits, architecture diagrams, and more, each installed the way its author documents.
- **Safe to rerun, clean to remove.** Every step can run any number of times. The uninstaller undoes every step on every agent and leaves your own settings alone.

---

## Contents

- [Quick start](#quick-start)
- [What gets installed](#what-gets-installed)
- [How it fits together](#how-it-fits-together)
- [Installing, updating, and uninstalling](#installing-updating-and-uninstalling)
- [Contributing](#contributing)
- [License](#license)

---

## Quick start

On macOS or Linux, run the install command. On macOS it installs any missing tools it needs with Homebrew, and installs Homebrew first if you don't have it. On Linux it installs no system tools and skips the plugins whose tools are missing:

```bash
curl -fsSL https://raw.githubusercontent.com/sedhossein/myagents/master/install.sh | bash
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

Each line tells you the one thing to do next. To update, run the same command again.

### Choosing apps and plugins

By default every app found gets every plugin. To limit that, set these on the install command:

```bash
curl -fsSL https://raw.githubusercontent.com/sedhossein/myagents/master/install.sh | MYAGENTS_AGENTS=claude,copilot MYAGENTS_SKIP_PLUGINS=graphify,rtk bash
```

- `MYAGENTS_AGENTS`: any of `claude`, `cursor`, `codex`, `copilot`, `opencode`.
- `MYAGENTS_SKIP_PLUGINS`: folder names under [`plugins/`](plugins).

The choice is saved in `~/.myagents`, so later runs keep it. Set a variable to an empty string to clear it. Leaving an app or plugin out does not remove what an earlier run installed; the uninstaller does.

---

## What gets installed

### albino

The plugin built in this repository. It holds the working rules and the hooks that keep them loaded, the always-on `dev-conventions` skill, and everyday workflows such as `/commit` and `/commit-pr`, with code review on demand. See the [albino README](plugins/albino/README.md) for every piece and how it works on each agent.

### Third-party plugins

myagents also installs plugins and skills from ten other repositories. See [docs/third-party-plugins.md](docs/third-party-plugins.md) for the list, what each one does, and what it needs.

Every plugin works in Claude Code, Cursor, and Codex, and the installer also sets up GitHub Copilot and OpenCode when they are installed (see [Copilot and OpenCode](docs/third-party-plugins.md#copilot-and-opencode)). Design skills and Context7 are optional: design skills install only with `MYAGENTS_UI_SKILLS=1`, and Context7 only when you are signed in. In Codex, plugins with hooks (agent-memory, albino, ponytail) start working after you run `/hooks` once to trust them.

---

## How it fits together

![myagents architecture](docs/architecture.png)

The diagram is generated with [archify](docs/third-party-plugins.md#archify) from [docs/architecture.json](docs/architecture.json). Run `make diagram` to render and export it again.

---

## Installing, updating, and uninstalling

**Installing.** The installer downloads this repository to `~/.myagents`, on macOS installs any missing tools from [`requirements.list`](requirements.list) with Homebrew (installing Homebrew first if needed, which may ask for your password), then sets up every plugin in each of Claude Code, Cursor, and Codex that it finds. Tools you already have are left alone. `git` and `python3` come with the Xcode Command Line Tools (`xcode-select --install`).

Each line of the output says what to do next, such as restarting a tool, signing in to Context7, or running `/hooks` once in Codex to trust the hooks.

**Updating.** Run the install command again. Every step is safe to repeat: a rerun updates what is there and never duplicates settings, hooks, or links. `~/.myagents` belongs to the installer, so a rerun resets it to the latest version and discards local edits to tracked files.

**Uninstalling.** This undoes every install step on every tool, including settings, hooks, and MCP servers, then deletes `~/.myagents`. Your own settings, hooks, skills, agents, and rules are left alone, including the text in `~/.codex/AGENTS.md` outside the albino block, and so is your memory in `~/.agent-memory`. Homebrew and the tools from `requirements.list` stay installed, since other software may use them; remove them with `brew uninstall` if you no longer need them.

```bash
curl -fsSL https://raw.githubusercontent.com/sedhossein/myagents/master/uninstall.sh | bash
```

Rerunning the uninstaller is safe: steps with nothing left to undo report "Already removed." If a step fails, `~/.myagents` is kept so you can fix the problem and rerun.

---

## Contributing

Repository rules for contributors and agents, including how to add a plugin, are in [`AGENTS.md`](AGENTS.md). Run `make local` before opening a pull request.

---

## License

[MIT](LICENSE) © Rashad Ansari. Forked from [RashadAnsari/myagents](https://github.com/RashadAnsari/myagents) and maintained by [sedhossein](https://github.com/sedhossein).

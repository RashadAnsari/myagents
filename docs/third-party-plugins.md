# Third-party plugins

myagents installs these plugins and skills from other repositories alongside its own. Each is installed the way its own README documents, and updated every time you rerun the installer. See the [README](../README.md) for installing and uninstalling.

- [agent-memory](#agent-memory)
- [archify](#archify)
- [context7](#context7)
- [emil-skills](#emil-skills)
- [graphify](#graphify)
- [humanizer](#humanizer)
- [modern-web-guidance](#modern-web-guidance)
- [ponytail](#ponytail)
- [rtk](#rtk)
- [security-audit](#security-audit)
- [ui-ux-pro-max](#ui-ux-pro-max)
- [unslop](#unslop)
- [Platform support](#platform-support)

---

### agent-memory

[agent-memory](https://github.com/RashadAnsari/agent-memory) gives agents memory that persists across sessions. They look up project decisions and your preferences before they start, and save new ones when they finish, telling you each one in the chat. Project memory follows the repository across clones and machines; user memory applies to every project. It adds `/remember`, `/forget`, and `/enrich`, which mines recent pull requests for decisions and conventions.

Memory is stored in `~/.agent-memory/memory.sqlite`, and uninstalling keeps it.

### archify

[Archify](https://github.com/tt-a1i/archify) by tt-a1i turns a description, a repository, or pasted Mermaid into an interactive architecture, workflow, sequence, data-flow, or state diagram. The result is one self-contained HTML file with dark and light themes, node details, and path tracing, which you can open in any browser or send to someone, and export as PNG, SVG, or video. Ask for a diagram ("map this repository's runtime architecture", "show the checkout flow") and it activates on its own; for a repository, it can link each node to the source files behind it.

When it delivers a diagram it may check for a newer release to show a reminder, and never updates itself; set `ARCHIFY_UPDATE_CHECK_DISABLED=1` to turn that check off.

### context7

[Context7](https://github.com/upstash/context7) by Upstash gives agents current, version-specific documentation for libraries and frameworks, pulled from their source repositories, so they stop guessing at APIs that changed after their training data. It pairs with albino's `dev-conventions` skill, which tells agents to check the docs before answering; Context7 is where they read them. Ask a library question and it resolves the library, then fetches the relevant docs.

Context7 is optional. The installer adds it only when you are signed in to Context7: run `npx ctx7 login` (or set `CONTEXT7_API_KEY`) and rerun the installer. Without a login it prints "Skipped" and changes nothing, and a setup you already have is left as it is. Once installed, sign in once per tool, so no API key is stored on disk: run `/mcp` in Claude Code, sign in when Cursor asks, or run `codex mcp login context7`.

### emil-skills

[Emil Kowalski's skills](https://github.com/emilkowalski/skills) teach agents the small interface details they tend to get wrong: the right easing and duration for an animation, a soft shadow instead of a hard border, motion that does not drop frames. They draw on his work at Vercel and Linear. The set covers building, reviewing, and auditing animations (`animate`, `animate-expo`, `review-animations`, `improve-animations`, `find-animation-opportunities`, `animation-performance`, `animation-vocabulary`), general design (`emil-design-eng`, `apple-design`, `mobile-native`, `break-ui`, `prototype`, `pick-ui-library`), Swift (`write-swift`), and his Sonner toast library (`ask-sonner`).

### humanizer

[Humanizer](https://github.com/blader/humanizer) by blader rewrites AI-sounding text so it reads like a person wrote it, without changing what it says. It is built on Wikipedia's "Signs of AI writing" guide and checks for 26 patterns, such as "not X but Y" lines, one-line closers, and filler run-ups. Run `/humanizer` with the text (`$humanizer` in Codex), or ask the agent to humanize it. albino's `/pr-review` loads it for every comment it writes.

The installer adds it with the Skills CLI for all three tools, the route its README gives for Codex and other agents.

The design skills are optional and off by default, so a rerun never turns them back on. Run the installer with `MYAGENTS_UI_SKILLS=1` to install them. This covers emil-skills, ui-ux-pro-max, and unslop.

### graphify

[graphify](https://github.com/Graphify-Labs/graphify) by Graphify Labs turns a project's code, docs, and configs into a knowledge graph an agent can query instead of grepping files: `graphify query`, `path`, `explain`, and `affected`. Code is parsed locally with no model, so a code-only graph is free and needs no API key.

The installer installs the `graphify` command with `uv` when it is missing, runs `graphify install` for each tool it finds, and adds a short rule: the agent uses the graph only when you ask for it or for a deep dive across many files, never for small tasks. It also adds `graphify-out/` to your global git ignore, so a graph is never committed by accident.

Each project has its own graph in its own `graphify-out/` folder, and nothing is built until you ask. In a project, run `/graphify .` once (Codex: `$graphify .`), or `graphify extract . --code-only` for a code-only graph. `graphify hook install` rebuilds it on every commit. The uninstaller keeps the `graphify` command and every `graphify-out/` folder.

### modern-web-guidance

[Modern Web Guidance](https://github.com/GoogleChrome/modern-web-guidance) by the Google Chrome team, with Microsoft Edge, Mozilla Firefox, and MDN, steers agents away from legacy web patterns and toward current browser APIs, with browser support data from Baseline and lightweight fallbacks. When a task touches the web platform, the agent searches and fetches the matching guide through the `modern-web-guidance` command, which runs locally with `npx`. It ships two skills: `modern-web-guidance` for HTML, CSS, and JavaScript, and `chrome-extensions` for Manifest V3 extensions.

The command sends anonymous usage data to Google, such as the search queries the agent writes, unless `DISABLE_TELEMETRY=1` is set. The installer adds `DISABLE_TELEMETRY=1` to every command in the installed skills, so no usage data is sent and your shell profile stays unchanged.

### ponytail

[ponytail](https://github.com/DietrichGebert/ponytail) by Dietrich Gebert pushes agents toward the shortest solution that works: YAGNI, standard library first, no abstractions nobody asked for. Claude Code, Codex, and Cursor load it through hooks. Copilot CLI and the Copilot agent in JetBrains AI chat load it through a hook file in `~/.copilot/hooks`, and the Copilot plugin for JetBrains IDEs, which has no hooks, gets the ruleset as a block in its global instructions.

### rtk

[rtk](https://github.com/rtk-ai/rtk) is a command-line proxy that condenses the output of commands such as `git`, `ls`, `grep`, test runners, and `docker` before it reaches the model, which saves tokens. The installer installs it with Homebrew when it is missing, then runs `rtk init` for each tool it finds: a hook that rewrites shell commands, plus a short note telling the agent the output is condensed. Run `rtk gain` to see what it saved, and `rtk bypass <cmd>` when you need a command's raw output.

### security-audit

[security-audit](https://github.com/cloudflare/security-audit-skill) by Cloudflare is the skill that seeded Cloudflare's vulnerability discovery harness. Ask for a security audit and it runs isolated agents through reconnaissance, coverage-led hunting, and validation, where a fresh agent tries to disprove every finding, then writes a report with confirmed findings and open leads. Reports default to `~/security-audit-skill/<repo-name>/`. It complements albino's `security-reviewer`, which gives a quicker single-pass review.

Building or running the audited code needs an OS-level sandbox; without one, the skill reports those leads as unconfirmed instead of executing the target.

### ui-ux-pro-max

[UI UX Pro Max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) by nextlevelbuilder gives agents a searchable local design database: 79 styles, 192 product palettes, 74 font pairings, 119 UX guidelines, 25 chart types, and guidance for 22 stacks, from React and SwiftUI to Flutter and Tailwind. It activates on its own when you build, review, or fix an interface, and can generate a design system for your product.

Optional, like the other design skills: it installs only with `MYAGENTS_UI_SKILLS=1`.

It ships seven skills: `ui-ux-pro-max`, `design`, `design-system`, `ui-styling` (shadcn/ui and Tailwind), `brand`, `banner-design`, and `slides`.

### unslop

[unslop](https://github.com/heydamir/unslop) by Damir Sokolovsky turns AI-looking interfaces into designed ones. It first lists the signs of "slop" (purple gradients, glows, emoji labels, shouty copy, uneven spacing), proposes a direction taken from your product, then fixes the screen pass by pass: spacing, color, icons, copy, type, layout, details, visuals, and motion. Run `/unslop this dashboard` (`$unslop` in Codex) or give it a live URL. Where ui-ux-pro-max and emil-skills help build an interface, unslop is for cleaning up one that already exists.

Optional, like the other design skills: it installs only with `MYAGENTS_UI_SKILLS=1`.

It can also render a short video of the screen changing. That needs Playwright in the project (`npm install -D playwright`, then `npx playwright install chromium`) and FFmpeg, which the installer adds from `requirements.list`.

---

## Platform support

| | Claude Code | Cursor | Codex |
|---|:---:|:---:|:---:|
| agent-memory | ✓ | ✓ | ✓ after `/hooks` |
| archify | ✓ | ✓ | ✓ |
| context7 | ✓ | ✓ | ✓ |
| emil-skills | ✓ | ✓ | ✓ |
| humanizer | ✓ | ✓ | ✓ |
| modern-web-guidance | ✓ | ✓ | ✓ |
| graphify | ✓ | ✓ | ✓ |
| ponytail | ✓ | ✓ | ✓ after `/hooks` |
| rtk | ✓ | ✓ | ✓ |
| security-audit | ✓ | ✓ | ✓ |
| ui-ux-pro-max | ✓ | ✓ | ✓ |
| unslop | ✓ | ✓ | ✓ |

### Copilot and OpenCode

Beyond these three, the installer also sets up GitHub Copilot (Copilot CLI, the Copilot plugin for JetBrains IDEs, and the Copilot agent in JetBrains AI chat) and OpenCode, when they are installed.

- **agent-memory, albino, and ponytail** install into Copilot CLI as plugins, which the JetBrains tools load too. Their skills are also linked into `~/.copilot/skills`, and their rules are written as a marked block in the Copilot instructions files.
- **OpenCode** gets albino's, agent-memory's, and ponytail's skills linked into `~/.config/opencode/skills`, albino's reviewer agents generated as subagents, the agent-memory MCP server in `opencode.jsonc`, the rules in `~/.config/opencode/AGENTS.md`, and rtk's plugin.
- **The Cursor agent in JetBrains AI chat** does not load Cursor plugins, so albino's and agent-memory's skills and agents are copied into `~/.cursor`.
- **rtk and graphify** install for all of them. The plugins that install with the Skills CLI (archify, humanizer, modern-web-guidance, and the design skills) reach Copilot and OpenCode through it.

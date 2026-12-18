# AGENTS.md for the planned project

Write this file at the planned project's root and fill every `<...>`. `<grade>` is the quality bar the product's users hold it to, such as "enterprise" for a product on a company's security boundary or "release" for a developer tool. Drop a section that does not apply to the idea (for example tenancy for a single-user tool), and add the project's own non-negotiables from the intake. `CLAUDE.md` holds only `@AGENTS.md`. Keep `AGENTS.md` to rules and links, with the detail in `docs/`: Codex stops reading project instructions once their combined size reaches 32 KiB by default (`project_doc_max_bytes`), and Claude Code loads an imported file in full, with its docs advising under 200 lines per instruction file for adherence.

## Contents

- Template
- Keep these in step

## Template

```markdown
# Working on <Project>

[Overview](README.md) · [The plan](docs/README.md) · [Architecture](docs/architecture.md) · [Dependencies](docs/dependencies.md)

Read this before touching anything. This file is how to work here; `docs/` is what <Project> is and how each part is built, one phase per document, indexed by `docs/README.md`.

<One paragraph: what the product is. One sentence in bold: the property every other requirement is subordinate to.>

## The one rule

**Never state a fact about a protocol, client, library or service without a primary source read now.** Not from memory, not from a blog post, not from an earlier version of the same page. When the source cannot be found, the design takes the conservative branch and says so in one sentence; it does not invent the missing behaviour.

## Everything here is public

<For a public repository.> No credentials, tokens, internal hostnames, personal paths or real organization names; use `example.com` and `<user>`. No scratch files, logs, review notes or tool output in a commit. <When there is a reference product: never name it or its company anywhere, including commit messages and branch names; the word list that checks this lives in a CI secret.> History is rewritten only on a pull request branch you own.

## Every change is <grade> grade

Before changing anything, think it through end to end:

- **Security and tenancy:** who can reach it, what it trusts, how it fails closed, whose data it touches.
- **Audit and compliance:** its audit actions, retention, export and erasure.
- **Failure and scale:** timeouts, retries, crashes, a second replica, a large dataset, an upgrade from the previous version.
- **Compatibility:** the API, configuration, CLI, database and file formats installs depend on.
- **Operations:** metrics, logs, traces, alerts, health checks and the runbook.
- **People:** accessibility, translation and the message a user reads when it fails.
- **Everything it touches:** tests, docs, skills and the owner documents.

Then make the simplest change that holds all of it.

## Non-negotiables

<Numbered, from the intake and the architecture. Typical ones: fail closed; nothing allowed by default; credentials never leave the component that owns them; every change is audited with a verified actor; tenants isolated in every query; <the only required services>; no telemetry; no cloud provider dependency.>

## Libraries and dependencies

`docs/dependencies.md` is the only place that chooses a library or tool, with its version and how it is used. Other documents and code refer to it. Each choice is the most widely used, best supported option for its concern. Adding or changing a dependency changes that file first, with a license that allows the project's use read from the license file, a primary source for the version, and why the standard library is not enough. Ask the maintainer before adding a dependency the plan does not list. The deployment choice the user confirms authorizes the tools it needs, under these same rules.

## <Architecture seams>

<The boundaries agents must keep, from architecture.md: ports and adapters, modules, registries, what may import what, and the check that enforces it.>

## Layout

<A tree of what exists. Keep it to what exists.>

## Writing the plan

- Purely technical. No customers, market, pricing, marketing, estimates, effort, staffing, dates or schedules. Versions carry the date they were checked.
- Every problem is solved in the design and written as a guarantee, and every question is answered from research.
- Every phase is test driven and keeps its structure: header table, goal, deliverables, design, testing, agent skills, steps, acceptance tests, guarantees.
- Every step is one pull request with its tests written first; it leaves the build green and needs nothing from a later step.
- Working product first: nothing is tested, packaged, signed, dashboarded or documented before it exists.
- Phases exist only in `docs/`. No code, test path, skill or identifier names a phase.
- The plan is temporary: the last phase moves every lasting fact to its owner and deletes the phase documents.
- One fact, one owner. Others link to it. A changed decision updates its owner and removes every copy.
- Describe the system, not its history. No "was", "previously", "now", "yet", "until", "next". No counts that drift. Plain short sentences, no em dashes.

## Writing code

- Tests first for every step and every security property.
- Every test earns its place: it proves one behaviour a user, an operator or an attacker depends on, and fails when that behaviour breaks.
- Build the lasting solution. No workaround, stopgap or shortcut, and no comment calling code temporary.
- Never write security-critical code yourself: cryptography, tokens and signatures, OAuth, OpenID and SAML flows, password and key storage, TLS, randomness, CSRF and package signature checks come from the libraries `docs/architecture.md` names.
- Reuse a famous library before writing code, for every concern a very widely used, maintained library solves. A little-known library never replaces a few lines of clear code.
- Use the latest stable version, read from the registry or release page.
- Every table and query follows the data conventions of `docs/architecture.md`.
- Comments are short or absent: why, in one or two lines.
- Every file kind has a linter in `make lint`. A suppression names the rule and the reason.
- Measure before believing: a performance claim is a benchmark or load test result.

## Keeping the docs true

A pull request that changes what the code does updates the docs, comments, help text and skills that describe it. The phase document follows the code: a step built differently rewrites its phase document and every phase that relies on it, citing the primary source when a protocol, client or library forced it. Docs say what is true, never a diary.

## Agent tooling

Every agent asset works for every coding agent the maintainer uses (for example Claude Code and Codex): instructions, skills, subagents, hooks and MCP configuration. `AGENTS.md` holds the instructions; `CLAUDE.md` imports it. Skills have one source folder and `make skills` writes the copy each tool reads; `make verify` fails when a copy is stale. A task agents repeat is written once as a skill, in the pull request that first does it. <Interface work uses the `modern-web-guidance`, `ui-ux-pro-max`, `apple-design` and `unslop` skills, and `docs/design-system.md` owns the look. Every diagram is made and changed with the `archify` skill from its source in `docs/diagrams/src/`. External skills are pinned in `docs/dependencies.md`.>

## Keep these in step

| When you change | Also update |
| --- | --- |
| A library, tool or version | `docs/dependencies.md` only |
| A cross-cutting decision | `docs/architecture.md`, and every phase that depends on it |
| A phase's scope, dependencies, steps or acceptance tests | Its header table, the roadmap and traceability tables in `docs/README.md`, the roadmap diagram |
| A component, port or data flow | `docs/architecture.md` and its diagram source, then regenerate the HTML |
| A table, column or query | Its DDL in the phase document, with the index each query uses |
| <each owner catalog> | <its owner document> |
| A capability users see | The capability table in `README.md` |
| A new kind of file | Its linter in `make lint` |
| A Make target | `make help`, and the workflow step that calls it |

## Before you call anything done

`make verify` runs everything the build workflow runs. Every CI command is a Make target; a workflow step sets up a toolchain and runs one. Every workflow, job and step has a `name`; each job gets only the permissions it needs; actions are pinned by commit SHA. Never finish on a broken link, a failing check, or a diagram whose HTML no longer matches its source.

## Git

The main branch is `<branch>`. Pull requests only, one commit each, Conventional Commit titles, commit messages that explain why. Commit or push only when the maintainer asks.

## Talking to the maintainer

Start with the answer. Say what changed and where. Say what was verified and how, in one line. Never present a guess as a finding. When the maintainer asks why, answer and stop.
```

## Keep these in step

The "Keep these in step" table lists every pair of files that drift silently. Add a row whenever the plan introduces an owner document, a generated file or a catalog that code must mirror.

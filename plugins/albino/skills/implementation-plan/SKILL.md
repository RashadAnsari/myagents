---
name: implementation-plan
disable-model-invocation: true
argument-hint: '<idea, PRD path or URL>'
description: 'Turns an idea or a PRD into a complete, researched, test-driven, phase-by-phase technical implementation plan: a docs/ folder with one document per phase, owner documents for architecture and dependencies, an AGENTS.md for the agents that will build it, diagrams, and a review loop that verifies every line against primary sources until nothing is left to decide. Use when the user asks to "make an implementation plan", "plan this project phase by phase", or "turn this PRD into a phased plan".'
---

# Implementation Plan

Turn an idea into a plan that engineers and coding agents can build step by step. The first version is final: every capability is designed, every question is answered from research, every risk is solved in the design, and every phase builds on earlier ones so nothing is tested, deployed or documented before it exists. The user may change the plan later because they change their mind, never because the plan left something open. The product it builds is production ready, enterprise ready as far as its users need, scalable, fast, efficient and fully tested, as "The finished product" in [completeness.md](completeness.md) defines.

One decision waits for the user by design: where and how the product runs in production. Providers, accounts and prices are the user's and change over time, so the last phase researches the options and their costs when it is implemented, goes through them with the user, and builds what the user chooses.

The subject is: $ARGUMENTS

If the line above still shows a placeholder instead of a subject, take the idea, PRD path or URL from the user's message. If there is none, ask for it and stop.

Work until every item of the definition of done holds. The intake questions are the only pause; do not stop for confirmation between steps.

The working folder is a folder outside the repository for notes, cached sources and agent briefs: the session scratchpad when the tool provides one, otherwise a temporary folder. Nothing in it is committed.

Supporting files, read each when its step starts:

- [completeness.md](completeness.md): the project profile, which parts of the plan apply, how to decide without the user, which questions to ask, and the definition of done.
- [phase-template.md](phase-template.md): the docs index and the phase document template.
- [project-rules.md](project-rules.md): the AGENTS.md written into the planned project.
- [architecture-rules.md](architecture-rules.md): what the architecture and dependency documents must decide, and how libraries are chosen.
- [review-loop.md](review-loop.md): the review agents, their brief, the sweeps and the coordinator's duties.

## Standing rules

These hold for every step and every file written.

- **Primary sources only.** Every fact about a protocol, client, library, version, limit, config path, header or service is read now from its specification, its vendor's documentation or source, its package registry or its release page. Use Context7 for library docs, and web fetch or search for specs and vendor docs. Never state a fact from memory. When no source can be found, the design takes the conservative branch and says so in one sentence.
- **The agent decides.** Every technical choice, trade-off and risk is researched and settled by the agent, following "Deciding without the user" in [completeness.md](completeness.md). The plan has no open question, risk section, TBD, option list or task handed to the user. The only exception is the production deployment decision of the last phase, which the plan designs as a session with the user at implementation.
- **Ask only what is the user's.** Questions follow "Questions for the user" in [completeness.md](completeness.md): one round at intake, each with a recommended default. Silence means the default.
- **Purely technical.** No customers, interviews, market, pricing, marketing, launch publicity, estimates, effort, staffing, dates or schedules. Versions carry the date they were checked. Nothing else is dated. Running costs are read and shown to the user only when the deployment phase is implemented, never written into the plan.
- **Never name the reference product.** When the goal is parity with an existing product, describe each capability by what it does, never by the product's or its company's name, anywhere: docs, code, tests, commit messages, branch names.
- **Public by default.** No credentials, internal hostnames, personal paths or real organization names. Examples use `example.com`, `<user>` and invented names. No scratch files, logs or tool output in the repository.
- **Current state only.** Describe the system as it will be, never its history: no "was", "previously", "now", "yet", "until", "next", "no longer", "new", ticket keys or changelogs. No counts that drift ("the five clients"). No em dashes. Plain, short sentences.
- **One fact, one owner.** Each kind of decision lives in one document and the others link to it.
- **Only what applies.** Each element of the plan is written when the project profile calls for it, and left out with a one-line scope decision when it does not. No empty sections or placeholders.
- **Commit and push only when the user asks.**

## Step 1: Intake

Read the PRD or idea in full, and any repository or notes it points to. Draft the project profile of [completeness.md](completeness.md) from it. Then ask, in one round, only the questions that list allows and the PRD does not answer, each with a recommended default:

1. Languages and frameworks they prefer, or none.
2. Public open source or private, and the license.
3. Whether the goal is parity with a reference product, and its name (to research it, never to write it).
4. Repository owner and name, and the contact for security and conduct reports.
5. Domain names for the docs site and the project website, if any.
6. Deployment constraints: hosted or self-hosted, the only services an install may require, whether a cloud provider dependency or telemetry is allowed.
7. Which capabilities make the core and which extend it. Every one is built before the first stable release, the extensions after the core.

Skip a question the PRD already answers, and read the repository's git remote before asking for its owner. Wait for the answers; take the recommended default for any question left unanswered. Never invent an owner, contact, account or domain: a name the CI knows, such as the repository's own path, is read from the CI environment at build time, and a badge or link with no known destination is left out. The agent names the default branch and the build workflow itself. Record the answers and the defaults taken in `coordinator.md` in the working folder. They become the project's non-negotiables in step 4.

The PRD is input. Every requirement in it lands in the plan's goals, capability traceability and phases, so the repository keeps no copy of the PRD and no business content from it.

## Step 2: Research

Research before writing a line of the plan. Save every fetched source under `research/<area>/` in the working folder with the date, so later steps and agents reuse it instead of fetching again.

- **Capability map.** Every capability the idea needs, including the ones a user expects without the PRD saying so: sign up or install, administration, permissions, upgrade, backup, import from the systems it replaces, export, deletion, help and errors. For a parity goal, every capability of the reference product, read from its public docs, changelog and API reference. Each capability becomes a row of the traceability table.
- **Standards and protocols** the product speaks: the current specification version, the sections that constrain the design, and the versions clients use in practice.
- **Integrations.** For every external system or client the product touches: its config file paths per OS, file formats, APIs, auth flows and limits, read from the vendor's docs or source.
- **Libraries and tools.** For every concern, the candidates with the evidence the fame bar in [architecture-rules.md](architecture-rules.md) asks for, their license file, and their latest stable version from the registry.
- **Hard problems.** For each one (security, scale, availability, consistency, privacy, compliance the data trait brings), how standards bodies and widely used open source projects solve it. This research is what turns each risk into a guarantee.

## Step 3: Project profile

Finish the profile of [completeness.md](completeness.md) from the intake and the research, then walk its applicability table and list, in `coordinator.md`, every element the plan includes and every element it leaves out with the reason. Every later step writes only the included elements.

## Step 4: Repository skeleton

Create, at the repository root:

- `README.md`: the project page. What it is, what it does, one capability table, the build badge of the build workflow when the repository's path is known. No marketing adjectives.
- `LICENSE`.
- `AGENTS.md` from [project-rules.md](project-rules.md), filled with this project's non-negotiables, and `CLAUDE.md` holding only `@AGENTS.md`.
- `Makefile`: every CI command is a Make target, `make help` lists them, `make verify` runs everything the build workflow runs. At first it checks doc links, that every diagram source is valid JSON and has its generated HTML, and every commit for secrets, and `make lint` runs a linter for each file kind the repository holds (Markdown, the scripts, the workflows), each with a fixture that fails it.
- `docs/dependencies.md` with the rows for these tools, chosen by the fame bar of [architecture-rules.md](architecture-rules.md). Step 5 adds the product's own rows.
- `.github/workflows/build.yml` (or the user's CI). Each step sets up a toolchain and runs a Make target. Every workflow, job and step has a `name`. Workflows set `permissions: {}` and grant each job only what it needs, and checkout runs with `persist-credentials: false`, as zizmor's audits ask. Each action is pinned to its full commit SHA with the version in a trailing comment, base images by digest, and every tool a script downloads by version and checksum, so the zizmor and OpenSSF Scorecard pinning checks pass.
- `.gitignore` for build outputs and archify's `*.delivery*.json` and `*.finalize*.json` files, and `scripts/check-doc-links.py` that fails on a broken link or anchor.
- `docs/`, `docs/diagrams/` and `docs/diagrams/src/`. Steps 5 to 7 write their content, as [phase-template.md](phase-template.md) lays out.

## Step 5: Architecture and owner documents

Write `docs/architecture.md` and complete `docs/dependencies.md` first, following [architecture-rules.md](architecture-rules.md). Then add the owner documents the profile includes:

| Owner document | When the profile has |
| --- | --- |
| `design-system.md` | A graphical interface: tokens, type, color, themes, accessibility and form rules |
| `audit-events.md` | Audit: the event schema and every action |
| `roles.md` | Users with different permissions: capabilities, roles, separation of duty |
| `metrics.md` | A running service: every series with its type and labels |
| `<integrations>.md` | Integrations: per client or system, what it needs on its side (its config files, formats, auth) and how the product enforces it. The product's own configuration keys are owned by the configuration section of `architecture.md` |
| `errors.md` | Error codes or problem types that clients depend on |

A phase that adds an item to one of these catalogs adds the row there and links to it.

For a graphical interface, write `design-system.md` with the `modern-web-guidance`, `ui-ux-pro-max`, `apple-design` and `unslop` skills.

## Step 6: Phases

Read [phase-template.md](phase-template.md). Design the phase list before writing any phase document, as a roadmap table with "Depends on" and "Done when". Each phase depends only on earlier ones. Include a phase when the profile includes what it builds:

| Order | Phase | Included when |
| --- | --- | --- |
| 1 | **Foundation**: the code skeleton, CI, `make dev`, linters for every file kind with failing fixtures, secret scanning of every commit, dependency vulnerability scanning, static analysis and automated dependency updates, the coverage gate, the check that no file outside `docs/` names a phase, test conventions, agent tooling for every coding agent the user runs, design tokens when there is a graphical interface | Always |
| 2 | **Platform core**: what every feature needs, such as configuration, the data layer with its conventions, identity and permissions, audit, API conventions, the UI shell, the docs site | The profile includes any of these; for a small library or CLI they join the foundation phase |
| 3 | **Core value**, then **one phase per feature area** in dependency order, on the simplest local setup (a single binary, the development stack, a local build) | Always |
| 4 | **Extensions**: integrations, alternative backends and the capabilities the intake placed after the core, each plugging into an interface an earlier phase defines | The intake or the research names extensions |
| 5 | **Packaging**, after every feature phase, once there is a product to package: the artifacts and install paths (images, packages, store builds, firmware images, the high availability topology), upgrade and rollback tests from the previous release, the backup and restore drill, chaos and capacity, all proved locally and in CI with no real account or provider | Something is deployed, installed or published |
| 6 | **Hardening**: trust boundary reviews, long fuzz runs, benchmarks, soak tests, user journeys on every install path, tested tutorials, the compatibility suite of every public interface | Always, sized to the profile |
| 7 | **Repository and contributions**: contribution files, DCO, the public security policy, Scorecard | Public open source |
| 8 | **Signed artifacts and supply chain**: the signing and release workflows, provenance, SBOMs, reproducible builds, offline bundles, with keyless signing from the CI's own identity, or test identities where a signing identity needs the user's account | Always: every product ships artifacts, distributed or deployed |
| 9 | **Production readiness**: remove everything unused, run every review and fix every finding, prove a release candidate on every install path, build the project website in its own repository when there is one, as [phase-template.md](phase-template.md) details | Always |
| 10 | **Deployment**: research every way to run or publish the product, with its costs at the workload model's scale, go through the options with the user, set up the production identities that need the user's accounts, build the option they choose (infrastructure as code, environments, the release pipeline, secrets, DNS and TLS, monitoring and alert routing, backups and recovery), prove it in production, tag and publish the first stable release from the verified candidate, then move every lasting fact to its home and delete the plan, as [phase-template.md](phase-template.md) details | Always, last |

Rules for the phase list:

- **Working product first.** Nothing is tested, packaged, deployed, signed, dashboarded or documented before it exists. A phase that needs a later phase is a defect; fix it by moving the item or splitting the phase. Checks that guard the repository itself and need no product, such as secret scanning, run from the foundation, because a secret pushed to a public history stays there.
- **No optional phase or item.** Everything in the plan gets built. Items beyond the first target go in a later phase, not in a "nice to have" list.
- **Every phase is complete for what it builds**: its data model, API, UI, CLI, configuration, audit, metrics, docs pages and tests, as far as the profile includes them.
- **Phases exist only in docs.** No code path, test name, skill, workflow job or identifier names a phase. A repository check from the foundation fails on a phase number or a phase document path in any tracked file outside `docs/`, `AGENTS.md` and `README.md`, and in every file once the plan is removed.
- **The plan is temporary.** The last step of the last phase moves every lasting fact to its home and deletes the phase documents and the roadmap.
- **Every phase serves the finished product.** Each phase leaves its part production ready: tested at every layer the profile needs, measured against its budgets, observable, documented and secure. No phase leaves hardening, tests or docs of what it builds to a later phase.

Then write each phase document from the template, in order. Each step is one pull request with its tests written first, leaves the build green, and needs nothing from a later step. Each phase lists named acceptance tests, the agent skills its steps write, and the guarantees its design gives. Fill `docs/README.md` with the profile, goals, document index, roadmap and capability traceability table.

## Step 7: Diagrams

Use the `archify` skill for every diagram. Keep each source in `docs/diagrams/src/<name>.json` and its generated HTML in `docs/diagrams/<name>.html`; both belong to the repository. Draw at least the system architecture, the sequence of the product's most important flow, and the roadmap in dependency order.

- Every diagram passes all of archify's gates, including its browser check. Run `finalize` with `--out-dir <working folder>/diagrams/<name>-<n>`, a fresh folder for each run, so its evidence stays out of the repository; the `*.delivery*.json` files it still writes beside the HTML are excluded by `.gitignore`.
- The HTML records no hash of its source, so no check catches a stale diagram: every change to a source regenerates its HTML in the same change, and the review compares them.
- When an automatic layout is too wide, pin every component to the position archify computed, then move the offending row into the empty space. Pinning one component alone lets the others move and breaks other routes, and shortening labels rarely fixes width.
- A component, port, flow or phase change regenerates the diagrams that show it in the same change.

## Step 8: Review until done

1. Run the review loop of [review-loop.md](review-loop.md): review agents check every line of every document, then the sweeps run across the whole plan, one agent at a time.
2. Check every item of the definition of done in [completeness.md](completeness.md), and run its search for phrases that hand work back. Rewrite every failing item as a decision.
3. Run the prose search of [completeness.md](completeness.md) for em dashes and for history and timing words that describe the project's own past or future (product behaviour such as "the next request" is fine), and search the tree for local paths (`/Users/`, `/home/`, temp folders), the reference product's and its company's names, and real credentials. Fix every hit.
4. Regenerate every diagram whose source changed, and run `make verify`.
5. Repeat from 1 until a full pass makes no edit and every item of the definition of done holds.

## Step 9: Report

Lead with the result in one or two sentences. Then, briefly:

- The phase list in one table, and where each owner document is.
- The profile, and the elements left out with their reason.
- The decisions taken where the user's stated requirements conflicted or a source was missing, each with the branch taken. These are information, not tasks.
- The dependencies chosen, with license and version, so the user can review them.
- That the deployment phase goes through the production options and their costs with the user when it is implemented.
- That nothing is committed, unless they asked for a commit.

The report hands nothing back: no question to research, no choice to make, no risk to accept.

## Working through limits and long sessions

A full plan outlasts several context windows and usage limits.

- Edit files as you go so work survives an interruption. Keep `coordinator.md` in the working folder: the intake answers, the profile and applicability list, decisions taken, phases done, the next action, and open handoff items.
- Before a restructure that moves text between documents, snapshot the docs to the working folder. Moved text is copied from the snapshot, never from a file another agent may be editing.
- When the user says to continue after a limit, read `coordinator.md` and `git status --short --untracked-files=all` (a plan not yet committed is all untracked, so `git diff` shows nothing), check what the last agent finished, and resume from the next unfinished item.
- Give the user a one-line status when they ask, then continue.

## After the first version

When the user asks to change the plan, apply the change to its owner, then to every phase, table and diagram that depends on it, and run step 8 again. When the user asks to implement a phase, the phase document follows the code: a step built differently from its document rewrites the document and every phase that relies on it in the same change, with the primary source that forced the divergence. The rules in the project's `AGENTS.md` apply to every change.

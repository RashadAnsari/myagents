# Docs index and phase template

## Contents

- Layout of `docs/`
- `docs/README.md`
- Phase document
- Writing a step
- Writing an acceptance test
- Writing a guarantee
- The production readiness phase
- The deployment phase

## Layout of `docs/`

```
docs/
  README.md            Goals, document index, how every phase works, roadmap, capability traceability
  architecture.md      Cross-cutting design, decisions and service targets
  dependencies.md      Every library and tool, with its version and how it is used
  <owner>.md           One per cross-cutting catalog (design system, audit events, roles, metrics, integrations)
  phase-00-<name>.md   One per phase, numbered with two digits, named by what it builds
  diagrams/            Generated HTML, docs/diagrams/<name>.html
  diagrams/src/        Diagram sources
```

## `docs/README.md`

```markdown
# <Project> documentation

<One paragraph: what the product is, its main parts, its languages and its only required services.>

## Goals

Each goal is an automated acceptance test.

| Goal | Measure | Tested in |
| --- | --- | --- |
| <outcome a user cares about> | <a number and a condition a test can check> | Phase <n> |

Out of scope: <what the product never does, in one sentence>.

## Documents

| Document | What it covers |
| --- | --- |
| [architecture.md](architecture.md) | ... |
| [Phase 0: Foundation](phase-00-foundation.md) | <the deliverables in one line> |

## How every phase works

Each phase document has the same structure: a header table, goal, deliverables, the detailed design, testing, the agent skills its steps write, ordered steps, acceptance tests and the guarantees the design gives.

1. Each step is one pull request: its code and the tests that prove it, written first in that pull request. A step leaves the build green and needs nothing from a later step.
2. Tests live by kind and feature area, never by phase, and no development or CI test needs a real vendor account. Only the deployment phase's checks run against the environment the user chose.
3. A phase is done when every test listed under its acceptance tests passes. The tests keep running in every later phase.
4. Every phase builds, tests, documents, monitors and audits what it builds. Nothing is tested, packaged or documented before it exists.
5. A phase document follows the code. A step built differently rewrites its phase document and every phase that relies on it.
6. A task agents repeat is written once as a skill, in the step that first does it.
7. The production readiness phase proves the finished product. The deployment phase puts it in production with the user's choices, then moves every lasting fact to its home and deletes the phase documents.

## Roadmap

| Phase | Depends on | Done when |
| --- | --- | --- |
| 0 Foundation | None | <checkable outcome> |

## Capability traceability

| Capability | Built in | Acceptance verified in |
| --- | --- | --- |
| <capability from the research map> | <phase(s)> | <phase(s)> |
```

Every capability of the research map has a row. A capability with no row, or a row whose phase does not build it, is a defect.

## Phase document

```markdown
# Phase <n>: <Name>

| | |
| --- | --- |
| Depends on | [Phase <m>](phase-0m-<name>.md) (<the exact interfaces, tables or registries used from it>) |
| Delivers | <the deliverables in one line, including the docs pages, metrics, dashboards and runbook entries> |

## Goal

<Two or three sentences: what a user or operator can do when the phase is done, and the service target it meets, linked to architecture.md.>

## Deliverables

1. <Concrete deliverable>.

## 1. <Design section>

<The detailed design, one numbered section per area the phase builds; the data model, API, UI, CLI and operations sections appear when the profile includes them. Configuration keys the phase adds go as rows into the configuration table of `architecture.md`, and the phase links to them. A reader must know how it is built: packages and files, data model, API operations, UI screens, CLI commands, configuration, audit actions, metrics, failure behaviour, upgrade path.>

## <n>. Data model

<The DDL of every table this phase adds, following the table conventions, with the index each query uses.>

## <n>. API

<Every operation: method, path, permission, request, response, errors, audit action.>

## <n>. Operations

<Metrics, dashboard, alert rules, runbook entries and docs site pages this phase adds.>

## Testing

Keep the layers that apply to what the phase builds.

| Layer | Tests |
| --- | --- |
| Unit | ... |
| Property or fuzz | Every parser this phase adds |
| Integration | Against real dependencies in containers |
| End to end | Against the built product on the development stack |
| Performance | Benchmarks with their thresholds |
| Security | Leakage, isolation, injection and fail-closed suites extended with this phase's paths |

## Agent skills

| Skill | Step | Task it covers |
| --- | --- | --- |
| `<verb>-<noun>` | <n>.<m> | <the repeated task, and the files and checks it covers> |

## Steps

| # | Step |
| --- | --- |
| <n>.1 | <one pull request: what it builds and the tests it adds> |

## Acceptance tests

Each test is written first, in the pull request of the step it proves. The phase is done when every test passes.

- [ ] <Observable behaviour with numbers> (`<where the test lives>`).

## Guarantees built into the design

- <A property the design ensures, stated as a fact, and the mechanism that ensures it.>
```

## Writing a step

- One pull request, small enough to review in one sitting.
- It names what it builds and the tests it adds, written first.
- It names what it uses from earlier steps and phases, and uses only what an earlier step of the same phase or a phase it depends on builds. Walk the steps in order: a step that uses a later step is reordered.
- The step that first does a repeated task writes its skill.
- Each step adds the tests, metrics, security controls and docs pages of what it builds. The last step of a phase adds the phase's dashboards, alert rules with their tests and runbook entries, and the phase closes only when its acceptance tests prove every functional, security, performance, efficiency and operational requirement it has.

## Writing an acceptance test

- It names an observable behaviour and the number that proves it: a latency, a count, a time limit, a recall rate.
- It names where the test lives, by kind and feature area, never by phase.
- It covers failure as well as success: the denied call, the timeout, the unreachable dependency, the second replica, the upgrade.
- It needs no real vendor account, outside the deployment phase. Tests use open source products, emulators and fakes.

## Writing a guarantee

A guarantee replaces a risk. It states what holds and why: "A publish reaches every replica: it writes a change log row in its transaction, so a replica that misses the event applies it at the next resync." A guarantee without a mechanism is a hope; add the mechanism to the design.

Before writing one, build the failure sequence that would break it: a crash between two writes or between an external effect and its record, a lost acknowledgement, a retry, two concurrent requests, a second replica. When the mechanism does not hold through every sequence, fix the mechanism or narrow the guarantee everywhere it appears, and add an acceptance test for the sequence.

## The production readiness phase

The production readiness phase runs on the finished product. Its document has these design sections, beside the template's.

**Cleanup.** Checks that run in CI and fail on what they find, so nothing unused returns: unreachable code, unused modules and packages, rows of `dependencies.md` nothing uses, catalog rows nothing emits. A reading pass removes what no tool reports: deprecated paths, Make targets nothing calls, fixtures no test reads, configuration keys and translation strings no code uses, docs that describe code that does not exist. A finding is fixed by deleting the unused thing or adding its missing caller; a check never carries a list of exceptions.

**Reviews.** A table of reviews, each with its scope and the proof it leaves, each done by a reviewer who did not write what it reviews: security (every trust boundary against the final code, the automated scanners on the release candidate, and a penetration test: OWASP ASVS at the level the profile needs for web applications and services, OWASP MASVS with the MAS testing profiles that apply for a mobile app, and the threat model with the security standard of its field for other products), architecture, code, data, operations, accessibility and translation, dependencies, docs. Every finding is fixed before the first stable release, a behaviour with a test that fails before the fix; none is deferred.

**Release candidate gate.** A candidate built and signed by the release workflow of the signed artifacts phase passes, on every supported install path and platform: a fresh install, an upgrade from the previous candidate and a rollback, the user journeys and tutorials, the soak and load targets, the restore drill, the compatibility suite, and `make verify`. A fix makes a new candidate, and the gate runs again on it. The passing candidate goes to the deployment phase, which tags the first stable release once production proves it.

**Where each fact goes.** The production readiness phase writes this table, and the deployment phase applies it as its last step. It sends each kind of fact in a phase document to its permanent home:

| Fact in a phase document | Permanent home |
| --- | --- |
| A cross-cutting decision, component, port or service target | `architecture.md`, which owns it |
| A library or tool | `dependencies.md`, which owns it |
| A catalog row (audit action, role, metric, client, error, design token) | Its owner document |
| A table's DDL and indexes | The migrations, held to the conventions by the schema and plan tests |
| An API operation, configuration key, error code or CLI command | The references generated from the code for the user documentation |
| How a feature works for a user, an admin or an operator | Its page in the user documentation |
| A guarantee | The security or reliability page of the user documentation, linked to the test that proves it |
| A measured capacity, latency or recovery time | The benchmark results the load tests write |
| A package's invariants and the reasons for them | Its package documentation in the code |
| How an agent does a repeated task | Its skill |
| Goals and capabilities | The root `README.md` |
| Steps, roadmap, capability traceability, acceptance checklists | Deleted: the tests and the history hold them |

A fact that no longer holds is deleted, not moved. A fact with no row goes to `architecture.md`.

**Removal**, the last step of the deployment phase. The phase documents, the roadmap diagram and its source are deleted. `docs/README.md` keeps the index of the documents that remain. `AGENTS.md`, the owner documents, the skills and the remaining diagram sources drop every phase reference, and each link to a phase document points to the fact's new home. The phase reference check of the foundation then covers every file, and `make verify` passes with the same tests before and after the removal.

## The deployment phase

The last phase puts the product where its users reach it: the environment that serves a hosted service; for a self-hosted product, the places operators fetch the release artifacts, docs and website from, and the user's own production install when they run one; the registries of a library or CLI; the stores of an app; the update servers of a device. Providers, accounts and prices belong to the user and change, so the plan designs how the decision is made, and the choice is made with the user when the phase is implemented. Its document has these design sections.

**Requirements.** What every option must meet, linked to `architecture.md`: the service level objectives, the workload model and, for a running service, the capacity model, at the expected scale and growth, availability with its recovery point and time targets, data residency and the privacy law of the data trait, network isolation, secrets and key storage, the required services, the supported platforms, and the certifications the product's users require of where it runs.

**Options to research.** The families that fit the delivery: managed application platforms, managed Kubernetes on large and smaller providers, virtual machines, own hardware, and managed or self-run databases for a hosted service; the registries, stores or update channels for the rest. At implementation, the agent researches every reasonable option within each family that applies, from the providers' own documentation and price pages read that day, and states for each excluded option the requirement it fails.

**Comparison.** One table, one row per option, for the same workload: the cost at launch scale and at the workload model's growth, covering compute, storage, data transfer, redundancy, backups, monitoring, support, licenses, publication fees and one-time costs such as hardware, with the assumptions, the calculation, the source link and the date each price was read; a price no source gives is shown as unknown, never estimated; which requirements it meets and how; what the team operates itself; limits and quotas; regions; lock-in and the exit path; the agent's recommendation with its reasons. The product's code stays provider-neutral whatever the choice; the provider appears only in the deployment configuration.

**The session with the user.** The first step of the phase shows the comparison to the user, answers their questions with sources, and settles the choice, the regions, the budget alerts and the accounts. The user signs in to the provider or secret store directly, or hands a value through the tool's secret handling; no secret appears in the conversation, the repository, a log, an artifact or an infrastructure plan. The pipeline uses short-lived credentials, such as those a provider issues for the CI's OpenID Connect token, with the least permissions each environment needs. When no secure way to authenticate exists, the privileged work stops and the session says what the user must set up. Production signing identities that need the user's accounts, such as store signing certificates, are set up here. `architecture.md` records the choice, the requirements it meets and its technical reasons; the cost comparison stays in the working folder and in the session.

**What the phase builds for the chosen option.** Infrastructure as code with its linter and a plan check in CI; staging and production from the same code; a release pipeline that deploys the signed artifacts, gates production on approval, rolls out progressively and rolls back on failed health checks; secrets in the chosen secret store; DNS and TLS with automatic renewal; the product's dashboards and alerts wired to the user's on-call routing; log retention; backups with their schedule and encryption; budget alerts; the runbook for deploy, rollback, restore and incidents. For publishing, the release workflow pushes the signed artifacts to each registry or store with the user's accounts.

**Acceptance tests.** They run against the real environment the user chose; every earlier test still needs no vendor account. A reviewer who did not build it reviews the infrastructure, its permissions, its network boundaries and the release pipeline. Staging meets the load profiles and service level objectives, and production meets them under controlled traffic with explicit stop conditions; a smoke test passes on production after every deploy; a release that fails its health checks rolls back by itself, or, where the channel cannot roll back (Apple's App Store cannot revert to a previous version), the rollout is halted and a corrective release recovers; failover works; a production backup restores into an isolated environment, its contents verify, and both recovery targets are measured; a test alert reaches on-call and the incident runbook is exercised without touching live data; the production endpoints pass the TLS and security header checks; secret rotation and revocation work; the infrastructure code shows no drift. Each distribution channel is proved from the recipient's side: the published release is fetched, verified, installed, used and upgraded, through a consuming project for a library, a clean install for self-hosted software, store delivery for an app, an interrupted update on target hardware for a device, the offline bundle where offline installs are supported, and a production run with reconciliation and recovery for a pipeline or a model. Publication waits for every approval the channel requires.

The first stable release is tagged and published from the candidate production proved, and the phase ends when the user confirms go-live. Its last step applies "Where each fact goes" and removes the plan, as the production readiness phase defines.

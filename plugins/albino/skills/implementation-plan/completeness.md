# Completeness

The first version of the plan is final: complete, decided and consistent. A later change comes from the user changing their mind, never from something the plan left open. This file holds the project profile that decides which parts of the plan apply, the protocol for deciding without the user, and the definition of done.

## Contents

- Project profile
- Applicability
- Deciding without the user
- Questions for the user
- Phrases that hand work back
- The finished product
- Definition of done

## Project profile

Settle each trait from the PRD and the research, before designing anything. Ask the user only when the PRD is silent and the trait changes what gets built; otherwise take the answer the PRD and the market point to, and record it.

| Trait | Values |
| --- | --- |
| Delivery | Hosted service, self-hosted service, installed on user devices, desktop app, mobile app, library or SDK, CLI, data or ML pipeline, embedded |
| Users | One person, a team, many organizations (multi-tenant) |
| Interface | None, graphical (web, desktop, mobile), terminal |
| Source | Public open source, private |
| Data | Personal or regulated data (privacy law, health, payments), sensitive business data, none |
| Security role | Sits on a security boundary (authenticates, authorizes, proxies, stores secrets) or not |
| Availability | Best effort, a service level objective, high availability across zones or regions |
| Scale | Expected load, data size and growth, from the PRD or market numbers |
| Reference product | Parity target or none |
| Integrations | Clients, protocols and third-party systems it talks to |
| Distributed artifacts | Binaries, packages, images, extensions or apps that users install |
| Environments | Connected, restricted egress, offline (air-gapped) |
| Models | Machine learning models trained, fine-tuned or served |
| Domains | A docs site, a project website, identifiers under a domain |

Write the profile into `docs/README.md` as one paragraph and the "Out of scope" line, and into the matching sections of `architecture.md`.

## Applicability

Each element of the plan applies when its condition holds. When it does not apply, the plan leaves it out and states the scope decision once (in "Out of scope" or as an architecture decision with its reason). It never keeps an empty section or a placeholder.

| Element | Applies when |
| --- | --- |
| README, AGENTS.md, docs index, architecture, dependencies, foundation phase, CI and Make targets, linters, test strategy, threat model, supported platforms, release and versioning policy, diagrams, review loop, production readiness phase, plan removal | Always |
| Dependency vulnerability scanning, static analysis, automated dependency updates, third-party license notices in every distributed artifact | Always, from the step that adds the first dependency |
| User documentation in the product repository (a docs site when there is a domain, Markdown pages otherwise), separate from the temporary plan in `docs/`, with a page for every user task | Anything people install or use |
| Parity research and the reference column of the traceability table | A reference product |
| `design-system.md`, UI shell, screens in every phase, accessibility (WCAG 2.2 AA), translation, the `modern-web-guidance`, `ui-ux-pro-max`, `apple-design` and `unslop` skills, UI end to end tests | A graphical interface |
| Command reference, help text, exit codes, machine-readable output, color that honours `NO_COLOR`, shell completion, screen reader friendly output | A terminal interface |
| Tenancy, tenant-scoped queries, cross-tenant contract suite | Many organizations |
| Access checks in every query and an isolation suite between spaces | One organization whose data is split into spaces (teams, projects, workspaces) that users must not cross |
| `roles.md`, separation of duty | Users with different permissions |
| `audit-events.md`, audit of every change | A security role, regulated data, or organizations that administer users |
| A personal data inventory (each field, its purpose, who reads it, its retention, and every copy: logs, backups, exports), privacy export and erasure across every copy, retention, data residency | Personal or regulated data |
| Data conventions, migrations that the previous release runs against, the upgrade test from the previous release, plan tests | A database |
| Backups, recovery point and recovery time targets, a timed restore test that checks the restored data | Persistent state whose loss matters |
| Import from each system the product replaces: field mapping, validation, reconciliation report, cutover and rollback | The PRD or the research names systems the product replaces |
| For every asynchronous operation (jobs, messages, email, webhooks): its delivery guarantee, idempotency, ordering, retry budget, the handling of work that keeps failing, and a test that crashes it between each external effect and its record | Asynchronous work |
| `metrics.md`, dashboards, alert rules, runbook, health checks | A running service |
| A workload model at launch and at the expected growth, with numbers from the scale trait: calls and input sizes for a library, dataset sizes for a command, responsiveness and resource use for an app, timing and power on target hardware for a device, throughput, backlog and completion time for a pipeline | Always |
| Service level objectives, capacity model, load profiles | A running service |
| High availability install, chaos, disaster recovery drills | High availability |
| Packaging phase: images and install paths, the fewest that cover the supported environments | A self-hosted service |
| Packaging phase: the images and the high availability topology, proved locally and in CI | A hosted service |
| Deployment phase, last: options and costs researched at implementation, the session with the user, then infrastructure as code, environments, the release pipeline, monitoring and backups for the chosen option, or publishing to registries and stores | Always |
| Single sign-on (OpenID Connect and SAML 2.0), user provisioning (SCIM 2.0, RFC 7643 and 7644), roles an organization maps to its groups, an admin API, audit export to the organization's log system, data residency choice | Organizations are the customers |
| Packaging and publishing to the language registry, API stability and semantic versioning | A library, SDK or CLI |
| Store builds, review guidelines, update policy | A mobile or desktop app |
| Per-OS packages, signed self update with rollback, uninstall | Software installed on user devices |
| Enrollment and central configuration | Devices an organization manages centrally |
| Local storage and its protection, permissions, background limits, interrupted work, offline sync and conflict resolution | A mobile or desktop app, or any client that works offline |
| Memory, storage, power and timing budgets with tests, the cross-compiling toolchain, tests on emulators and on target hardware, safe failure states, signed updates that recover from interruption | Embedded |
| Input contracts and schema evolution, lineage, data quality checks, late and duplicate data, checkpoints, idempotent reruns and backfills, output reconciliation | A data pipeline |
| Integrations owner document, adapters, fixtures and fakes per integration | Integrations |
| Repository and contributions phase (contribution files, DCO, public security policy, Scorecard) | Public open source |
| Secret scanning of every commit, in the foundation phase | Always |
| Signed artifacts and supply chain phase (signing and release workflows, provenance, SBOMs, reproducible builds) | Always: every product ships artifacts, distributed or deployed |
| Offline bundle and mirror instructions | Offline environments |
| Model and dataset sourcing with usage rights, pinned weights, training configuration, leakage checks, a baseline, evaluation thresholds per relevant population, an evaluation reproduced from pinned inputs, drift monitoring and rollback | Models |
| Project domains section; a docs site and a project website in its own repository, each only when the user named a domain for it | Domains |

A row whose condition is unclear applies. Leaving out something the product needs is worse than one extra section.

## Deciding without the user

Every choice the plan needs is made by the agent, from research:

1. List the options the industry uses, two to four, from primary sources.
2. Rank them by the non-negotiables first, then security, then fewest moving parts, then fame and support, then measured performance, then license.
3. Choose one and write it as the design, with one sentence on why and the source. The alternatives appear only in the decision's rationale in `architecture.md`.
4. A fact no source settles takes the conservative branch (the safer, more restrictive or more compatible behaviour), stated in one sentence.
5. A setting that truly differs per install becomes configuration with a safe default, its range and its effect. "The operator decides" without a default is not a design.
6. Two user requirements that conflict are resolved by the priority the user stated; with none stated, the non-negotiables win, then security, then compatibility, then simplicity. The resolution is written as a decision and named in the final report.
7. A risk becomes a guarantee: find the mechanism that removes it, add it to the design and state the property it gives.

## Questions for the user

Ask only what no research can answer and what changes the plan's scope:

- Facts only the user holds: names, repository owner, domains, license, accounts or paid services they will pay for.
- Scope and audience: who the product is for, the reference product, what is beyond the first release.
- Preferences that override defaults: languages, hosting, cloud, telemetry.
- Anything public and hard to reverse: a published name, a license.

Ask them in one round at intake, each with a recommended default. When the user does not answer, proceed with the defaults. Ask again mid-work only for a new question of these kinds. Never ask the user to research, choose between libraries, settle a technical trade-off or accept a risk.

The production deployment is the one decision the plan leaves to a session with the user, with the tools it needs authorized by that choice, at the start of the deployment phase, as [phase-template.md](phase-template.md) designs it: the agent brings the researched options, costs and a recommendation, and the user chooses.

## Phrases that hand work back

The finished plan contains none of these as a statement about the plan itself. Search for them and rewrite every hit as a decision:

```sh
grep -rniE --include='*.md' "\bTBD\b|\bTODO\b|to be (decided|determined|confirmed|chosen)|(chosen|picked|selected|decided)\b.{0,120}\b(later|in the pull request|in step|during implementation|at implementation)|open question|\brisks?\b|\bconsider(ed)? (using|adding)|\boptional(ly)?\b|if needed|as needed|depending on (your|the) (needs|setup)|should (evaluate|decide|choose)|left to the|up to the (user|operator|admin)|future work|for now|could (use|be)|might (use|need)|e\.g\. .* or " docs README.md AGENTS.md
```

A hit that describes product behaviour is fine ("an admin may set fail open for one detector, which raises a finding"); a hit that defers a plan decision is not. The deployment phase's session with the user is the one deferral by design.

Search the prose, with code blocks and code spans removed, for em dashes and history or timing words, and read each hit:

```sh
python3 -c 'import re,sys,pathlib
for p in pathlib.Path(".").rglob("*.md"):
    t=re.sub(r"```.*?```",lambda m:"\n"*m.group(0).count("\n"),p.read_text(encoding="utf-8"),flags=re.S)
    for n,l in enumerate(t.splitlines(),1):
        l=re.sub(r"`[^`]*`","",l)
        if re.search(r"\u2014|\b(was|were|previously|now|yet|until|next|no longer|new|added|renamed|removed)\b",l,re.I): print(f"{p}:{n}: {l.strip()[:160]}")'
```

Code blocks are blanked line for line, so each line number matches the file. A hit that describes product behaviour ("the next request") stays.

Then read every deliverable and design line for a tool, library, format or service described only by its kind ("a secret scanner", "a queue"): each one is a deferred choice, settled by the fame bar and named.

## The finished product

When every phase is built, the product is all of these, each as far as its profile needs, and each proved by a named test or measurement in some phase:

- **Production ready.** It meets its service level objectives under the load profiles; it survives the loss of any one instance, a dependency outage and a restart mid-operation, as the chaos and crash tests show; it upgrades from the previous release and rolls back without losing data; its backups restore within the recovery targets; every failure a user or operator meets has a message, a metric, an alert with a runbook entry, and a health or `doctor` check; it runs in production through the deployment phase.
- **Enterprise ready**, when organizations are the customers: single sign-on, user provisioning, roles mapped to the organization's groups, audit of every change with export, tenant isolation, data residency, privacy export and erasure, an admin API, configuration as code, the supported versions and the deprecation policy, and security review evidence. Each control lives at the component that owns it, and has named acceptance tests for success, denial, revocation and failure: a removed group member loses access, a deprovisioned user's sessions end, separation of duty holds, the audit trail detects tampering and exports completely, erasure reaches every copy.
- **Scalable.** Each component scales out, or its limit is stated with the measured ceiling; the workload model holds at the expected growth in a test; no query, queue or table degrades with data size beyond its budget.
- **Fast.** Every hot path has a latency budget, a benchmark and a CI regression gate; load tests measure the targets on the packaged product.
- **Efficient.** Resource use per unit of load and the size of every artifact have budgets, and the build fails when one is exceeded; nothing unused ships.
- **Fully tested.** Unit, property and fuzz, integration, contract, end to end, security, performance, load, soak, chaos, upgrade, restore and accessibility tests, each where the profile needs it; every security decision, data integrity invariant and recovery path has a named test; the line and branch coverage gate holds and CI fails on a drop; every acceptance test of every phase still runs in CI.
- **Secure.** The threat model has a test for every mitigation; scanners run on every change; the security reviews of the production readiness phase found nothing left open.

The phase list is complete when every property above traces to the phases that build it and the tests that prove it.

## Definition of done

The plan is done when every item holds. Check them in step 8, fix what fails, and check again.

**Coverage**

- Every requirement of the PRD and every capability of the research map has a row in the traceability table, a phase that builds it and an acceptance test that proves it.
- Every goal has a measure and the phase whose test checks it.
- Every user journey works end to end in some phase: first install or sign up, daily use, administration, upgrade, offboarding, data export and deletion.
- Every lifecycle of every object is designed: create, read, update, delete, versions, restore where the product needs it.
- Every system the product replaces has its import path, when the profile includes one.
- "Out of scope" names what the product never does.
- Every property of "The finished product" that the profile needs traces to the phases that build it and the tests that prove it.
- The deployment phase has its requirements, option families, comparison, session with the user, what it builds and its acceptance tests.

**Decisions**

- No phrase from the list above defers a decision.
- Every decision in `architecture.md` has its rationale and a primary source.
- Every external fact has a primary source read during this work; facts no source settled state their conservative branch.
- Every tool, library, format and service the plan uses is named, never described only by its kind.
- Every dependency is in `dependencies.md` with version, license, date checked and the evidence of the fame bar.

**Depth**

A reader can build every step without asking a question:

- Every table has its DDL and the index for each query.
- Every API operation has its contract in the interface's own form (HTTP method and path, RPC method, CLI command, library function, message topic), with permission, input, output, errors and audit action.
- Every public interface (API, CLI, configuration, file and data formats) has its version, compatibility window and deprecation rule, and a compatibility test.
- Every asynchronous operation has its delivery guarantee and the crash test that proves it.
- Every screen, CLI command and configuration key (with default) is listed.
- Every external call has its timeout, retry and failure behaviour.
- Every entry point has authentication and authorization.
- Every trust boundary has its threat model rows.
- Every secret has its storage and rotation.
- Every error a user sees has its message.
- Every metric has its alert and runbook entry when it can page someone.
- Every schema or format change has its upgrade path.

**Order and structure**

- Every phase document has every section of the template, and its goal, design, tests and guarantees state the same behaviour. A section with nothing to add says why in one line.
- Every step is one pull request with its tests first, using only what earlier steps and phases build.
- The roadmap, the header tables, the traceability table and the roadmap diagram agree.
- No code path, test, skill or identifier names a phase.

**Quality**

- The writing rules hold: no history words, no em dashes, no counts that drift, no business content.
- Each fact has one owner, and every other mention links to it.
- `make verify` passes, every link resolves, every diagram passes its gates.

**Review**

- The last full review pass and every sweep finished with no edit, each a line-by-line reading recorded file by file in `coordinator.md`.

# Review loop

## Contents

- How agents run
- Agent brief
- What every reviewer checks
- Sweeps across the whole plan
- Coordinator duties
- Final checks

## How agents run

- **One at a time, in the foreground.** Parallel batches hit usage limits and every agent stops before finishing anything. Start the next agent when the last one has reported.
- **Disjoint files.** Each agent owns a set of files and edits only those. Group files so related phases share an agent (for example two or three phases, or one owner document with the phases that write most to it).
- **Scratch only outside the repository.** Each agent writes temporary files to its own folder inside the working folder.
- **Without subagents**, when the tool cannot start them, the coordinator runs each pass itself, in the same order, applying the brief's rules directly. A pass covers one group of documents; a group is done when a pass over it makes no edit, a group that a later pass or sweep edits is reopened, and the loop is done when every group and every sweep is.
- **No commits, no memory, no spawning, no diagram generation.** The coordinator regenerates diagrams and decides what to save.
- **Edit as you go**, so work survives an interruption.
- **A pass is a reading.** Every pass and sweep reads each line it covers; scripts support a pass and never replace one. When a sweep's documents exceed one agent's context, split it into passes over bounded sets, then one pass over the links between them. `coordinator.md` records, for each pass, the files and sections read and what was found.
- **An edit fixes a failed check.** A rewording that changes no behaviour and breaks no rule is not made, so the loop converges.

## Agent brief

Write one shared brief to the working folder and start every agent with it, followed by its own task: the files it owns, the earlier agents' handoff items for those files, and any decision document to apply. Agents start with a fresh context, so the brief carries everything:

```
BEFORE: read <repo>/AGENTS.md in full and apply every rule in it. Do not write memory, do not spawn agents, never run git commands that change state, never commit.

CONTEXT: <what the project is in three lines>; <where the index, architecture and owner documents are>; today's date; scratch folder <path>/<agent-name>/; cached sources in <path>/research/, reuse them when they cover the fact.

FILES YOU OWN: <list>. Edit only these.

PROFILE: <the project profile and the applicability list from coordinator.md>.

RULES FOR EVERY EDIT: <the standing rules of the skill, copied in full: primary sources, the agent decides, no reference product name, public hygiene, writing rules, phase structure, step rules>, and the protocol "Deciding without the user" from completeness.md, copied in full.

WORK ORDER: (1) structure decisions for your files, (2) handoff items for your files, (3) line-by-line review.

WHAT TO REVIEW, EVERY LINE: <the checks below>.

FINAL REPORT, at most <n> words:
A. Edits made: file and section, what changed, the primary source URL for every fact change.
B. Issues in files you do not own: file, section, current text, proposed text, source.
C. Ordering or completeness problems that need a cross-phase change.
D. Proposed new dependencies, with license and version from a primary source.
E. Durable learnings, one line each.
```

## What every reviewer checks

For every claim, decision and step:

1. **True.** Every external fact (spec section, field, header, endpoint, config path, file format, API, limit, version, license) matches a primary source read now. Wrong facts are fixed in place, with the source in the report.
2. **Sound.** The decision holds for the product's users and its non-negotiables, as far as the profile includes them: fails closed, denies by default, keeps secrets, audits, isolates tenants, keeps the required services minimal. Every guarantee survives the failure sequences of `phase-template.md`, Writing a guarantee. A weak decision is fixed and the reason reported.
3. **Complete and concrete.** A reader knows how it is built: packages and files, data model, API operations, UI screens, CLI commands, audit actions, metrics, configuration, migrations, failure behaviour, upgrade path, tests. Vague steps are made concrete.
4. **Ordered.** Each step uses, tests, deploys, documents or operates only what an earlier step or an earlier phase builds. A forward reference is a defect.
5. **Consistent** with `architecture.md` and the owner documents, and within the phase: its goal, design, tests and guarantees state the same behaviour, and every goal, guarantee and budget is proved by a named acceptance test in the phase that builds it; a later phase may repeat that proof at full scale on the assembled product, and links to it. The side that is wrong is fixed; the other side is reported.
6. **Decided.** No open question, option list, risk, task for the user, or tool described only by its kind. A deferred choice is researched and settled by the protocol in `completeness.md`. The deployment phase's choice of provider is the one exception: review its requirements, research procedure, comparison and acceptance tests, and leave the choice to its session with the user.
7. **Written to the rules**: no history words, no em dashes, no counts that drift, no business content, no risks or open questions, phases only in docs, one fact one owner.

## Sweeps across the whole plan

After the per-file pass, run each sweep as one agent over the whole plan, again one at a time:

| Sweep | Looks for |
| --- | --- |
| Structure | Phases that test, deploy, sign, document or monitor something a later phase builds; optional items; a missing foundation, packaging, hardening, contributions, signing, production readiness or deployment phase; a deployment phase that is not last; a property of the finished product in `completeness.md` with no phase that builds it or no test that proves it; roadmap, header tables and traceability out of step |
| Libraries before code | Every component the plan builds by hand that a very famous library covers, security-critical code first |
| Fame | Every row of `dependencies.md`, with the evidence of the fame bar measured now, and replacements where a clearly better choice exists |
| Versions and licenses | Every pin against its registry today; every license read from its license file |
| Data | Every table against the data conventions, every query against an index |
| Security | Every entry point's authentication and authorization, every trust boundary's threat model rows, every secret's storage and rotation, fail-closed behaviour on every dependency failure, security-critical code taken from libraries |
| Operations | Metrics, alerts and runbook entries, health checks, backups and restore, upgrade and rollback, configuration defaults, capacity numbers |
| People | Accessibility, translation, the message a user reads on every failure, first-run and empty states, docs pages for every user task |
| Lock-in | Every call to a cloud provider, a single vendor or a paid service the intake ruled out, replaced by a provider-neutral design |
| Public hygiene | The reference product's name, personal paths, real organizations, credentials, scratch files |
| Agent tooling | Skills named for every repeated task, assets for every coding agent, `AGENTS.md` under its size limit |
| Applicability | Elements the profile includes that the plan lacks, and sections for elements the profile leaves out |
| Completeness | Every item of the definition of done in `completeness.md`, and every phrase that hands a decision back to the user |

Brief each sweep the same way, with its own decision rules: when to keep, when to replace, when to report to the coordinator instead of deciding.

## Coordinator duties

- Keep `coordinator.md` and `handoff.md` in the working folder. After each agent, append its section B and C items under the heading of the agent that owns those files, and decide section D items under the fame bar; chosen dependencies go to `dependencies.md` and into the final report.
- Verify agent claims before acting on them. An agent's number without a command behind it, or a claim that the user approved something, is checked against the conversation and the sources.
- When an agent stops early, check `git status --short --untracked-files=all` and the content of every file it touched against its last recorded section, and brief the next agent from there.
- Regenerate every diagram whose source changed and fix its gates.
- Run `make verify` after each agent.

## Final checks

The loop ends when a full pass makes no edit and every item of the definition of done in `completeness.md` holds.

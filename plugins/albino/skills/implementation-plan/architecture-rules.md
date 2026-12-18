# Architecture and dependency rules

## Contents

- `architecture.md` sections
- Defaults for the design
- Data conventions
- Security-critical code
- Libraries before code
- `dependencies.md`
- Choosing a library: the fame bar
- Images and installs
- Domains and hosting
- Tests

## `architecture.md` sections

Write each section the project profile includes, in this order; a section it leaves out is replaced by one line in the key decisions saying why. Each decision states what was chosen, the alternatives weighed, and the primary source that settled it.

1. **System context**: the actors, the external systems, and the trust boundary.
2. **Components**: each binary, service or app, its language, and its roles.
3. **Deployment topologies and supported platforms**: from the smallest install to high availability, with hostnames and ports; every browser, operating system, runtime, architecture and client version supported, the CI job that proves each, and the rule for dropping one.
4. **Core flows**: the most important requests end to end, numbered. Every asynchronous operation states its transaction boundary, its delivery guarantee (at most once, or at least once with deduplication), ordering, retry budget and what happens to work that keeps failing. It claims only what the receiver can guarantee: a message handed to a mail relay or a webhook endpoint can be delivered twice, so the design deduplicates or says so.
5. **Technology stack** and **key decisions**, one subsection per decision.
6. **Ports and adapters**: every external system behind an interface, with a contract test suite every adapter passes, and the import rule that keeps the boundary.
7. **Modules and extensibility**: features as modules that can be added or removed, families of interchangeable parts as registries, and where abstraction stops: inside a module, code stays concrete. A module calls another only through an interface it declares or through events, and an import check with a failing fixture rejects a module reaching into another's internals. Code asks an adapter for its capabilities; it never checks which adapter is loaded.
8. **Data architecture**: tenancy, table conventions, indexes and query plans, schema overview, migrations and upgrades, import from replaced systems, encryption, the personal data inventory, retention, privacy export and erasure, backups.
9. **Security architecture**: trust boundaries, audit of every change, a STRIDE threat model, the project's own keys, security-critical code, the supply chain.
10. **Performance, scalability and efficiency**: service level objectives as numbers; the capacity model at launch and at the expected growth; how each component scales out and what limits it; a resource budget per unit of load (CPU, memory, storage, network) that the load tests measure; performance budgets for every hot path. Every budget is an absolute number set in the plan, and the build fails when one is exceeded. Benchmarks run on controlled hardware and CI compares them against a recorded reference build until the first release, then against the latest release, and fails on a regression beyond a stated margin.
11. **Availability and disaster recovery**: targets (availability, RPO, RTO) and the mechanism behind each.
12. The contracts every feature follows:
    - **Observability**: log fields and levels, a correlation ID across requests and jobs, trace propagation with W3C Trace Context, sampling, redaction of secrets and personal data, metric label limits, and what the product does when its telemetry backend is down.
    - **API conventions**: the contract's source of truth and the clients generated from it, request validation, the error model with a stable code per error, pagination, idempotency of retried writes (key scope and lifetime), concurrency control, request size limits, rate limits and quotas per caller and per tenant, and the response under overload.
    - **Configuration**: every key with its default and range (this section owns the keys), precedence between file, environment and flags, validation at start with a message naming the key, a command that checks configuration and every dependency without serving, production settings that refuse insecure values, and each feature flag with its default and removal rule.
    - **UI architecture**, and **user documentation**: where it lives and how it is built.
13. **Repository and engineering conventions**: layout, libraries before code, agent tooling, linters for every file kind, tests and how to write them.
14. **Release and versioning**: every public interface (API, CLI, configuration, file and data formats, library API), its versioning scheme, the releases that receive fixes, the deprecation notice and removal rule, and a compatibility suite that stores each stable interface and fails on a removal or narrowing. Then **project domains** and the **glossary**.

## Defaults for the design

Take each default whose condition the profile meets, unless the intake or the research overrides it. Write each one the plan takes as a non-negotiable.

- **Fail closed** where authentication, authorization or integrity is at stake: an unknown caller, an unreachable policy or identity service, a security check that times out, an unverifiable signature is denied with a reason. Fail open is only ever an admin's explicit choice for one item, and it raises a finding. Every other dependency failure has a stated degraded behaviour, its recovery and what the user sees.
- **Nothing allowed by default; deny wins.**
- **Secrets stay where they are owned.** They never reach a client, a log, an audit record or an error message.
- **Every change and every sensitive action is audited** with a verified actor, when the profile includes audit. An action whose audit record cannot be written fails.
- **Tenant isolation in every query**, proved by a cross-tenant contract suite for every store adapter, when the product serves many organizations.
- **Fewest required services.** One database is the only required service when it can carry jobs, events and locks. Every other backend is an adapter an operator may choose.
- **No telemetry**, for software others run (self-hosted, installed, libraries): nothing calls home.
- **No cloud provider dependency**, for self-hosted software and whenever the intake rules one out: no code calls a cloud platform service and nothing needs one. Provider-neutral standards and APIs (an S3-compatible object API, open secret stores, Kubernetes) cover what cloud services would. The production deployment the user chooses in the deployment phase may run on any provider; the provider appears only in the deployment configuration, never in product code.
- **One codebase for every install**, for a self-hosted service: from the smallest install to a high availability cluster.

## Data conventions

These are written for a relational database. With another store, keep their intent: time-ordered unique identifiers, timestamps on every record, an index or key design for every access pattern, and a test that proves it.

- Every table has a UUIDv7 (RFC 9562) `id` primary key, never an auto increment column, plus `created_at` and `updated_at`. A partitioned table's primary key is `(id, <partition column>)`, because PostgreSQL requires the partition key in every unique constraint. Tables a library owns (a job queue's, a session store's) keep the library's schema and are listed as the exceptions.
- Every query has an index, and a plan test on representative data fails on an unexpected sequential scan of a large table and on an index no query uses, except indexes that back a primary key, a unique or exclusion constraint, or a foreign key. A deliberate full read, such as an export, names its reason and passes a measured time budget.
- Migrations are forward only and expand before they contract, so the previous release runs against the new schema; a column or table is dropped only in a later release, once nothing reads it. An upgrade test loads data with the previous release and upgrades it to the build under test. Each migration states its locking behaviour and runs on populated data in a test.
- Pagination is keyset, not offset, unless a standard the API implements requires offset.
- Every DDL lives in the phase that adds the table, with the index each query uses.
- Large append-only tables are partitioned by time, with retention dropping partitions.

## Security-critical code

`architecture.md` has a table of concern and the library that implements it. The project configures and calls these libraries and never reimplements them: cryptography, token and signature handling, OAuth and OpenID flows, SAML, password and key storage, TLS, randomness, CSRF, package signature checks, URL fetching that must block internal addresses, canonical serialization for signatures. Each row is the most widely used implementation, or the language's standard library when it covers the concern.

## Libraries before code

A second table lists general concerns a very widely used library solves: retries and backoff, circuit breakers, caches, scheduling and cron parsing, version ranges, mail, parsers generated from a grammar, color math, editors in the UI. The project uses the library. A little-known library never replaces a few lines of clear code.

## `dependencies.md`

One table per language or area, with columns for the module or package, the version, the license, and how the project uses it. The file opens with its rules:

- The license allows the project's use, read from the license file at the pinned version. Terms attached to a binary download count.
- The standard library comes first. Beyond it, a concern a very widely used library solves uses that library.
- Each choice passes the fame bar below. A row that keeps a weaker choice says why in one sentence with a primary source.
- Every pin is the latest stable release, read from the registry or release page, with the date it was checked. A pin below the latest states why.
- A check script fails on a direct dependency missing from the tables, from the foundation on. The production readiness phase extends it to fail on a row nothing in the tree uses, since rows for later phases have no user before then.

Also pin here: container base images (by digest), CI actions (by full commit SHA with the version in a comment), external agent skills (repository, path, commit, license), models and datasets.

## Choosing a library: the fame bar

Choose the most widely used, best supported option for each concern: the official or reference implementation (the language team, the vendor, the protocol's own project, a foundation such as CNCF, OpenSSF, Apache or the Linux Foundation), or the clear leader by users. Compare candidates on users, maintainers, a release in the last two years, a security policy and unhandled advisories, and reject one that is clearly weaker than the leader. When every candidate lacks the same thing (for example no project in the field publishes a security policy), choose the leader, and its row names the gap and how the design contains it, such as fuzzing the input it parses or pinning and watching its advisories.

Measure, never recall. For every candidate and its two or three best known alternatives, get from commands run now:

| Evidence | Where |
| --- | --- |
| Stars, last push, archived, license | `gh api repos/<owner>/<repo>` |
| Latest release | Go: `go list -m -json <module>@latest`, which picks the highest release and skips retracted versions; npm: the registry; PyPI: its JSON API; GitHub releases |
| Users | Go: the "Imported by" count on `pkg.go.dev/<module>`; npm: weekly downloads from `api.npmjs.org/downloads/point/last-week/<pkg>`; PyPI: `pypistats.org/api/packages/<pkg>/recent`; other ecosystems: their registry's download or dependent count |
| Security | `SECURITY.md`, the GitHub advisory database, the OpenSSF Scorecard from `api.securityscorecards.dev/projects/github.com/<owner>/<repo>` where the project is scanned, and any known compromise |

When no famous library exists and the chosen one is weak, look for a design that removes the need: the standard library, a library already chosen, or the vendor's own tool. Otherwise write the code, with tests, unless the concern is security-critical: then the design changes until a maintained implementation or the platform's own covers it.

A dependency's own record can change the choice: a supply chain compromise of a popular tool moves the choice to its best alternative, with the source cited in the row.

## Images and installs

- Container images are as small as the runtime allows: an empty (`scratch`) base for a static binary with the CA bundle and time zone data copied or embedded, otherwise the distroless or slim image for that runtime. Each runs as a non-root user, with a size budget a test enforces.
- Base images are pinned by digest, except an empty base.
- The install paths are the fewest that cover the supported environments. Each runs the same artifact where the runtime allows, and is proved by an end to end test in the deployment phase.

## Domains and hosting

When the user has domains, `architecture.md` has a project domains section: which name serves what (docs site, project website, package or schema identifiers), domain verification and takeover protection, the security records (CAA, and the mail records when the domain sends mail), and that the sites carry no tracking. The docs site lives in the product repository and is built from the start. A marketing website lives in its own repository and is built in the production readiness phase, once the product it describes exists. The DNS records each host needs are read from its documentation and set in the deployment phase, once the hosts are chosen.

## Tests

The tests section of `architecture.md` decides where each kind of test lives (unit beside the code, integration, end to end, security suites, load, fuzz), that tests are named by feature area never by phase, that development and CI tests need no real vendor account (open source products, emulators and fakes stand in; only the deployment phase's checks run against the environment the user chose, with its scoped identities), and the rules for writing them: tests through public interfaces, builders for fixtures, an injected clock and seeded randomness, isolated state so tests run in any order, one behaviour per test, a failing test before the fix, and a flaky test fixed, never retried. It sets the line and branch coverage thresholds CI enforces, with the reason for each, and requires a named test for every security decision, data integrity invariant and recovery path. The foundation phase writes a skill for writing tests that links to these rules.

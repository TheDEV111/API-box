# APIBox --- Product Roadmap

**Version:** 1.1\
**Status:** Proposed delivery plan\
**Planning horizon:** 15 weeks\
**Delivery model:** Seven phases, organized around eight product feature
areas\
**Companion documents:** `PRD.md`, `architecture.md`

------------------------------------------------------------------------

## 1. Roadmap overview

APIBox will be delivered incrementally as a local-first Go application,
in seven phases. The eight product feature areas are distributed across
those phases according to their technical dependencies.

The first objective is a trustworthy HTTP foundation. The second is the
technical core of the product: the APIBox expression language (AXL) and
the DAG workflow scheduler (PRD Feature 5). Collections, environments,
authentication, testing, request chaining, interoperability,
performance, the TUI, and extensibility are all built on top of these
two foundations.

**Version 1.1 change:** the workflow language and DAG engine is now a
dedicated phase (Phase 2, three weeks), and it comes before collections
and environments, because they are built on it. The plan grows from 12
to 15 weeks. The earlier variable-resolver and workflow-engine work
items are folded into Phase 2.

The 15-week estimate assumes focused development and controlled scope.
It is a planning baseline, not a guaranteed deadline. A solo developer
working part-time should expect the schedule to expand.

## 2. The eight feature areas

| # | Feature area | Primary outcome | Planned phase |
|---|--------------|-----------------|---------------|
| 1 | HTTP request engine and diagnostics | Reliable shared HTTP execution | Phase 1; diagnostics refined in Phase 5 |
| 2 | Workspaces, collections, environments, history | Persistent local API projects | Phase 3 |
| 3 | Authentication and credential management | Safe reusable authentication | Phase 3 |
| 4 | Automated testing and assertions | Repeatable API validation | Phase 4 (assertions evaluated by AXL from Phase 2) |
| 5 | **Workflow language and DAG engine (core)** | AXL language, parallel DAG scheduler, request chaining | **Phase 2**; integrated in Phase 4 |
| 6 | Performance testing | Bounded load generation and metrics | Phase 6 |
| 7 | API specifications and interoperability | OpenAPI/Postman import and export | Phase 5 |
| 8 | TUI, observability, and extensibility | Complete developer experience and extension foundations | TUI in Phase 3; observability throughout; plugin foundations in Phase 6 |

## 3. Delivery principles

1.  Do not build advanced features on an unstable HTTP engine.
2.  Build the language and the scheduler before the features that
    depend on them, and prove each one in isolation first.
3.  Keep CLI and TUI on the same application services.
4.  Implement security and redaction from the beginning.
5.  Version all portable configuration formats.
6.  Write tests alongside each capability. For the language, write the
    conformance cases before the implementation.
7.  Keep the first release local-only.
8.  Establish extension interfaces before enabling third-party
    execution.
9.  Every phase must end with a working, demonstrable increment.

## 4. Phase summary

| Phase | Weeks | Focus | Exit deliverable |
|-------|-------|-------|------------------|
| 1 | 1–2 | Project foundation and HTTP engine | Functional HTTP CLI |
| 2 | 3–5 | **Workflow language (AXL) and DAG engine** | Conformance-tested language and race-clean parallel scheduler |
| 3 | 6–7 | Workspaces, collections, environments, auth, initial TUI | Local API workspace built on AXL |
| 4 | 8–9 | Automated testing and workflow integration | API test and workflow runner |
| 5 | 10–11 | OpenAPI, Postman interoperability, diagnostics | Interoperable API toolkit |
| 6 | 12–13 | Performance engine, extension foundations, hardening | Advanced release candidate |
| 7 | 14–15 | Stabilization, documentation, packaging, release | APIBox v1.0 |

------------------------------------------------------------------------

## 5. Phase 1 --- Foundation and HTTP engine

**Timeline:** Weeks 1--2\
**Priority:** Critical\
**Feature coverage:** Feature 1 foundation

### Objectives

-   Establish the Go project and package boundaries.
-   Create a reliable HTTP execution engine.
-   Provide an initial CLI for direct requests.
-   Establish logging, configuration, and testing conventions.

### Work items

#### 1. Repository and build setup

-   Initialize Go module. *(done: project scaffold)*
-   Establish package layout. *(done: project scaffold)*
-   Add Makefile. *(done: project scaffold)*
-   Configure formatting and linting. *(done: project scaffold)*
-   Add GitHub Actions CI. *(done: project scaffold)*
-   Add version and build metadata. *(done: project scaffold)*
-   Define initial error conventions.

#### 2. CLI foundation

-   Configure Cobra root command.
-   Add global flags.
-   Add version and help commands.
-   Implement GET, POST, PUT, PATCH, DELETE, HEAD, and OPTIONS commands.
-   Support human and JSON output.
-   Establish exit-code mapping.

#### 3. HTTP engine

-   Define request and response domain types.
-   Implement request construction.
-   Configure `http.Client` and transport.
-   Support headers, query parameters, cookies, and body types.
-   Support redirects and timeouts.
-   Add context cancellation.
-   Add multipart upload.
-   Add response size limits and streaming strategy.
-   Support HTTP/1.1 and HTTP/2 through Go transport configuration.
-   Implement typed transport errors and failure classes
    (`transport_error`, `timeout`, `status_5xx`, `status_429`). The DAG
    scheduler's retry policy uses these classes.

#### 4. Initial diagnostics

-   Capture total duration.
-   Capture available `httptrace` events.
-   Add verbose request/response summaries.
-   Add centralized redaction before logging.

#### 5. Testing

-   Unit-test request construction.
-   Use `httptest` for HTTP behavior.
-   Test timeouts and cancellation.
-   Test redirects.
-   Test invalid TLS certificates.
-   Test response limits and streaming.
-   Test redaction.

### Deliverables

-   Working Go executable.
-   Direct HTTP CLI.
-   Shared HTTP execution package.
-   Basic structured logs.
-   Initial CI pipeline.
-   Unit and integration tests.

### Exit criteria

-   All supported HTTP methods work against local test servers.
-   JSON and form bodies are transmitted correctly.
-   TLS verification is secure by default.
-   Request timeout and cancellation work.
-   HTTP response errors are distinguished from transport errors.
-   CLI supports JSON output and stable exit codes.
-   CI builds and tests the project.

### Demo scenario

Execute a GET request against a local API, inspect the status and
response body, then execute a POST request with JSON and verify the
payload received by the server.

------------------------------------------------------------------------

## 6. Phase 2 --- Workflow language (AXL) and DAG engine

**Timeline:** Weeks 3--5\
**Priority:** Critical (core technical feature)\
**Feature coverage:** Feature 5 (PRD 5.1--5.4)

### Objectives

-   Design, specify, and implement AXL, the one small language that
    APIBox uses for templates, assertions, extractions, and conditions.
-   Build a DAG scheduler that runs steps in parallel, with retries,
    failure policies, deadlines, and cycle detection.
-   Prove both with a conformance table and a race-clean parallel test
    suite against local servers.

### Work items

#### 1. Specification and conformance harness (test-first)

-   Write the grammar and semantics reference (`docs/language.md`).
-   Define the conformance case format: ID, input, context JSON, and
    either the expected value or the expected error (kind, line,
    column).
-   Build the table-driven conformance runner and the generator that
    renders the table into the docs.
-   Write the initial cases for every construct, both success and
    error, before implementing them.

#### 2. Lexer

-   Template mode and expression mode, switching at `{{` and `}}`.
-   Tokens for identifiers, keywords, exact number text, strings with
    escapes, durations, byte sizes, operators, and delimiters.
-   Positions (file, line, column) on every token.

#### 3. Parser

-   Pratt parser implementing the PRD precedence table.
-   AST nodes: literal, list, identifier, member, index, call, unary,
    binary, template.
-   Error recovery at `}}` boundaries.
-   Canonical printer for round-trip checks.

#### 4. Checker

-   Scope and namespace resolution (`env.`, `vars.`, `steps.<id>.`, bare
    identifiers by precedence).
-   Built-in name and argument-count validation.
-   Boolean-result checks for conditions and assertions.
-   Ancestor-only `steps.*` references, checked against the graph.
-   Expression length and nesting-depth limits.

#### 5. Evaluator and built-ins

-   Value model (JSON types plus duration and size) with lossless
    numbers.
-   Strict type rules (no string/number conversion; `1 == 1.0`).
-   Short-circuit logic, RE2 `matches`, `in`, and `contains`.
-   Built-ins: `len`, `has`, `default`, `type`, `lower`, `upper`, `trim`,
    `string`, `number`, `uuid`, `now`, `schema_valid`.
-   Per-step memoization of `uuid()` and `now()`.
-   Propagation of the sensitivity flag for secret redaction.
-   Template rendering rules.

#### 6. Fuzzing

-   Go fuzz targets for the lexer and parser.
-   Properties: no panics, and print/re-parse produces the same tree.
-   Seed corpus taken from the conformance table.

#### 7. DAG scheduler

-   Step model and the `StepRunner` interface.
-   Validation: unique IDs, unknown dependencies, Kahn's topological
    sort, DFS cycle-path extraction, ancestor bitsets, limits.
-   Single-coordinator execution with a bounded worker pool, a ready
    queue with declaration-order tie-breaking, and immutable ancestor
    snapshots.
-   `when` conditions and skip propagation.
-   Failure policies: `stop` (cancel in-flight) and `continue` (skip
    descendants).
-   Retries: bounded attempts, exponential backoff with jitter,
    failure-class eligibility, POST and PATCH excluded unless the step
    opts in, and cancellable backoff.
-   Workflow deadline and per-step timeouts.
-   Observer hooks for verification.

#### 8. Workflow definition and HTTP runner

-   Versioned workflow YAML (`version: 1`) loader with positions mapped
    to YAML line and column.
-   Detection of unquoted `{{` values, with a fix suggestion.
-   An HTTP `StepRunner` that renders AXL templates into a request,
    executes it through the Phase 1 engine, evaluates assertions, and
    performs extractions.
-   `apibox workflow run <file>` and `apibox workflow check <file>`.

#### 9. Concurrency verification suite

-   `httptest` servers with injected latency, failures, and request
    counters.
-   Tests that prove:
    -   peak concurrency stays at or below the limit
    -   dependency ordering is respected
    -   retry counts are exact
    -   POST is not retried by default
    -   `stop` cancels in-flight requests
    -   `continue` skips only descendants
    -   deadlines are enforced
-   A determinism test: at least 100 runs with randomized latency must
    produce identical results.
-   A goroutine-leak check after every run.
-   All of the above runs under `go test -race` in CI.

### Deliverables

-   `internal/lang`: lexer, parser, checker, evaluator, and built-ins.
-   Conformance table and generated language reference.
-   Lexer and parser fuzz targets.
-   `internal/dag`: validated, race-free parallel scheduler.
-   Workflow YAML loader, HTTP step runner, and `workflow run` and
    `workflow check` commands.
-   Concurrency verification suite.

### Exit criteria

-   The conformance table passes in full, with success and error cases
    for every construct.
-   Fuzzing finds no panics in a sustained run (at least 10 minutes in
    CI or locally).
-   Invalid expressions, unknown dependencies, and cycles are rejected
    before any request is sent, with a position or cycle path.
-   The concurrency suite passes under `-race`, and results are
    identical across 100+ randomized runs.
-   Retries are bounded, and non-idempotent requests are not retried by
    default.
-   An extracted value from one step is used by a dependent step.

### Demo scenario

1.  Run the conformance table.
2.  Run `workflow check` on a workflow that contains a cycle and show
    the reported cycle path.
3.  Run a 10-step workflow with two parallel branches against local
    servers under the race detector. It registers a user, logs in,
    fetches the profile using the extracted ID and token, and retries a
    deliberately flaky GET.
4.  Run the same workflow 100 times and show identical reports.

------------------------------------------------------------------------

## 7. Phase 3 --- Workspaces, collections, environments, authentication, and TUI foundation

**Timeline:** Weeks 6--7\
**Priority:** Critical\
**Feature coverage:** Features 2, 3, and initial part of Feature 8

### Objectives

Make APIBox useful as a persistent local API development environment,
with all dynamic values evaluated by AXL.

### Work items

#### 1. Workspace management

-   Implement workspace initialization.
-   Register and list workspaces.
-   Add active workspace selection.
-   Define `apibox.yaml`.
-   Establish workspace validation.
-   Define global application data directory.

#### 2. SQLite persistence

-   Add SQLite driver.
-   Create versioned migrations.
-   Implement SQLC generation.
-   Add repositories for workspace and collection metadata.
-   Enable foreign keys.
-   Configure WAL where appropriate.
-   Add transaction handling.
-   Test migration and recovery behavior.

#### 3. Collections and folders

-   Create, list, inspect, update, and delete collections.
-   Support nested folders.
-   Save request definitions. Their templates are AXL, checked on save.
-   Add collection-level defaults.
-   Define portable collection YAML schema.
-   Validate imports and writes.
-   Allow workflow steps to reference saved requests (`ref:`).

#### 4. Environments and variables (on AXL)

-   Create and select environments.
-   Build the AXL scope chain in the documented precedence order.
-   Support built-in variables.
-   Report missing variables through the AXL checker, with positions.
-   Mark secret-backed values sensitive so they are redacted
    everywhere.

#### 5. Authentication

-   Implement Basic Auth.
-   Implement Bearer Token.
-   Implement API Key.
-   Add JWT inspection.
-   Establish credential-store interface.
-   Integrate OS credential storage where available.
-   Add OAuth subsystem design and initial supported flows as scope
    permits.

#### 6. History

-   Persist execution metadata.
-   Add history filters.
-   Add inspect and re-run commands.
-   Implement retention and clearing.
-   Ensure sensitive request data is excluded by default.

#### 7. TUI foundation

-   Add Bubble Tea and Lip Gloss.
-   Build workspace and collection navigation.
-   Add request selection.
-   Add initial request editor.
-   Add response viewer.
-   Connect the TUI to shared application services.

### Deliverables

-   Persistent local workspace.
-   SQLite database and migrations.
-   Portable collection and environment files.
-   Environment scopes on AXL.
-   Common authentication methods.
-   Request history.
-   Initial interactive TUI.

### Exit criteria

-   Workspace can be initialized and reopened.
-   Collections and requests persist correctly.
-   Environment selection changes resolved request values.
-   Secrets are not printed or exported by default, including values
    derived from them through AXL.
-   History can be searched and inspected.
-   CLI and TUI execute requests through the same service.

### Demo scenario

Create a workspace, define a development environment, save a login
request in a collection, execute it, and inspect its response in the
TUI.

------------------------------------------------------------------------

## 8. Phase 4 --- Automated testing and workflow integration

**Timeline:** Weeks 8--9\
**Priority:** High\
**Feature coverage:** Feature 4, and integration of Feature 5

### Objectives

Turn APIBox from an API client into a repeatable API testing and
automation environment, using the Phase 2 language and scheduler.

### Work items

#### 1. Assertions on AXL

-   Express every PRD assertion type as an AXL boolean expression.
-   Add JSON Schema validation (`schema_valid`), with schemas loaded and
    checked at load time.
-   Add safe expected/actual reporting by decomposing failed binary
    expressions.

#### 2. Test runner

-   Validate test definitions.
-   Execute individual request tests.
-   Execute collection tests. A collection run is scheduled by the DAG
    engine.
-   Support test suites.
-   Aggregate passed, failed, skipped, and errored assertions.
-   Add non-zero exit codes for failures.
-   Generate JSON reports.
-   Generate JUnit XML reports.

#### 3. Workflow integration

-   Workflows invoke saved collection requests with environment scopes.
-   Setup and teardown steps.
-   Link execution IDs across history, test results, and workflow
    reports.
-   Show workflow runs in the TUI.

### Deliverables

-   Assertion engine on AXL.
-   Collection test runner.
-   JSON and JUnit reports.
-   End-to-end request chaining across collections, environments, and
    workflows.
-   Workflow execution reports.

### Exit criteria

-   Tests run consistently from CLI.
-   Failed assertions return non-zero exit codes.
-   A workflow built from saved collection requests chains values
    end-to-end.
-   Integration tests cover complete workflows.

### Demo scenario

Run a collection test suite and a workflow that registers a user,
extracts the user ID, authenticates, fetches the profile, and validates
the response, then export JUnit results.

------------------------------------------------------------------------

## 9. Phase 5 --- API specifications and interoperability

**Timeline:** Weeks 10--11\
**Priority:** High\
**Feature coverage:** Feature 7, and diagnostic refinements from Feature
1

### Objectives

Allow developers to bring existing API definitions into APIBox and use
them as a basis for requests and validation.

### Work items

#### 1. OpenAPI support

-   Select and integrate a maintained OpenAPI parser.
-   Support agreed OpenAPI 3.x versions.
-   Validate specification documents.
-   Enumerate operations, parameters, request bodies, responses, and
    security schemes.
-   Generate collection requests from operations.
-   Map documented schemas to response validation.
-   Report unsupported specification constructs.

#### 2. Postman import

-   Define supported Postman collection versions.
-   Parse collection hierarchy.
-   Convert methods, URLs, headers, bodies, and supported
    authentication.
-   Convert supported variables to AXL references.
-   Warn about unsupported scripts and behaviors.
-   Validate imported collections before persistence.

#### 3. Export

-   Export native YAML.
-   Export JSON.
-   Export supported Postman-compatible collection format.
-   Add documentation generation from collections.
-   Omit secrets by default.

#### 4. Diagnostics improvements

-   Improve timing presentation.
-   Add redirect-chain inspection.
-   Add connection reuse information where available.
-   Add response metadata and size.
-   Improve error explanations.

### Deliverables

-   OpenAPI importer.
-   Collection generation from OpenAPI operations.
-   Supported Postman importer.
-   Native export.
-   Collection documentation output.
-   Improved diagnostics.

### Exit criteria

-   Valid supported OpenAPI files import successfully.
-   Invalid specifications return actionable validation errors.
-   Generated collections contain supported operations.
-   Postman import reports unsupported features rather than silently
    discarding them.
-   Exported collections can be re-imported without losing supported
    data.
-   Secrets are excluded from exports by default.

### Demo scenario

Import an OpenAPI specification, generate a collection, select a
development environment, execute an endpoint, and validate the response
against the documented schema.

------------------------------------------------------------------------

## 10. Phase 6 --- Performance testing, extensibility, and hardening

**Timeline:** Weeks 12--13\
**Priority:** High for performance engine; controlled scope for plugin
runtime\
**Feature coverage:** Feature 6 and advanced Feature 8

### Objectives

Add controlled load generation, complete extension foundations, and
harden security and resource management.

### Work items

#### 1. Performance engine

-   Define benchmark configuration.
-   Implement bounded worker pool.
-   Implement total-request mode.
-   Implement duration mode if stable.
-   Implement concurrency limits.
-   Implement optional request-rate control.
-   Add warm-up configuration.
-   Collect latency measurements.
-   Calculate P50, P90, P95, and P99.
-   Collect status distribution and transport errors.
-   Track throughput and data transfer.
-   Implement cancellation.
-   Generate JSON and human-readable reports.
-   Warn users before high-volume external tests.

#### 2. Plugin foundations

-   Finalize internal extension interfaces, including the AXL built-in
    function table.
-   Add extension registration.
-   Add capability metadata.
-   Add version compatibility checks.
-   Document plugin API contracts.
-   Prototype subprocess JSON-RPC or standard-I/O execution.
-   Do not enable unrestricted plugin access to credentials.
-   Defer marketplace and automatic remote installation.

#### 3. Security hardening

-   Review secret storage on each supported OS.
-   Review redirect credential handling.
-   Review TLS configuration.
-   Test redaction in CLI, TUI, history, and reports, including values
    derived from secrets through AXL.
-   Add resource limits.
-   Audit workflow parsing and execution, with extended fuzzing of the
    lexer and parser.
-   Review import handling.
-   Add dependency vulnerability checks.

#### 4. Performance and reliability

-   Benchmark CLI startup.
-   Benchmark AXL check and evaluation on large workflows.
-   Profile memory usage.
-   Test large response handling.
-   Test high-concurrency cancellation.
-   Run race detector.
-   Inspect SQLite contention.
-   Fix critical bottlenecks.

### Deliverables

-   Performance testing command.
-   Latency percentile reports.
-   Bounded concurrency engine.
-   Internal plugin interfaces.
-   Plugin compatibility metadata.
-   Security review and hardening fixes.
-   Advanced diagnostics.

### Exit criteria

-   Benchmark worker count is bounded.
-   Cancellation terminates the benchmark cleanly.
-   Percentiles are calculated using a documented method.
-   Reports include workload configuration.
-   Plugin interfaces are documented and versioned.
-   No plugin receives implicit unrestricted secret access.
-   Security and race tests pass.

### Demo scenario

Run a bounded benchmark against a local test server, inspect latency
percentiles and error distribution, then run a test suite and export its
results.

------------------------------------------------------------------------

## 11. Phase 7 --- Stabilization, packaging, documentation, and v1.0

**Timeline:** Weeks 14--15\
**Priority:** Release-critical\
**Feature coverage:** All eight feature areas

### Objectives

Convert the feature-complete release candidate into a stable,
installable, documented product.

### Work items

#### 1. Functional stabilization

-   Run all end-to-end scenarios.
-   Fix critical and high-severity defects.
-   Verify data migration behavior.
-   Verify import/export round trips.
-   Verify cancellation and timeout behavior.
-   Verify CLI/TUI consistency.
-   Verify secret redaction.
-   Re-run the full conformance table and concurrency suite on all
    platforms.

#### 2. Cross-platform verification

-   Build Linux AMD64 and ARM64.
-   Build Windows targets.
-   Build macOS AMD64 and ARM64.
-   Verify platform-specific credential providers.
-   Verify filesystem path behavior.
-   Verify terminal behavior and fallback output.

#### 3. Packaging

-   Embed version, commit, and build date.
-   Produce release binaries.
-   Generate checksums.
-   Document installation.
-   Add shell completion where practical.
-   Document upgrade and migration behavior.

#### 4. Documentation

-   Complete README.
-   Write installation guide.
-   Write quick start.
-   Document all public commands.
-   Publish the AXL language reference, generated from the conformance
    table.
-   Document collection and environment YAML.
-   Document test assertions.
-   Document workflows, scheduling, retries, and failure policies.
-   Document OpenAPI and Postman support.
-   Document security and credential storage.
-   Document benchmark interpretation.
-   Document architecture and contribution workflow.

#### 5. Release

-   Freeze v1.0 scope.
-   Tag release candidate.
-   Run CI and acceptance checklist.
-   Resolve release-blocking defects.
-   Publish v1.0 artifacts.
-   Publish changelog and known limitations.

### Deliverables

-   APIBox v1.0 native binaries.
-   Complete documentation.
-   Cross-platform build verification.
-   Release notes and checksums.
-   Stable CLI command, configuration, and language references.

### Exit criteria

-   All v1.0 acceptance criteria in `PRD.md` pass.
-   Critical end-to-end tests pass.
-   No known critical security or data-integrity defects remain.
-   Supported platform builds are available.
-   Installation and upgrade instructions are verified.
-   Known limitations are documented.

### Demo scenario

A new user installs APIBox, initializes a workspace, imports an API
specification, configures an environment, executes requests, runs tests
and a parallel workflow, performs a local benchmark, and exports a
report.

------------------------------------------------------------------------

## 12. Feature-to-phase traceability

| Feature | P1 | P2 | P3 | P4 | P5 | P6 | P7 |
|---------|----|----|----|----|----|----|----|
| 1. HTTP engine and diagnostics | Core | Step runner | Refinement | Reuse | Advanced diagnostics | Hardening | Stabilization |
| 2. Workspace and collections | --- | --- | Core | Test integration | Import/export | Hardening | Stabilization |
| 3. Authentication | Basic transport hooks | Sensitive values | Core | Workflow reuse | Spec mapping | Security review | Stabilization |
| 4. Automated testing | --- | AXL assertions | Test-ready models | Core | Schema integration | Performance tests | Stabilization |
| 5. Workflow language and DAG engine | Failure classes | **Core** | Environment scopes | Integration | Interoperability | Fuzzing and hardening | Stabilization |
| 6. Performance testing | --- | --- | --- | --- | Design validation | Core | Stabilization |
| 7. Specifications | --- | --- | --- | --- | Core | Hardening | Stabilization |
| 8. TUI, observability, extensibility | Initial logs | Observer hooks | TUI foundation | Test and workflow views | Diagnostics | Plugin foundations | Completion |

## 13. Milestone dependencies

``` text
Phase 1: HTTP foundation
       |
       v
Phase 2: Workflow language (AXL) and DAG engine
       |
       v
Phase 3: Workspaces, collections, environments, auth, TUI
       |
       v
Phase 4: Testing and workflow integration
       |
       v
Phase 5: Specifications and interoperability
       |
       v
Phase 6: Performance and extensibility
       |
       v
Phase 7: Stabilization and release
```

Some work can run in parallel, but the following dependencies should be
respected:

-   The language (lexer, parser, checker, evaluator) can start in Phase
    1, because it has no HTTP dependency.
-   The DAG scheduler depends only on the language and the `StepRunner`
    interface. Its tests can use a fake runner before the HTTP runner
    exists.
-   Collections, environments, and assertions depend on a stable AXL
    grammar and checker.
-   Request chaining depends on the scheduler and on extraction
    semantics.
-   OpenAPI collection generation depends on collection schemas.
-   Performance testing depends on stable transport configuration and
    metrics.
-   Plugin execution depends on stable extension interfaces and security
    boundaries.
-   Release packaging depends on configuration and migration stability.

## 14. Prioritization framework

Use three priority levels:

-   **P0 --- Release foundation:** required for a usable and reliable
    APIBox.
-   **P1 --- Major capability:** required for the intended complete API
    development workflow.
-   **P2 --- Advanced capability:** valuable, but may be deferred if it
    threatens reliability or release quality.

### P0

-   HTTP request execution.
-   **AXL language: lexer, parser, checker, evaluator, conformance
    table.**
-   **DAG scheduler: parallel execution, retries, failure policies,
    cycle detection, race-clean verification suite.**
-   Workspace and collection management.
-   Environments and variables.
-   Common authentication.
-   Request history.
-   Core TUI.
-   Automated assertions.
-   Request chaining.
-   Security and redaction.

### P1

-   JSON Schema validation.
-   OpenAPI import and collection generation.
-   Postman collection import.
-   JUnit reports.
-   Advanced diagnostics.
-   Import/export improvements.

### P2

-   Performance testing.
-   Third-party plugin execution.
-   Advanced OAuth provider support.
-   Additional exporters.
-   Advanced scripting, if justified. This would be separate from AXL,
    which stays an expression language.

The release definition should distinguish between a feature being
present and being production-ready. For example, an internal plugin
interface does not mean third-party plugin execution is ready.

## 15. Risk management and scope control

| Risk | Early warning | Response |
|------|---------------|----------|
| HTTP engine complexity | Transport edge cases remain unstable | Reduce feature scope; focus on common behavior |
| AXL grows into a scripting language | Requests for loops, assignment, or user-defined functions | Grammar frozen by ADR 0011; route requests to post-v1 |
| Language semantics drift | Behavior changes without a conformance case | Every change starts with a conformance case; the table is normative |
| Parallel execution is nondeterministic or racy | Flaky scheduler tests; race reports | Single-coordinator design, ancestor-only data flow, 100-run determinism test |
| Phase 2 overruns | Checker or scheduler incomplete by week 5 | Cut `matches`, arithmetic, and extended fuzzing first; keep the scheduler and race suite intact |
| YAML quoting confuses users | `{{` values parsed as YAML maps | Loader detects it and suggests quoting; documented examples |
| TUI consumes too much time | Core workflows only work in TUI | Prioritize CLI and shared services |
| YAML schema changes frequently | Existing examples break repeatedly | Version schemas and add migration tests |
| OAuth scope expands | Provider-specific complexity dominates | Deliver common flows incrementally |
| OpenAPI compatibility expands | Unsupported specification features accumulate | Publish explicit support matrix |
| Benchmarking creates unsafe load | Unbounded concurrency or unclear limits | Enforce defaults, caps, and warnings |
| Plugin system delays release | Runtime security remains unresolved | Ship internal interfaces; defer external runtime |
| Solo development capacity is exceeded | Phase exits repeatedly slip | Re-estimate and defer P2 work |

## 16. Release gate checklist

### Product

-   [ ] All P0 requirements implemented.
-   [ ] All committed P1 requirements implemented or explicitly
    deferred.
-   [ ] Known limitations documented.
-   [ ] CLI command reference complete.
-   [ ] AXL language reference generated from the conformance table.
-   [ ] TUI keyboard guide complete.

### Engineering

-   [ ] Unit tests pass.
-   [ ] AXL conformance table passes in full.
-   [ ] Lexer and parser fuzzing finds no panics.
-   [ ] Scheduler concurrency suite passes under `-race`, with
    deterministic results across repeated runs.
-   [ ] Integration tests pass.
-   [ ] Critical end-to-end tests pass.
-   [ ] Race-sensitive tests pass.
-   [ ] Static checks pass.
-   [ ] Cross-platform builds pass.
-   [ ] Database migration tests pass.

### Security

-   [ ] TLS verification enabled by default.
-   [ ] Secrets redacted in output and logs, including AXL-derived
    values.
-   [ ] Export behavior excludes secrets by default.
-   [ ] Credential storage behavior documented.
-   [ ] Workflow and plugin boundaries reviewed.
-   [ ] Benchmark resource limits enforced.

### Release

-   [ ] Version metadata embedded.
-   [ ] Checksums generated.
-   [ ] Installation instructions verified.
-   [ ] Changelog prepared.
-   [ ] Release artifacts tested.

## 17. Post-v1.0 opportunities

These are explicitly outside the initial release commitment:

-   Optional local web dashboard.
-   API mocking and local mock server.
-   GraphQL support.
-   WebSocket testing.
-   gRPC support.
-   Advanced scripting runtime with sandboxing.
-   Distributed load generation.
-   Team-shared collection workflows.
-   Additional specification and test-report formats.
-   Plugin registry and signing model.
-   An AXL language server (editor diagnostics and completion).

These should be considered only after real usage reveals which
capabilities offer the most value.

------------------------------------------------------------------------

## 18. Final roadmap recommendation

The most important outcome is not to finish fifteen weeks of tasks at
any cost. It is to produce a dependable Go application with a coherent
architecture.

The recommended sequence is:

1.  Make HTTP execution reliable.
2.  Build and prove the language and the scheduler.
3.  Make requests reusable through workspaces and collections on top
    of them.
4.  Make API behavior testable and automatable end-to-end.
5.  Make existing API specifications interoperable.
6.  Add performance and extension capabilities.
7.  Stabilize, document, package, and release.

**Definition of completion:** A developer can install APIBox locally,
manage a real API project, execute and debug requests, run repeatable
tests and parallel workflows, inspect performance, and export portable
project artifacts without depending on APIBox cloud services.

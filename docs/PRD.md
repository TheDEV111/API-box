# APIBox --- Product Requirements Document

**Version:** 1.0\
**Status:** Product baseline for implementation\
**Date:** December 2026\
**Product type:** Local-first API development, testing, debugging, and
performance toolkit\
**Primary language:** Go

------------------------------------------------------------------------

## 1. Executive summary

APIBox is a local-first, terminal-native API development toolkit. It
brings together HTTP request execution, request collections, environment
management, authentication, automated assertions, request chaining,
workflow execution, API specification interoperability, diagnostics, and
controlled performance testing.

APIBox is designed for developers who want a dependable API workflow
without relying on a hosted service, account, or remote database. Its
primary interfaces are:

1.  **CLI:** composable commands suitable for interactive use, scripts,
    and CI.
2.  **TUI:** an interactive terminal workspace for browsing collections,
    editing requests, inspecting responses, and running tests.
3.  **Configuration-driven execution:** portable YAML definitions that
    can be reviewed, version-controlled, and executed consistently.

The product uses one shared application and domain layer. CLI commands,
TUI screens, automated tests, and workflow execution must not implement
separate HTTP behavior.

APIBox is a modular monolith, not a distributed service. The initial
product is intentionally local-only. It may contact APIs selected by the
user, but it does not require APIBox-operated cloud infrastructure.

### Product promise

> Design, execute, inspect, test, and measure APIs from one local
> developer workspace.

## 2. Product vision and positioning

### 2.1 Vision

Make APIBox a reliable, extensible API engineering environment that
gives developers control over their complete API testing workflow from
the terminal.

### 2.2 Positioning

APIBox combines capabilities commonly spread across an API client, test
runner, workflow utility, API specification tool, and lightweight
performance tester.

It is not intended to reproduce every feature of a large graphical API
platform. It prioritizes:

-   Fast local execution.
-   Reproducible request definitions.
-   Strong automation and scripting ergonomics.
-   Transparent diagnostics.
-   Safe handling of credentials.
-   Portable project files.
-   A clear, testable Go architecture.

### 2.3 Product principles

1.  **Local-first:** user data and project configuration remain on the
    user's machine by default.
2.  **One execution engine:** CLI, TUI, tests, and workflows share the
    same request and response semantics.
3.  **Explicit behavior:** timeouts, redirects, retries, variable
    precedence, and failure handling are documented and predictable.
4.  **Safe defaults:** TLS verification remains enabled; secrets are
    redacted; concurrency is bounded.
5.  **Portable definitions:** collections and workflows can be stored as
    human-readable files.
6.  **Composable output:** commands support machine-readable output and
    meaningful exit codes.
7.  **Incremental complexity:** advanced scripting and plugins must not
    compromise the core product.
8.  **Testability:** domain and application logic remain independent of
    terminal rendering and network side effects.

## 3. Problem statement

API development commonly involves multiple disconnected tools and
manually maintained artifacts. A developer may use one tool to send
requests, another to run assertions, scripts to chain calls, a separate
utility to inspect timing, and files or environment variables to manage
configuration.

This fragmentation causes:

-   Repeated configuration of the same endpoints and credentials.
-   Inconsistent request behavior across manual and automated testing.
-   Fragile scripts that duplicate request construction.
-   Poor visibility into transport and timing failures.
-   Difficulty sharing reproducible test scenarios.
-   Accidental exposure of secrets in logs, shell history, or version
    control.

APIBox addresses these problems by providing a consistent local
workspace and shared execution engine.

## 4. Goals, non-goals, and success criteria

### 4.1 Product goals

APIBox must:

-   Execute common HTTP requests reliably.
-   Organize saved requests into collections and folders.
-   Support named environments and scoped variables.
-   Support common authentication schemes.
-   Persist useful local history without silently retaining sensitive
    data.
-   Run declarative API assertions and test suites.
-   Chain requests through extracted response values.
-   Execute deterministic workflows with dependency and failure
    handling.
-   Import OpenAPI definitions and common Postman collections.
-   Provide useful request timing and transport diagnostics.
-   Offer a bounded, controlled HTTP benchmarking mode.
-   Provide a keyboard-driven TUI.
-   Offer extension points without requiring third-party plugins for
    core functionality.
-   Build as a native executable for supported desktop operating
    systems.

### 4.2 Non-goals for the first major release

The initial release will not include:

-   Hosted collaboration or cloud synchronization.
-   A web-based dashboard.
-   A mobile application.
-   A distributed load-testing fleet.
-   A complete API mocking/server simulation platform.
-   Arbitrary JavaScript execution in request hooks.
-   Unrestricted shell execution from YAML workflows.
-   A public plugin marketplace.
-   Automatic production monitoring or alert delivery.
-   A guarantee that imported Postman scripts can be executed without
    conversion.

### 4.3 Success criteria

The release is successful when:

-   A user can initialize a workspace, create a collection, define an
    environment, execute requests, and inspect results entirely locally.
-   CLI and TUI execution produce equivalent request semantics.
-   A collection can be run as a test suite and produce a
    machine-readable report.
-   A workflow can extract a value from one response and safely use it
    in a later request.
-   OpenAPI and supported Postman collections can be imported with
    validation and clear warnings.
-   Benchmark execution is bounded and reports latency distributions
    accurately.
-   Secrets are excluded from ordinary logs, reports, and exports by
    default.
-   Critical end-to-end scenarios pass on supported operating systems.

## 5. Target users and jobs to be done

  -----------------------------------------------------------------------
  User                                Job to be done
  ----------------------------------- -----------------------------------
  Backend developer                   Exercise endpoints, inspect
                                      failures, and validate behavior
                                      during implementation

  Frontend developer                  Explore endpoints, test payloads,
                                      and obtain realistic response
                                      examples

  QA engineer                         Create repeatable assertions and
                                      regression suites

  DevOps engineer                     Run API checks in scripts and CI
                                      pipelines

  Independent developer               Keep API requests and environments
                                      organized locally

  Student or learner                  Understand HTTP behavior and
                                      practice API testing
  -----------------------------------------------------------------------

### Primary persona

A developer building a local or hosted backend who needs to define a
request once, reuse it manually or in automated tests, extract values
between calls, and inspect failures without moving between multiple
applications.

## 6. Product scope: eight capability areas

The product is organized around eight feature areas. Their delivery
order is defined in `roadmap.md`.

### Feature 1 --- HTTP request engine and diagnostics

The HTTP engine is the foundation for every other feature.

**Functional requirements**

-   Support GET, POST, PUT, PATCH, DELETE, HEAD, and OPTIONS.
-   Support URL query parameters, custom headers, cookies, and request
    bodies.
-   Support JSON, XML, plain text, binary, URL-encoded form, and
    multipart form data.
-   Support file uploads.
-   Support HTTP/1.1 and HTTP/2 through Go's HTTP transport.
-   Support configurable request timeouts and cancellation.
-   Support redirect policies, including a configurable maximum redirect
    count.
-   Support proxy configuration.
-   Support custom CA certificates and client certificates where
    configured.
-   Preserve TLS certificate verification by default.
-   Support response streaming and configurable response-body limits.
-   Expose normalized status, headers, body metadata, and transport
    errors.
-   Distinguish an HTTP response such as 404 or 500 from a failure to
    establish or complete the transport exchange.
-   Provide a verbose diagnostic mode.
-   Capture available timing events, including DNS lookup, connection
    acquisition, TCP connect, TLS handshake, time to first byte, and
    total duration where measurable.

**Request model**

A request definition should represent:

-   Stable identifier.
-   Name and optional description.
-   Method.
-   URL template.
-   Query parameters.
-   Headers.
-   Authentication reference or inline non-secret configuration.
-   Body type and body source.
-   Timeout override.
-   Redirect policy.
-   Optional request-level variables.
-   Optional tests.
-   Metadata such as tags and folder membership.

**Response model**

An execution result should include:

-   Execution identifier.
-   Sanitized request summary.
-   HTTP status code, if received.
-   Response headers.
-   Body bytes or a streaming/body artifact reference.
-   Body size.
-   Content type.
-   Start and completion timestamps.
-   Total duration.
-   Available timing measurements.
-   Redirect information.
-   Transport or decoding error details.
-   Cancellation and timeout state.

**Acceptance criteria**

-   All supported methods can be executed against a local test server.
-   Headers, query values, and bodies are transmitted correctly.
-   Redirects follow the configured policy.
-   Invalid TLS certificates fail by default.
-   A request timeout cancels the underlying request context.
-   Large responses can be streamed or truncated according to
    configuration without unbounded memory use.
-   An HTTP 500 is represented as an HTTP response, not a transport
    error.
-   Diagnostic output does not reveal credentials.

### Feature 2 --- Workspaces, collections, environments, and request history

**Workspaces**

A workspace represents one API project. It has a name, root path,
configuration, and references to collections, environments, workflows,
tests, and specifications.

Commands should support initialization, listing, selection, inspection,
and validation.

**Collections**

Collections group reusable request definitions. A collection may contain
folders, requests, shared headers, authentication defaults, variables,
and test metadata.

Requirements:

-   Create, rename, list, inspect, export, and delete collections.
-   Support nested folders.
-   Preserve request order where order is meaningful.
-   Allow collection-level defaults to be overridden by request-level
    values.
-   Validate collection files before importing or saving.

**Environments**

An environment is a named set of values, such as `development`,
`staging`, or `production`.

Requirements:

-   Create, list, select, update, and delete environments.
-   Support environment variables and secret references.
-   Prevent accidental plaintext export of secrets.
-   Show which environment is active.
-   Resolve variables deterministically.

**Variable precedence**

The default precedence, from lowest to highest, is:

1.  Built-in variables.
2.  Global variables.
3.  Collection variables.
4.  Environment variables.
5.  Request variables.
6.  Runtime variables supplied by a workflow or invocation.

The product must document this order and test it. A variable may be
marked secret; secret values must be redacted from display and logs.

**History**

History stores execution metadata and, when enabled, selected response
details.

Requirements:

-   Search and filter by method, URL, status, collection, and date.
-   Inspect an earlier execution.
-   Re-run a previous request.
-   Configure retention.
-   Clear history.
-   Exclude secrets and sensitive body fields by default.
-   Allow body retention to be disabled or limited.

History should not silently become a credential store or a permanent
archive of potentially sensitive responses.

### Feature 3 --- Authentication and credential management

Supported authentication mechanisms:

-   No authentication.
-   HTTP Basic authentication.
-   Bearer token.
-   API key in header or query parameter.
-   OAuth 2.0 Authorization Code with PKCE.
-   OAuth 2.0 Client Credentials.
-   Supported refresh-token flows.
-   JWT inspection and claim decoding.

**Requirements**

-   Authentication can be defined at collection or request level.
-   More specific request configuration can override collection
    defaults.
-   Tokens can be injected without being printed.
-   OAuth token expiry is tracked.
-   Refresh behavior is explicit and provider-compatible.
-   Credential storage uses an OS-backed secret store where available.
-   The application must explain when secure OS storage is unavailable
    and what fallback is being used.
-   Export operations omit secrets by default and may export named
    placeholders.
-   Redirect behavior must not leak authorization credentials across
    origins.

JWT inspection is informational: APIBox must not imply that decoding a
JWT verifies its signature or establishes trust.

### Feature 4 --- Automated testing and assertions

The test engine validates API behavior through declarative assertions.

**Initial assertion types**

-   Status code equals or belongs to a set.
-   Header exists, equals, or matches a pattern.
-   Response duration is below a threshold.
-   Body contains or does not contain text.
-   JSONPath value equals, differs, exists, or has a particular type.
-   Array length comparisons.
-   JSON Schema validation.
-   Response body size thresholds.

**Test execution**

-   Run one request's tests.
-   Run a collection.
-   Run a named test suite.
-   Support setup and teardown steps within a defined safe execution
    model.
-   Report passed, failed, skipped, and errored assertions.
-   Include expected and actual values where safe.
-   Produce human-readable, JSON, and JUnit XML reports.
-   Return a non-zero exit code when tests fail.

**Test definition example**

``` yaml
name: Get user
request:
  method: GET
  url: "{{base_url}}/users/1"

tests:
  - name: Returns success
    assert:
      status:
        equals: 200

  - name: Includes an ID
    assert:
      json:
        path: "$.id"
        equals: 1

  - name: Responds within threshold
    assert:
      duration:
        less_than: 500ms
```

The exact YAML schema must be versioned. Invalid or unsupported
assertions must fail validation before execution rather than being
silently ignored.

### Feature 5 --- Request chaining and workflow automation

Workflows coordinate multiple requests.

**Requirements**

-   Execute steps sequentially by default.
-   Extract values from response headers and JSON bodies.
-   Pass extracted values into subsequent requests.
-   Define dependencies between steps.
-   Support conditions and explicit failure policies.
-   Support retry policies with bounded attempts and backoff.
-   Support setup and teardown steps.
-   Allow independent steps to run concurrently only when explicitly
    configured and dependency-safe.
-   Apply an overall workflow deadline and per-request timeout.
-   Produce a traceable workflow report.

**Workflow example**

``` yaml
version: 1
name: User lifecycle

steps:
  - id: register
    request:
      method: POST
      url: "{{base_url}}/users"
      body:
        json:
          email: "apibox-test@example.com"
    extract:
      user_id: "$.id"

  - id: fetch
    depends_on: [register]
    request:
      method: GET
      url: "{{base_url}}/users/{{user_id}}"
    assert:
      status:
        equals: 200
```

**Failure policies**

-   `stop`: stop scheduling new steps after a failure.
-   `continue`: continue independent steps and report failures.
-   `retry`: retry the failed step according to its configured policy.

Retries must be conservative. APIBox must not automatically retry
non-idempotent requests unless the user explicitly configures that
behavior.

### Feature 6 --- Performance testing

Performance testing provides controlled, single-machine HTTP load
generation.

**Requirements**

-   Configure total requests or test duration.
-   Configure worker concurrency.
-   Configure request rate where possible.
-   Support warm-up periods.
-   Support bounded response-body handling.
-   Capture latency samples or an appropriate histogram.
-   Report request count, successful exchanges, failed exchanges,
    throughput, bytes transferred, and latency percentiles.
-   Support JSON and human-readable reports.
-   Stop cleanly on cancellation.
-   Warn users before running a substantial test against a non-local
    target.
-   Enforce configurable safety limits.

**Metrics**

-   Requests attempted.
-   HTTP responses received.
-   Transport failures.
-   HTTP status distribution.
-   Requests per second.
-   Bytes per second.
-   P50, P90, P95, and P99 latency.
-   Minimum, maximum, and mean latency.
-   Test duration.

The report must define how success is counted. Receiving an HTTP
response is distinct from receiving a 2xx response; users may configure
acceptable status ranges.

The first release is not a distributed load-testing product. Results are
affected by the local machine, network, operating system, connection
reuse, server behavior, and test configuration.

### Feature 7 --- API specification and interoperability

**OpenAPI**

-   Import supported OpenAPI 3.x documents.
-   Validate document structure.
-   Enumerate paths, methods, parameters, request bodies, responses, and
    security schemes.
-   Generate collections from operations.
-   Validate observed responses against documented schemas where
    supported.
-   Report unsupported specification features clearly.

**Postman interoperability**

-   Import supported Postman Collection formats.
-   Preserve names, folders, methods, URLs, headers, bodies, and
    supported variables.
-   Convert supported authentication settings.
-   Report scripts or features that cannot be converted.
-   Export APIBox collections to a documented portable format.
-   Do not claim full Postman runtime compatibility.

**Documentation**

APIBox may generate Markdown or other static documentation from
collection definitions. Generated output must identify its source
collection and generation version.

### Feature 8 --- Interactive TUI, observability, and extensibility

This feature area completes the developer experience.

**TUI**

The TUI should provide:

-   Workspace and collection navigation.
-   Request selection and editing.
-   Method and URL controls.
-   Query parameter and header editing.
-   Body editing or external-editor integration.
-   Environment selection.
-   Authentication selection.
-   Request execution.
-   Response inspection.
-   Test result inspection.
-   History browsing.
-   Keyboard shortcuts and help.

The TUI is a client of application services. It must not contain its own
HTTP implementation or persistence rules.

**Observability**

-   Structured logs with configurable verbosity.
-   Sanitized request diagnostics.
-   Timing information.
-   Clear error categories.
-   Optional local log files.
-   Correlation/execution IDs to connect a request with tests and
    workflow runs.

**Plugin architecture**

The architecture should define extension interfaces early, but
third-party plugin installation and execution can be delivered after
core stability.

Potential extension points:

-   Authentication providers.
-   Assertion types.
-   Request processors.
-   Response processors.
-   Report exporters.
-   Specification adapters.

Recommended evolution:

1.  Built-in Go interfaces for internal modularity.
2.  Versioned subprocess plugins using JSON-RPC or a documented
    standard-I/O protocol.
3.  Consider WASM only if a compelling portability and isolation
    requirement emerges.

Avoid using Go's native `plugin` package as the primary cross-platform
extension mechanism. Third-party plugins must have explicit capabilities
and must not receive unrestricted access to credentials.

## 7. User experience and interaction requirements

### 7.1 CLI interaction

The CLI must be scriptable, predictable, and consistent.

Example commands:

``` bash
# Workspace
apibox init payments-api
apibox project list
apibox project use payments-api

# Requests
apibox get https://api.example.com/users
apibox post https://api.example.com/users \
  --json '{"name":"Ada"}'

# Collections
apibox collection create Users
apibox collection list
apibox collection run Users

# Environments
apibox env create development
apibox env use development
apibox env list

# Testing and workflows
apibox test Users
apibox workflow run user-lifecycle

# Diagnostics and performance
apibox history
apibox inspect last
apibox bench https://localhost:8080/health --requests 500
```

The command surface may evolve during implementation. Commands must be
documented and must not have surprising destructive side effects.

### 7.2 Output modes

-   **Human:** readable tables, summaries, and formatted bodies.
-   **JSON:** stable machine-readable output for scripts.
-   **Quiet:** only essential output and errors.

Color must be disabled when output is piped or when `--no-color` is
supplied, unless explicitly overridden.

### 7.3 Exit codes

Proposed stable exit-code contract:

    Code Meaning
  ------ ----------------------------------------------------------------
       0 Command completed successfully
       1 General application failure
       2 Invalid command or arguments
       3 Configuration or validation failure
       4 Request transport failure
       5 Test assertion failure
       6 Workflow failure
       7 Import or export failure
       8 Benchmark execution failure or invalid benchmark configuration

When a command encounters multiple failure categories, the documentation
must define which code takes precedence. Machine-readable output should
include a structured error code in addition to the process exit code.

## 8. Data and configuration requirements

### 8.1 Source of truth

Portable YAML files are the preferred source of truth for workspace
definitions that developers may version-control. SQLite stores indexed
application state, history, and execution metadata. APIBox must document
how file definitions are loaded, validated, and synchronized with the
local database.

### 8.2 Suggested workspace layout

``` text
my-api/
├── apibox.yaml
├── collections/
│   ├── auth.yaml
│   └── users.yaml
├── environments/
│   ├── development.yaml
│   └── staging.yaml
├── workflows/
│   └── user-lifecycle.yaml
├── tests/
├── specs/
│   └── openapi.yaml
└── reports/
```

The global database should normally reside in the operating system's
application data directory, not in the project repository. A
project-local database mode may be considered later for fully portable
isolated workspaces.

### 8.3 Data integrity

-   Use versioned migrations.
-   Enable SQLite foreign keys.
-   Use transactions for multi-record operations.
-   Use appropriate indexes.
-   Use WAL mode where suitable.
-   Validate imports before applying changes.
-   Back up or preserve existing data before destructive migrations.
-   Handle interrupted writes safely.
-   Provide database integrity diagnostics.

### 8.4 Configuration precedence

Configuration precedence should be deterministic and documented. A
proposed order from lowest to highest is:

1.  Built-in defaults.
2.  User configuration file.
3.  Workspace configuration.
4.  Environment variables.
5.  Explicit command-line flags.

Secrets referenced by configuration must be resolved through the
credential provider or environment, not embedded in ordinary project
files.

## 9. Security, privacy, and safety requirements

### 9.1 Secret handling

-   Use OS-backed credential storage where available.
-   Never print secrets by default.
-   Redact authorization headers, cookies, tokens, passwords, and
    configured sensitive fields.
-   Exclude secrets from exports by default.
-   Do not persist request or response bodies in history by default
    unless explicitly enabled.
-   Make secret-storage fallback behavior visible to the user.

### 9.2 Transport security

-   TLS verification is enabled by default.
-   Custom CA and client certificates require explicit configuration.
-   Insecure TLS mode must require an explicit opt-in and produce a
    warning.
-   Authorization headers must not be forwarded across origins without a
    deliberate, safe policy.
-   Redirect limits must prevent loops.
-   Proxy credentials must be redacted.

### 9.3 Resource safety

-   Bound worker concurrency.
-   Set configurable timeouts.
-   Limit or stream response bodies.
-   Limit workflow depth and step count.
-   Bound retries.
-   Handle cancellation.
-   Avoid unbounded queues.
-   Warn before high-volume benchmark runs.

### 9.4 Local-first privacy

APIBox must not transmit telemetry, workspace content, credentials, or
usage data to an APIBox-operated service. Any future opt-in telemetry
must be separately specified, disabled by default, and documented.

## 10. Non-functional requirements

  -----------------------------------------------------------------------
  Category                            Requirement
  ----------------------------------- -----------------------------------
  Performance                         Low startup and request-preparation
                                      overhead

  Memory                              Bounded memory for large responses
                                      and concurrent workloads

  Reliability                         Graceful handling of transport,
                                      storage, and parsing failures

  Portability                         Linux, Windows, and macOS

  Security                            Safe TLS defaults and protected
                                      credentials

  Maintainability                     Modular packages and clear
                                      dependency direction

  Testability                         Unit, integration, race, and
                                      end-to-end testing

  Usability                           Consistent CLI/TUI semantics and
                                      actionable errors

  Offline behavior                    Local management features work
                                      without internet

  Interoperability                    Versioned YAML/JSON formats and
                                      supported OpenAPI/Postman imports
  -----------------------------------------------------------------------

### 10.1 Initial performance targets

These are engineering targets to validate, not guarantees:

-   CLI startup: under 100 ms on a reference development machine.
-   Local configuration load: under 100 ms for a typical workspace.
-   Request-preparation overhead: under 10 ms for a typical request,
    excluding network time.
-   TUI startup: under 200 ms on a reference development machine.
-   SQLite metadata lookup: under 50 ms for typical indexed queries.

Network latency is outside APIBox's direct control. Benchmarks must
record their environment and configuration.

## 11. Testing and quality strategy

### Unit tests

Test request construction, variable precedence, auth injection,
redaction, assertions, workflow dependency resolution, serialization,
configuration validation, and database repositories.

### Integration tests

Use local test servers and temporary SQLite databases to verify real
HTTP transport behavior, redirects, TLS, timeouts, streaming,
authentication, persistence, imports, and exports.

### End-to-end tests

Cover complete user journeys:

1.  Initialize workspace.
2.  Create environment.
3.  Create collection and request.
4.  Execute request.
5.  Save and inspect history.
6.  Extract a response value.
7.  Execute a dependent request.
8.  Run assertions.
9.  Run a workflow.
10. Generate a report.
11. Export collection.

### Quality gates

-   `gofmt` and formatting checks.
-   `go vet`.
-   Static analysis/linting.
-   Unit tests.
-   Integration tests.
-   Race detector on concurrency-sensitive packages.
-   Cross-platform build checks.
-   Dependency vulnerability review.
-   Secret-redaction tests.
-   Documentation checks for public commands.

Core packages should aim for at least 85% meaningful test coverage, but
coverage percentage must not replace scenario-based testing.

## 12. Release acceptance criteria

APIBox v1.0 is ready when:

-   Core HTTP methods and body types work.
-   TLS verification, timeouts, cancellation, and redirects behave as
    documented.
-   Workspaces, collections, environments, and history persist
    correctly.
-   CLI and TUI share application services.
-   Authentication secrets are protected and redacted.
-   Automated assertions and reports work.
-   Request chaining and workflow failure policies work.
-   OpenAPI and supported Postman imports validate and report
    unsupported features.
-   Performance tests use bounded concurrency and report defined
    metrics.
-   The extension interfaces are documented and internal modules use
    them where appropriate.
-   Critical end-to-end tests pass.
-   Supported platform builds and installation instructions are
    available.
-   User and contributor documentation is complete.

## 13. Risks and mitigations

  -----------------------------------------------------------------------
  Risk                                Mitigation
  ----------------------------------- -----------------------------------
  Scope becomes too large             Deliver the eight feature areas in
                                      dependency order

  CLI and TUI behavior diverges       Shared application services and
                                      contract tests

  Secrets leak into output            Central redaction layer and
                                      security tests

  Large responses exhaust memory      Streaming, limits, and bounded
                                      buffers

  Benchmarking overloads targets      Explicit limits, warnings,
                                      cancellation

  Workflow retries cause duplicate    No automatic retry of
  writes                              non-idempotent operations by
                                      default

  Imported formats contain            Validation and conversion warnings
  unsupported features                

  Plugin code compromises security    Delay third-party execution; use
                                      capability-limited subprocess model

  SQLite contention                   Centralized repository access,
                                      transactions, WAL where appropriate

  Cross-platform behavior differs     CI build and test matrix
  -----------------------------------------------------------------------

## 14. Open product decisions

The following details should be resolved during implementation planning,
not guessed silently:

-   Exact OpenAPI parser and supported 3.x versions.
-   Exact JSONPath and JSON Schema implementation.
-   Secure credential fallback on headless Linux systems.
-   Whether collection files are authoritative or synchronized
    bidirectionally with SQLite.
-   Exact YAML schema versioning and migration policy.
-   Whether a future scripting runtime is needed.
-   Whether benchmark output should include histogram export.
-   Exact plugin protocol and permission model.

## 15. Definition of done

A feature is done only when:

1.  Its requirements and edge cases are documented.
2.  Its domain and application behavior are implemented.
3.  Inputs are validated and errors are actionable.
4.  Secrets and sensitive output are handled safely.
5.  Unit and relevant integration tests pass.
6.  CLI and TUI behavior are consistent where applicable.
7.  User-facing documentation and examples are updated.
8.  The feature passes the relevant acceptance criteria.

------------------------------------------------------------------------

**Companion documents:** `architecture.md` describes the technology
stack, package boundaries, runtime flows, and data architecture.
`roadmap.md` defines phased delivery of the eight feature areas through
release completion.

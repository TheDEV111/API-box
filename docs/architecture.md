# APIBox --- Architecture and Technical Design

**Version:** 1.0\
**Status:** Proposed engineering architecture\
**Primary language:** Go\
**Deployment model:** Local native executable\
**Companion specification:** `PRD.md`

------------------------------------------------------------------------

## 1. Architecture overview

APIBox is a local-first, modular monolith written in Go. It exposes a
CLI and an interactive TUI over shared application services. Its core
HTTP engine, test runner, workflow engine, persistence layer, and
security services are independent of terminal presentation.

The architecture is designed around five principles:

1.  **Dependency direction:** outer layers depend on inner abstractions;
    domain logic does not depend on CLI, TUI, SQLite, or a specific HTTP
    transport.
2.  **Shared behavior:** all interfaces call the same application
    services.
3.  **Explicit boundaries:** network execution, persistence, credential
    storage, and file access are behind interfaces.
4.  **Replaceable infrastructure:** implementations can be changed
    without rewriting business rules.
5.  **Pragmatic modularity:** one executable and one repository
    initially; no microservices.

## 2. Technology stack

  -----------------------------------------------------------------------
  Concern                 Selected technology     Rationale
  ----------------------- ----------------------- -----------------------
  Language                Go                      Strong standard
                                                  library, concurrency,
                                                  native binaries

  CLI framework           Cobra                   Command tree, flags,
                                                  help, shell completion

  TUI framework           Bubble Tea              Model-update-view
                                                  terminal architecture

  TUI styling             Lip Gloss               Consistent terminal
                                                  layout and styling

  Persistence             SQLite                  Local, embedded,
                                                  zero-server database

  SQL access              SQLC                    Typed Go code generated
                                                  from SQL

  Migrations              Versioned SQL           Explicit, reviewable
                          migrations              schema evolution

  Configuration           Viper plus validated    File, environment, and
                          typed config            flag integration

  HTTP                    `net/http`              Standard transport,
                                                  TLS, HTTP/2 support

  Diagnostics             `net/http/httptrace`    Connection and request
                                                  lifecycle events

  Structured logging      Zerolog                 Low-overhead structured
                                                  logs

  YAML                    A maintained Go YAML    Portable declarative
                          library                 configuration

  JSON                    `encoding/json`         Standard JSON
                                                  encoding/decoding

  Tests                   `testing`, `httptest`   Native unit and HTTP
                                                  integration tests

  Build automation        Make                    Repeatable developer
                                                  tasks

  CI                      GitHub Actions          Tests and
                                                  cross-platform builds
  -----------------------------------------------------------------------

Dependencies should be pinned and reviewed. Avoid adding a library when
the standard library or a small, maintained dependency is sufficient.

## 3. System context

``` text
                  Developer / CI script
                          |
             +------------+------------+
             |                         |
         Cobra CLI                Bubble Tea TUI
             |                         |
             +------------+------------+
                          |
                   Application layer
                          |
       +------------------+------------------+
       |                  |                  |
  HTTP request       Test runner        Workflow engine
    service              |                  |
       |                 +--------+---------+
       |                          |
       +--------------------------+
                          |
                     Core domain
                          |
       +------------------+------------------+
       |                  |                  |
  HTTP transport     Variable/auth       Assertions/
  and diagnostics       services          performance
       |                  |                  |
       +------------------+------------------+
                          |
                 Infrastructure ports
                          |
       +------------------+------------------+
       |                  |                  |
    SQLite          Credential provider   Filesystem
       |                  |                  |
       +------------------+------------------+
                          |
                    External HTTP APIs
```

The external API is the only required remote dependency during normal
request execution. APIBox itself does not require a hosted backend.

## 4. Layered architecture

### 4.1 Presentation layer

Packages:

-   `cmd/apibox`
-   `internal/cli`
-   `ui/tui`

Responsibilities:

-   Parse user input.
-   Validate presentation-specific arguments.
-   Call application services.
-   Render results.
-   Translate application errors into exit codes and messages.
-   Manage TUI navigation and view state.

Must not:

-   Construct its own HTTP clients with feature-specific behavior.
-   Query SQLite directly.
-   Implement variable precedence.
-   Store credentials.
-   Duplicate test or workflow logic.

### 4.2 Application layer

Packages:

-   `internal/app/request`
-   `internal/app/collection`
-   `internal/app/environment`
-   `internal/app/testing`
-   `internal/app/workflow`
-   `internal/app/benchmark`
-   `internal/app/spec`

Responsibilities:

-   Coordinate domain services.
-   Apply use-case validation.
-   Manage transactions through repository abstractions.
-   Invoke HTTP execution.
-   Coordinate tests and workflows.
-   Apply cancellation and deadlines.
-   Return application-level result types.

Application services should be callable from CLI, TUI, and automated
execution without knowing which interface initiated the use case.

### 4.3 Domain layer

Packages:

-   `internal/domain/request`
-   `internal/domain/collection`
-   `internal/domain/environment`
-   `internal/domain/response`
-   `internal/domain/testing`
-   `internal/domain/workflow`

Responsibilities:

-   Define entities and value objects.
-   Define invariants and validation rules.
-   Define domain errors.
-   Define variable and execution semantics.
-   Define interfaces needed by application services.

Domain packages should not import Cobra, Bubble Tea, SQLC-generated
code, Viper, or terminal styling libraries.

### 4.4 Infrastructure layer

Packages:

-   `internal/storage/sqlite`
-   `internal/storage/filesystem`
-   `internal/security`
-   `internal/transport/http`
-   `internal/config`
-   `internal/observability`

Responsibilities:

-   Implement repository interfaces.
-   Execute network requests.
-   Integrate with OS credential stores.
-   Read and write files.
-   Load configuration.
-   Produce structured logs.

## 5. Package and repository layout

``` text
apibox/
├── cmd/
│   └── apibox/
│       └── main.go
├── internal/
│   ├── cli/
│   │   ├── root.go
│   │   ├── request.go
│   │   ├── collection.go
│   │   ├── environment.go
│   │   ├── test.go
│   │   └── workflow.go
│   ├── app/
│   │   ├── request/
│   │   ├── collection/
│   │   ├── environment/
│   │   ├── testing/
│   │   ├── workflow/
│   │   ├── benchmark/
│   │   └── spec/
│   ├── domain/
│   │   ├── request/
│   │   ├── collection/
│   │   ├── environment/
│   │   ├── response/
│   │   ├── testing/
│   │   └── workflow/
│   ├── transport/
│   │   └── http/
│   ├── storage/
│   │   ├── sqlite/
│   │   │   ├── migrations/
│   │   │   └── queries/
│   │   └── filesystem/
│   ├── security/
│   │   ├── credentials/
│   │   └── redaction/
│   ├── config/
│   ├── observability/
│   └── plugins/
├── ui/
│   └── tui/
│       ├── model/
│       ├── views/
│       ├── components/
│       └── keys/
├── pkg/
│   └── extensions/
├── configs/
├── examples/
├── tests/
│   ├── integration/
│   └── e2e/
├── scripts/
├── docs/
├── go.mod
├── go.sum
├── Makefile
└── README.md
```

`internal/` is the default location for implementation packages. `pkg/`
should only contain interfaces or types intentionally supported for
external Go consumers. Do not expose unstable internals merely to make
the directory look complete.

## 6. Core domain models

The following are conceptual models. Concrete Go types should be
designed around clear invariants and avoid using untyped maps for core
behavior.

### 6.1 Workspace

Fields:

-   `ID`
-   `Name`
-   `RootPath`
-   `ConfigVersion`
-   `CreatedAt`
-   `UpdatedAt`

A workspace identifies a project and its portable definitions.

### 6.2 Collection

Fields:

-   `ID`
-   `WorkspaceID`
-   `Name`
-   `Description`
-   `ParentFolderID` (optional)
-   `AuthConfig` (non-secret settings or secret references)
-   `DefaultHeaders`
-   `VariableDefinitions`
-   `SortOrder`

### 6.3 RequestDefinition

Fields:

-   `ID`
-   `CollectionID`
-   `Name`
-   `Method`
-   `URLTemplate`
-   `QueryParameters`
-   `Headers`
-   `BodyDefinition`
-   `AuthReference`
-   `Timeout`
-   `RedirectPolicy`
-   `Tests`
-   `Metadata`

A request definition is declarative. It is not the same thing as a
prepared `http.Request`.

### 6.4 PreparedRequest

A runtime object created after configuration, variable, and secret
resolution:

-   Concrete method and URL.
-   Resolved query parameters.
-   Resolved headers.
-   Resolved body reader.
-   Context and deadline.
-   Transport options.
-   Redaction metadata.

Secrets should not be copied into diagnostic structures unnecessarily.

### 6.5 ExecutionResult

Contains:

-   Execution ID.
-   Request summary.
-   Start and end times.
-   Status code when received.
-   Response headers.
-   Body metadata or body artifact.
-   Timing measurements.
-   Redirect details.
-   Transport error.
-   Cancellation/timeout state.

The result should distinguish transport success from HTTP application
success.

### 6.6 Environment

Fields:

-   `ID`
-   `WorkspaceID`
-   `Name`
-   `Variables`
-   `CreatedAt`
-   `UpdatedAt`

A variable value may be a literal, a secret reference, or a runtime
expression supported by the defined resolver.

### 6.7 TestResult

Fields:

-   `RunID`
-   `RequestID`
-   `AssertionName`
-   `Status` (passed, failed, skipped, error)
-   `Expected`
-   `Actual` (redacted where necessary)
-   `Duration`
-   `Message`

### 6.8 WorkflowRun

Fields:

-   `ID`
-   `WorkflowID`
-   `Status`
-   `StartedAt`
-   `CompletedAt`
-   `StepResults`
-   `ErrorSummary`

## 7. Core interfaces and dependency boundaries

Use interfaces at boundaries where implementations need to be
substituted or mocked. Avoid creating interfaces for every struct by
default.

Illustrative interfaces:

``` go
type RequestExecutor interface {
    Execute(ctx context.Context, req PreparedRequest) (ExecutionResult, error)
}

type CollectionRepository interface {
    Get(ctx context.Context, id string) (Collection, error)
    Save(ctx context.Context, collection Collection) error
    Delete(ctx context.Context, id string) error
}

type EnvironmentRepository interface {
    GetByName(ctx context.Context, workspaceID, name string) (Environment, error)
    Save(ctx context.Context, environment Environment) error
}

type CredentialStore interface {
    Get(ctx context.Context, key string) ([]byte, error)
    Set(ctx context.Context, key string, value []byte) error
    Delete(ctx context.Context, key string) error
}
```

These are design examples, not a mandate to create one giant repository
interface. Keep interfaces close to the consumer and split them by use
case.

## 8. HTTP engine design

### 8.1 Responsibilities

The HTTP engine is responsible for converting a prepared request into a
transport exchange and returning a normalized result.

It should not:

-   Read workspace YAML.
-   Query SQLite.
-   Render terminal output.
-   Decide whether a test passes.
-   Resolve collection-level variables by itself.

Those are responsibilities of application or domain services.

### 8.2 Transport construction

Use `net/http` with an explicitly configured `http.Transport` and
`http.Client`.

Configuration should cover:

-   Dial and TLS handshake timeouts.
-   Response header timeout.
-   Idle connection timeout.
-   Maximum idle connections.
-   Maximum idle connections per host.
-   Proxy configuration.
-   TLS configuration.
-   HTTP/2 behavior.
-   Redirect policy.
-   Compression behavior.

Avoid a single global mutable client with changing settings. Use a
transport/client factory or a small set of immutable transport profiles
keyed by configuration.

### 8.3 Context and cancellation

Every request must receive a `context.Context`. The application layer
should derive a deadline from the configured timeout and propagate
cancellation through transport, body reading, and workflow execution.

### 8.4 Body handling

-   Support streaming for large responses.
-   Apply configurable memory limits for preview and parsing.
-   Avoid reading unlimited bodies into memory.
-   Store full response bodies only when explicitly configured and safe.
-   Ensure response bodies are closed.
-   Distinguish truncated previews from complete response content.

### 8.5 Redirect behavior

Redirect policy must be explicit. Set a maximum redirect count. Prevent
sensitive authorization headers from being forwarded across origins
unless the user has configured a safe, explicit behavior.

### 8.6 Timing diagnostics

Use `httptrace.ClientTrace` where events are available. Capture:

-   DNS start/done.
-   Connect start/done.
-   TLS handshake start/done.
-   Connection acquisition.
-   Request write completion where supported.
-   First response byte.
-   Total duration.

Some events may not occur for reused connections or may overlap. The UI
must not imply that all phases are always available or strictly
additive.

## 9. Variable resolution and templating

Create a dedicated variable resolver.

Responsibilities:

1.  Parse variable references.
2.  Resolve scopes in documented precedence order.
3.  Resolve secret references through the credential provider.
4.  Resolve supported built-in dynamic values.
5.  Detect missing variables.
6.  Detect circular references if nested interpolation is supported.
7.  Track whether a resolved value is sensitive.
8.  Return a resolved value plus metadata for redaction.

The resolver should be deterministic for a given input context. Dynamic
values should be generated once per defined evaluation scope, not
unpredictably every time a string is rendered.

Never use arbitrary Go template execution for untrusted workspace files.
Define a constrained interpolation syntax.

## 10. Authentication architecture

Authentication providers should implement a small internal contract that
transforms a prepared request or supplies credential material.

Potential built-in providers:

-   NoAuth.
-   BasicAuth.
-   BearerToken.
-   APIKey.
-   OAuth2PKCE.
-   OAuth2ClientCredentials.

OAuth should be a dedicated subsystem because it includes browser
callback handling, state validation, PKCE verifier management, token
expiry, refresh, and secure token persistence.

JWT inspection should be a separate utility. Decoding a JWT payload does
not validate its signature.

## 11. Testing engine architecture

The test runner consumes an execution result and a set of assertion
definitions.

Pipeline:

1.  Validate test definition.
2.  Execute the request through `RequestExecutor`.
3.  Build a safe evaluation context.
4.  Evaluate assertions.
5.  Redact expected/actual values where sensitive.
6.  Aggregate results.
7.  Serialize reports.

Assertions should be registered through an internal registry. This
creates an extension point without requiring third-party plugins in the
first release.

An assertion should return a structured result rather than panic or
print directly.

## 12. Workflow engine architecture

Represent a workflow as a directed graph of steps.

Each step may contain:

-   Stable ID.
-   Request reference or inline request.
-   Dependencies.
-   Extraction rules.
-   Assertions.
-   Conditions.
-   Retry policy.
-   Timeout.
-   Failure policy.

Execution process:

1.  Parse and validate the workflow.
2.  Build a dependency graph.
3.  Detect unknown dependencies and cycles.
4.  Identify ready steps.
5.  Execute sequentially by default.
6.  Execute independent steps concurrently only when configured.
7.  Publish extracted values into the workflow runtime context.
8.  Apply failure and retry policies.
9.  Stop scheduling when cancellation or workflow policy requires it.
10. Produce a complete execution report.

Retries must not be applied blindly to non-idempotent requests. A retry
policy must specify eligible failures and maximum attempts.

## 13. Performance engine architecture

Use a bounded worker pool rather than spawning an unbounded goroutine
per request.

Components:

-   Workload configuration.
-   Scheduler/rate controller.
-   Worker pool.
-   Shared immutable request template.
-   Per-request context and result.
-   Metrics collector.
-   Histogram or bounded latency sample strategy.
-   Cancellation coordinator.
-   Report generator.

The benchmark must define whether it is closed-loop (workers issue
another request after completion) or rate-controlled/open-loop. The
selected mode must be visible in reports because it changes
interpretation.

Avoid retaining every full response body. Collect only the data needed
for configured assertions and metrics.

## 14. Persistence architecture

### 14.1 SQLite

SQLite stores:

-   Workspace registration metadata.
-   Collection/request indexes or synchronized metadata.
-   Environment metadata.
-   Execution history.
-   Test and workflow run metadata.
-   Application settings.
-   Plugin metadata.

Portable YAML files store shareable project definitions. The
implementation must establish one explicit synchronization model so
edits do not create ambiguous conflicts between YAML and SQLite.

### 14.2 Suggested tables

-   `workspaces`
-   `collections`
-   `folders`
-   `requests`
-   `environments`
-   `variables`
-   `test_suites`
-   `test_runs`
-   `test_results`
-   `execution_history`
-   `workflow_definitions`
-   `workflow_runs`
-   `settings`
-   `plugins`

### 14.3 Database practices

-   Enable foreign-key enforcement.
-   Use versioned SQL migrations.
-   Use SQLC for typed query code.
-   Use transactions for related updates.
-   Add indexes based on measured query patterns.
-   Configure WAL mode where appropriate.
-   Set a busy timeout.
-   Avoid long-running read transactions.
-   Handle migration failures without destroying the previous database.
-   Provide backup and integrity-check guidance.

### 14.4 Storage location

Use platform-specific application data directories for global state.
Keep workspace YAML and specifications in the project folder. Do not put
credentials in the workspace by default.

## 15. Configuration architecture

Use a typed configuration model. Viper may load configuration sources,
but application code should consume validated structs rather than
reading arbitrary Viper keys throughout the codebase.

Proposed precedence:

1.  Defaults.
2.  User configuration file.
3.  Workspace configuration.
4.  Environment variables.
5.  Command-line flags.

Validation should happen after merging. Errors should identify the
invalid field and source when possible.

## 16. Security architecture

### 16.1 Credential provider

Define a `CredentialStore` abstraction and platform-specific
implementations.

Preferred backends:

-   Linux Secret Service/keyring.
-   macOS Keychain.
-   Windows Credential Manager.

On headless systems, secure storage may be unavailable. APIBox should
explain the limitation and support explicit environment-variable
injection. Any fallback file storage must be opt-in and protected with
appropriate operating-system permissions; do not silently write
plaintext secrets.

### 16.2 Redaction service

Centralize redaction so CLI output, TUI, logs, history, and reports use
the same rules.

Redaction sources:

-   Known sensitive header names.
-   Known cookie names.
-   Configured JSON property names.
-   Explicit secret-variable metadata.
-   User-defined patterns.

### 16.3 Plugin isolation

Internal Go interfaces are not a security boundary. Third-party plugins
should eventually run out-of-process with a versioned protocol, explicit
capabilities, bounded execution time, and sanitized inputs. Credential
access should never be implicit.

## 17. TUI architecture

Bubble Tea uses a model-update-view approach.

Suggested screens:

-   Workspace selector.
-   Collection explorer.
-   Request editor.
-   Response viewer.
-   Environment manager.
-   Test runner/results.
-   History browser.
-   Settings/help.

TUI models should call application services through injected interfaces.
Long-running requests should execute as asynchronous commands, with
cancellation propagated when the user cancels or leaves the relevant
operation.

The TUI should support narrow terminal widths, resize events, keyboard
navigation, and graceful fallback when color or terminal capabilities
are limited.

## 18. Plugin architecture

### 18.1 Extension points

-   Authentication provider.
-   Assertion evaluator.
-   Request middleware.
-   Response processor.
-   Report exporter.
-   Specification importer.

### 18.2 Compatibility

Every extension should declare:

-   Plugin name and version.
-   APIBox plugin API version.
-   Supported capabilities.
-   Required permissions.
-   Runtime requirements.

### 18.3 Delivery strategy

Do not ship an unrestricted third-party plugin runtime in the first
stable milestone. First establish internal interfaces and tests. Later,
define an out-of-process protocol with explicit input/output schemas and
capability negotiation.

## 19. Observability and error model

Use structured logs with:

-   Timestamp.
-   Severity.
-   Component.
-   Execution ID.
-   Operation.
-   Error category.
-   Sanitized context.

Do not log request bodies or headers indiscriminately.

Define typed error categories for:

-   Input/validation errors.
-   Configuration errors.
-   Storage errors.
-   Transport errors.
-   HTTP response status (not itself a transport error).
-   Authentication errors.
-   Assertion failures.
-   Workflow failures.
-   Import/export errors.
-   Cancellation and timeout.

Presentation layers map these errors to human messages, JSON output, and
stable exit codes.

## 20. Build, release, and CI

Recommended developer commands:

``` makefile
.PHONY: build test lint fmt test-race

build:
    go build -o bin/apibox ./cmd/apibox

test:
    go test ./...

test-race:
    go test -race ./...

fmt:
    gofmt -w .

lint:
    golangci-lint run
```

CI should run:

-   Formatting and static checks.
-   Unit tests.
-   Integration tests.
-   Race tests for concurrency-sensitive packages.
-   Linux, Windows, and macOS compilation.
-   Dependency review.
-   Release artifact verification.

Release artifacts should include checksums and version information
embedded at build time.

## 21. Architectural decision records

Record major decisions in `docs/adr/`.

Initial ADRs:

1.  Modular monolith instead of microservices.
2.  Go standard HTTP transport as the foundation.
3.  SQLite for local structured state.
4.  YAML for portable project definitions.
5.  Shared application services for CLI and TUI.
6.  OS-backed credential storage.
7.  Declarative tests before arbitrary scripting.
8.  Internal interfaces before external plugin execution.
9.  Bounded worker pool for performance testing.
10. Explicit file/database synchronization model.

Each ADR should contain context, decision, alternatives, consequences,
and status.

## 22. Architecture quality checklist

-   [ ] Domain packages do not import presentation or infrastructure
    packages.
-   [ ] CLI and TUI use shared application services.
-   [ ] HTTP behavior is implemented in one transport subsystem.
-   [ ] All network operations accept context and support cancellation.
-   [ ] Response handling is bounded or streaming.
-   [ ] Secrets are tracked as sensitive values and redacted centrally.
-   [ ] Variable precedence is deterministic and tested.
-   [ ] Workflow dependencies are validated before execution.
-   [ ] Benchmark concurrency is bounded.
-   [ ] SQLite migrations are versioned and tested.
-   [ ] YAML schemas are versioned and validated.
-   [ ] Plugin execution is not implicitly trusted.
-   [ ] Cross-platform builds are checked in CI.

------------------------------------------------------------------------

**Companion documents:** `PRD.md` defines product behavior and
acceptance criteria. `roadmap.md` defines delivery phases and completion
gates.

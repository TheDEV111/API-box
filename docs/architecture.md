# APIBox --- Architecture and Technical Design

**Version:** 1.1\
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

Its technical core is a purpose-built expression language (AXL, section
9) and a DAG engine that infers dependencies from step references
(section 12). Templates, assertions,
extractions, conditions, collections, environments, and request
chaining are all built on these two components.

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

  Expression language     Hand-written lexer,     No parser dependency;
                          Pratt parser, checker,  exact errors, safety
                          tree-walking evaluator  limits, and secret
                                                  tracking under our
                                                  control

  Workflow scheduling     In-house DAG scheduler  Deterministic,
                          (single coordinator,    race-free parallel
                          bounded workers)        execution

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

### 4.5 Core engines

Packages:

-   `internal/lang`: the AXL lexer, parser, checker, evaluator, and
    built-ins.
-   `internal/dag`: graph validation, cycle detection, and the parallel
    scheduler.

These are leaf packages. They depend only on the Go standard library
(and `internal/dag` on `internal/lang`). They do no I/O, and they are
consumed by the application layer. A lint rule enforces that they
never import presentation, storage, transport, or application packages.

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
│   ├── lang/
│   │   └── testdata/
│   │       ├── expressions/
│   │       └── parse_errors/
│   ├── dag/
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
│   ├── conformance/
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

## 9. Expression language (AXL) and variable resolution

The APIBox expression language (AXL) is implemented in `internal/lang`.
It evaluates every template, assertion, extraction, and condition in
the product. Its behaviour is specified in PRD Feature 5.1, and the
conformance tables are the normative reference.

### 9.1 Pipeline

``` text
source ──► Lexer ──► tokens ──► Parser ──► AST ──► Checker ──► checked program ──► Evaluator ──► Value
                                                       ▲                                ▲
                                           static scope info              immutable Scope snapshot
                                      (graph ancestors, built-ins)       (env, vars, steps.<id>.*)
```

Each stage is a pure function of its inputs. None of them performs I/O.

### 9.2 Lexer

-   The lexer is hand-written and has two modes. *Template mode* scans
    literal text until `{{`. *Expression mode* scans tokens until `}}`.
    A plain expression, such as an assertion, starts in expression
    mode.
-   Tokens: identifiers, keywords (`true`, `false`, `null`, `in`,
    `contains`, `matches`), numbers (kept as the original text, so
    precision is never lost), strings, durations, byte sizes,
    operators, and delimiters.
-   Every token records its file, line, and column (1-based, counted in
    runes) for error reporting.

### 9.3 Parser

-   A Pratt parser (top-down operator precedence) implements the
    precedence table in PRD Feature 5.1.
-   AST nodes: `Literal`, `ListLit`, `Ident`, `Member`, `Index`, `Call`,
    `Unary`, `Binary`, `Template` (a sequence of text and expression
    parts).
-   **Error recovery:** on a syntax error, the parser records a
    diagnostic and synchronizes at the next `}}`, closing bracket, or
    field boundary. One file therefore reports every independent error.
-   **Diagnostics** carry a severity, code, message, file, line,
    column, and span, and render with a source excerpt and caret. YAML
    positions are mapped so that line and column refer to the workflow
    file.
-   Golden tests in `internal/lang/testdata/parse_errors/` pin the exact
    diagnostic text.
-   A printer turns an AST back into canonical source. Fuzz tests use it
    to check that printing and re-parsing produce the same tree.

### 9.4 Checker

The checker runs at load time, before any request is sent. It:

-   resolves identifiers against the declared scopes and rejects
    unknown variables
-   collects every `steps.<id>.<field>` reference, checks that the step
    and field exist, and returns the references to `internal/dag` as
    inferred dependency edges (section 12)
-   validates built-in function names and argument counts
-   infers types where possible, rejecting a condition or assertion
    that cannot be a bool, or a literal operation on mismatched types
-   enforces expression length and nesting-depth limits

### 9.5 Evaluator

-   A tree-walking evaluator over a small value model:

    ``` go
    type Value struct {
        Kind      Kind  // Null, Bool, Number, String, List, Map, Duration, Size
        // payload fields per kind; numbers keep the exact decimal text
        Sensitive bool  // set if any input to this value was secret
    }
    ```

-   The `Sensitive` flag propagates through every operator and
    built-in. Redaction (section 16.2) uses it to decide what to hide.
-   Lookups go through a read-only `Scope` interface. The evaluator never
    mutates a scope.
-   Built-ins are registered in an internal, fixed table. `uuid()` and
    `now()` read from a per-scope memo, so they are stable within a
    step.
-   Errors are typed (`lang.Error{Kind, Pos, Msg}`). They are returned,
    never panicked.

### 9.6 Variable resolution

A bare identifier resolves through a chain of scopes in the PRD's
precedence order: built-in, global, collection, environment, request,
runtime. Namespaced identifiers select one scope directly:

-   `env.x` for an environment variable
-   `vars.x` for a request or collection variable
-   `steps.<id>.x` for a value extracted by step `<id>`

Secret references are resolved through the credential provider when the
scope is built, and they are marked `Sensitive`.

Never use Go's `text/template` for workspace files. AXL is the only
interpolation mechanism.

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
4.  Evaluate the assertions, which are AXL boolean expressions checked
    at load time.
5.  Redact expected/actual values where sensitive.
6.  Aggregate results.
7.  Serialize reports.

Assertion capabilities come from AXL operators and the built-in
function table. The built-in table is the internal extension point for
new assertion types; adding one does not require third-party plugins.

An assertion should return a structured result rather than panic or
print directly.

## 12. Workflow engine and DAG scheduler

The scheduler is implemented in `internal/dag`. It knows nothing about
HTTP. It runs a validated graph of steps through a `StepRunner`
supplied by `internal/app/workflow`, which builds and executes the
requests.

### 12.1 Model

``` go
type Step struct {
    ID      string
    Uses    []string       // inferred from steps.<id> references by the AXL checker
    After   []string       // optional ordering-only edges
    When    *lang.Program  // optional condition
    Retry     RetryPolicy
    Timeout   time.Duration
}

type StepRunner interface {
    // Run executes one attempt. scope holds only the outputs of the
    // step's ancestors and must not be mutated.
    Run(ctx context.Context, step Step, scope lang.Scope) (Outcome, error)
}

type Outcome struct {
    Status   StepStatus       // passed, failed
    Outputs  map[string]lang.Value
    Failure  FailureClass     // transport_error, timeout, status_5xx, ...
    Attempts []AttemptRecord
}
```

### 12.2 Inference and validation

1.  Run the AXL checker on every expression in every step. It rejects
    unknown variables, functions, steps, and fields, and it returns each
    step's `steps.<id>` references.
2.  Build edges from each step's references (`Uses`) plus its `after`
    list. Check that IDs are unique.
3.  Run Kahn's algorithm to produce a topological order. If nodes
    remain, run a DFS over them to extract one concrete cycle path.
    Each edge in the path points to the source position of the
    reference that created it.
4.  Compute each step's ancestor set (a transitive closure, stored as
    bitsets). These sets are used for snapshots and skip propagation.
5.  Enforce the step-count and concurrency limits.

All of this completes before the first request is sent.
`workflow check --graph` prints the inferred graph.

### 12.3 Execution: single-coordinator design

``` text
                 ┌──────────── results chan ◄────────────┐
                 ▼                                        │
  Coordinator goroutine ── ready steps ──► worker pool (N = concurrency)
  (owns ALL mutable state:                  each worker: build snapshot →
   status, in-degree counts,                Run() with retries → send Outcome
   outputs, ready queue)
```

-   **One goroutine owns all scheduler state.** Workers receive
    immutable inputs (the step and its snapshot) and send results back
    over a channel. Workers share no mutable state with each other or
    with the coordinator, so the design is race-free by construction.
    The race detector verifies it.
-   **Ready queue:** a step becomes ready when the remaining-dependency
    count for it reaches zero. Ties are broken by declaration order, so
    dispatch is reproducible.
-   **Snapshots:** before a step is dispatched, the coordinator copies
    the outputs of its ancestors into a fresh read-only scope. Step
    outputs are immutable once recorded.
-   **Conditions:** `when` is evaluated by the coordinator against the
    snapshot. If it is false, the step and its descendants are marked
    skipped.
-   **Retries** run inside the worker. Backoff sleeps use `select` on
    the timer and `ctx.Done()`, so cancellation interrupts them. The
    worker checks idempotency and failure-class eligibility before each
    retry.
-   **Failure policies:**
    -   `stop` cancels the run context, which aborts in-flight requests.
        The coordinator then stops dispatching, waits for workers to
        drain, and marks the remaining steps cancelled.
    -   `continue` marks the descendants of the failed step skipped,
        using the precomputed ancestor sets, and keeps dispatching.
-   **Deadlines:** the run context carries the workflow deadline. Each
    attempt gets a child context with the step timeout.
-   **Shutdown:** the coordinator returns only after every worker has
    exited. No goroutine outlives `Run`, and tests check this with a
    goroutine-leak check.

### 12.4 Verification hooks

The scheduler accepts an optional observer that records dispatch,
start, finish, and retry events with monotonic timestamps. The
concurrency test suite uses it to prove the PRD 5.4 properties: peak
concurrency, ordering, retry counts, cancellation, and identical
results across 100+ runs with randomized `httptest` latency.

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
11. Purpose-built expression language (AXL) instead of Go templates or
    an embedded third-party expression engine.
12. Inferred-dependency DAG with a single-coordinator scheduler.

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
-   [ ] `internal/lang` and `internal/dag` import no presentation,
    storage, transport, or application packages.
-   [ ] The workflow conformance table covers every construct, with
    success and error cases, and golden tests pin parse-error
    diagnostics.
-   [ ] Scheduler state is owned by one goroutine, and the concurrency
    suite passes under `-race`.
-   [ ] Dependencies are inferred from step references. Unknown
    variables, unknown steps, and cycles are rejected before execution.

------------------------------------------------------------------------

**Companion documents:** `PRD.md` defines product behavior and
acceptance criteria. `roadmap.md` defines delivery phases and completion
gates.

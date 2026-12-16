# APIBox --- Product Roadmap

**Version:** 1.0\
**Status:** Proposed delivery plan\
**Planning horizon:** 12 weeks\
**Delivery model:** Six phases, organized around eight product feature
areas\
**Companion documents:** `PRD.md`, `architecture.md`

------------------------------------------------------------------------

## 1. Roadmap overview

APIBox will be delivered incrementally as a local-first Go application.
The roadmap is organized into six phases. The eight product feature
areas are distributed across those phases according to technical
dependencies.

The first objective is a trustworthy HTTP foundation. Collections,
environments, authentication, testing, workflows, interoperability,
performance, TUI, diagnostics, and extensibility follow in dependency
order.

The 12-week estimate assumes focused development and controlled scope.
It is a planning baseline, not a guaranteed deadline. A solo developer
working part-time should expect the schedule to expand.

## 2. The eight feature areas

  ---------------------------------------------------------------------------
                     \# Feature area       Primary outcome   Planned phase
  --------------------- ------------------ ----------------- ----------------
                      1 HTTP request       Reliable shared   Phase 1,
                        engine and         HTTP execution    diagnostics
                        diagnostics                          refined in Phase
                                                             5

                      2 Workspaces,        Persistent local  Phase 2
                        collections,       API projects      
                        environments,                        
                        history                              

                      3 Authentication and Safe reusable     Phase 2
                        credential         authentication    
                        management                           

                      4 Automated testing  Repeatable API    Phase 3
                        and assertions     validation        

                      5 Request chaining   Multi-step API    Phase 3
                        and workflow       workflows         
                        automation                           

                      6 Performance        Bounded load      Phase 5
                        testing            generation and    
                                           metrics           

                      7 API specifications OpenAPI/Postman   Phase 4
                        and                import and export 
                        interoperability                     

                      8 TUI,               Complete          TUI in Phase 2;
                        observability, and developer         observability
                        extensibility      experience and    throughout;
                                           extension         plugin runtime
                                           foundations       in Phase 5
  ---------------------------------------------------------------------------

## 3. Delivery principles

1.  Do not build advanced features on an unstable HTTP engine.
2.  Keep CLI and TUI on the same application services.
3.  Implement security and redaction from the beginning.
4.  Version all portable configuration formats.
5.  Write tests alongside each capability.
6.  Keep the first release local-only.
7.  Establish extension interfaces before enabling third-party
    execution.
8.  Every phase must end with a working, demonstrable increment.

## 4. Phase summary

  ---------------------------------------------------------------------------
  Phase                            Weeks Focus               Exit deliverable
  ---------------- --------------------- ------------------- ----------------
  1                                 1--2 Project foundation  Functional HTTP
                                         and HTTP engine     CLI

  2                                 3--4 Workspace,          Local API
                                         collections,        workspace
                                         environments, auth, 
                                         initial TUI         

  3                                 5--6 Automated testing   API test and
                                         and workflows       workflow runner

  4                                 7--8 OpenAPI, Postman    Interoperable
                                         interoperability,   API toolkit
                                         diagnostics         

  5                                9--10 Performance engine, Advanced release
                                         extension           candidate
                                         foundations,        
                                         hardening           

  6                               11--12 Stabilization,      APIBox v1.0
                                         documentation,      
                                         packaging, release  
  ---------------------------------------------------------------------------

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

-   Initialize Go module.
-   Establish package layout.
-   Add Makefile.
-   Configure formatting and linting.
-   Add GitHub Actions CI.
-   Add version and build metadata.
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
-   Implement typed transport errors.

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

## 6. Phase 2 --- Workspaces, collections, environments, authentication, and TUI foundation

**Timeline:** Weeks 3--4\
**Priority:** Critical\
**Feature coverage:** Features 2, 3, and initial part of Feature 8

### Objectives

Make APIBox useful as a persistent local API development environment
rather than a stateless request command.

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
-   Save request definitions.
-   Add collection-level defaults.
-   Define portable collection YAML schema.
-   Validate imports and writes.

#### 4. Environments and variables

-   Create and select environments.
-   Implement variable resolver.
-   Implement documented variable precedence.
-   Support built-in variables.
-   Detect missing variables.
-   Track secret-variable metadata.
-   Add environment interpolation to requests.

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
-   Variable resolver.
-   Common authentication methods.
-   Request history.
-   Initial interactive TUI.

### Exit criteria

-   Workspace can be initialized and reopened.
-   Collections and requests persist correctly.
-   Environment selection changes resolved request values.
-   Secrets are not printed or exported by default.
-   History can be searched and inspected.
-   CLI and TUI execute requests through the same service.

### Demo scenario

Create a workspace, define a development environment, save a login
request in a collection, execute it, and inspect its response in the
TUI.

------------------------------------------------------------------------

## 7. Phase 3 --- Automated testing and workflow automation

**Timeline:** Weeks 5--6\
**Priority:** High\
**Feature coverage:** Features 4 and 5

### Objectives

Turn APIBox from an API client into a repeatable API testing and
automation environment.

### Work items

#### 1. Assertion engine

-   Define assertion interfaces.
-   Implement status assertions.
-   Implement header assertions.
-   Implement response duration assertions.
-   Implement body text assertions.
-   Integrate JSONPath.
-   Add JSON Schema validation.
-   Add array and type assertions.
-   Add safe expected/actual reporting.

#### 2. Test runner

-   Validate test definitions.
-   Execute individual request tests.
-   Execute collection tests.
-   Support test suites.
-   Aggregate passed, failed, skipped, and errored assertions.
-   Add non-zero exit codes for failures.
-   Generate JSON reports.
-   Generate JUnit XML reports.

#### 3. Workflow engine

-   Define versioned workflow YAML.
-   Parse and validate workflow steps.
-   Build dependency graph.
-   Detect missing dependencies and cycles.
-   Execute steps sequentially by default.
-   Extract values from JSON responses and headers.
-   Pass extracted variables to later steps.
-   Implement conditions.
-   Add bounded retry policies.
-   Implement stop and continue failure policies.
-   Add workflow cancellation and deadlines.

#### 4. Integration

-   Allow collections to be used by test runs.
-   Allow workflows to invoke saved requests.
-   Reuse the HTTP engine and variable resolver.
-   Link execution IDs, test results, and workflow reports.

### Deliverables

-   Declarative assertion engine.
-   Collection test runner.
-   JSON and JUnit reports.
-   Request chaining.
-   Workflow runner.
-   Workflow execution reports.

### Exit criteria

-   Tests run consistently from CLI.
-   Failed assertions return non-zero exit codes.
-   A response value can be extracted and used by a later request.
-   Cyclic workflow dependencies are rejected before execution.
-   Retries are bounded and do not apply to non-idempotent requests by
    default.
-   Cancellation stops pending work.
-   Integration tests cover complete workflows.

### Demo scenario

Run a workflow that registers a user, extracts the user ID,
authenticates, fetches the profile, and validates the resulting
response.

------------------------------------------------------------------------

## 8. Phase 4 --- API specifications and interoperability

**Timeline:** Weeks 7--8\
**Priority:** High\
**Feature coverage:** Feature 7 and diagnostic refinements from Feature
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
-   Convert supported variables.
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

## 9. Phase 5 --- Performance testing, extensibility, and hardening

**Timeline:** Weeks 9--10\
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

-   Finalize internal extension interfaces.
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
-   Test redaction in CLI, TUI, history, and reports.
-   Add resource limits.
-   Audit workflow parsing and execution.
-   Review import handling.
-   Add dependency vulnerability checks.

#### 4. Performance and reliability

-   Benchmark CLI startup.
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

## 10. Phase 6 --- Stabilization, packaging, documentation, and v1.0

**Timeline:** Weeks 11--12\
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
-   Document collection and environment YAML.
-   Document test assertions.
-   Document workflows.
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
-   Stable CLI command and configuration references.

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
and workflows, performs a local benchmark, and exports a report.

------------------------------------------------------------------------

## 11. Feature-to-phase traceability

  ---------------------------------------------------------------------------------------------------------
  Feature          Phase 1     Phase 2       Phase 3       Phase 4            Phase 5       Phase 6
  ---------------- ----------- ------------- ------------- ------------------ ------------- ---------------
  1\. HTTP engine  Core        Refinement    Reuse         Advanced           Hardening     Stabilization
  and diagnostics                                          diagnostics                      

  2\. Workspace    ---         Core          Test          Import/export      Hardening     Stabilization
  and collections                            integration                                    

  3\.              Basic       Core          Workflow      Spec mapping       Security      Stabilization
  Authentication   transport                 reuse                            review        
                   hooks                                                                    

  4\. Automated    ---         Test-ready    Core          Schema integration Performance   Stabilization
  testing                      models                                         tests         

  5\. Workflows    ---         Definitions   Core          Interoperability   Hardening     Stabilization

  6\. Performance  ---         ---           ---           Design validation  Core          Stabilization
  testing                                                                                   

  7\.              ---         ---           ---           Core               Hardening     Stabilization
  Specifications                                                                            

  8\. TUI,         Initial     TUI           Test views    Diagnostics        Plugin        Completion
  observability,   logs        foundation                                     foundations   
  extensibility                                                                             
  ---------------------------------------------------------------------------------------------------------

## 12. Milestone dependencies

``` text
Phase 1: HTTP foundation
       |
       v
Phase 2: Workspaces, auth, TUI
       |
       v
Phase 3: Tests and workflows
       |
       v
Phase 4: Specifications and interoperability
       |
       v
Phase 5: Performance and extensibility
       |
       v
Phase 6: Stabilization and release
```

Some work can run in parallel, but the following dependencies should be
respected:

-   Testing depends on stable request and response models.
-   Workflows depend on variable resolution and request execution.
-   OpenAPI collection generation depends on collection schemas.
-   Performance testing depends on stable transport configuration and
    metrics.
-   Plugin execution depends on stable extension interfaces and security
    boundaries.
-   Release packaging depends on configuration and migration stability.

## 13. Prioritization framework

Use three priority levels:

-   **P0 --- Release foundation:** required for a usable and reliable
    APIBox.
-   **P1 --- Major capability:** required for the intended complete API
    development workflow.
-   **P2 --- Advanced capability:** valuable, but may be deferred if it
    threatens reliability or release quality.

### P0

-   HTTP request execution.
-   Workspace and collection management.
-   Environments and variables.
-   Common authentication.
-   Request history.
-   Core TUI.
-   Automated assertions.
-   Basic request chaining.
-   Security and redaction.

### P1

-   Full workflow policies.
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
-   Advanced scripting, if justified.

The release definition should distinguish between a feature being
present and being production-ready. For example, an internal plugin
interface does not mean third-party plugin execution is ready.

## 14. Risk management and scope control

  -----------------------------------------------------------------------
  Risk                    Early warning           Response
  ----------------------- ----------------------- -----------------------
  HTTP engine complexity  Transport edge cases    Reduce feature scope;
                          remain unstable         focus on common
                                                  behavior

  TUI consumes too much   Core workflows only     Prioritize CLI and
  time                    work in TUI             shared services

  YAML schema changes     Existing examples break Version schemas and add
  frequently              repeatedly              migration tests

  OAuth scope expands     Provider-specific       Deliver common flows
                          complexity dominates    incrementally

  Workflow engine becomes Arbitrary code          Keep declarative
  a scripting language    execution is requested  semantics for v1

  OpenAPI compatibility   Unsupported             Publish explicit
  expands                 specification features  support matrix
                          accumulate              

  Benchmarking creates    Unbounded concurrency   Enforce defaults, caps,
  unsafe load             or unclear limits       and warnings

  Plugin system delays    Runtime security        Ship internal
  release                 remains unresolved      interfaces; defer
                                                  external runtime

  Solo development        Phase exits repeatedly  Re-estimate and defer
  capacity is exceeded    slip                    P2 work
  -----------------------------------------------------------------------

## 15. Release gate checklist

### Product

-   [ ] All P0 requirements implemented.
-   [ ] All committed P1 requirements implemented or explicitly
    deferred.
-   [ ] Known limitations documented.
-   [ ] CLI command reference complete.
-   [ ] TUI keyboard guide complete.

### Engineering

-   [ ] Unit tests pass.
-   [ ] Integration tests pass.
-   [ ] Critical end-to-end tests pass.
-   [ ] Race-sensitive tests pass.
-   [ ] Static checks pass.
-   [ ] Cross-platform builds pass.
-   [ ] Database migration tests pass.

### Security

-   [ ] TLS verification enabled by default.
-   [ ] Secrets redacted in output and logs.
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

## 16. Post-v1.0 opportunities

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

These should be considered only after real usage reveals which
capabilities offer the most value.

------------------------------------------------------------------------

## 17. Final roadmap recommendation

The most important outcome is not to finish twelve weeks of tasks at any
cost. It is to produce a dependable Go application with a coherent
architecture.

The recommended sequence is:

1.  Make HTTP execution reliable.
2.  Make requests reusable through workspaces and collections.
3.  Make API behavior testable and automatable.
4.  Make existing API specifications interoperable.
5.  Add performance and extension capabilities.
6.  Stabilize, document, package, and release.

**Definition of completion:** A developer can install APIBox locally,
manage a real API project, execute and debug requests, run repeatable
tests and workflows, inspect performance, and export portable project
artifacts without depending on APIBox cloud services.

# APIBox

> Design, execute, inspect, test, and measure APIs from one local developer workspace.

[![CI](https://github.com/TheDEV111/API-box/actions/workflows/ci.yml/badge.svg)](https://github.com/TheDEV111/API-box/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

APIBox is a **local-first, terminal-native API development toolkit** written in Go. It brings HTTP request execution, collections, environments, authentication, automated assertions, request chaining, workflows, OpenAPI/Postman interoperability, diagnostics and bounded performance testing into a single native executable. You don't need an account, a hosted service or a remote database.

> **Status:** pre-alpha. The repository scaffold is in place and Phase 1 of the [roadmap](docs/roadmap.md) (foundation and HTTP engine) is next. Nothing below is usable yet. It describes the target product.

## Why

API work tends to be spread across separate tools: one client to send requests, another to run assertions, shell scripts to chain calls, a utility to inspect timing, and env files to hold configuration. APIBox puts all of this into one workspace with **one execution engine**, so a request you define once behaves the same everywhere: interactively, in the TUI, in a test suite, in a workflow and in CI.

## Interfaces

| Interface | Purpose |
|-----------|---------|
| **CLI** | Composable commands for interactive use, scripts and CI, with human, JSON and quiet output and stable exit codes |
| **TUI** | Keyboard-driven terminal workspace for browsing collections, editing requests and inspecting responses and test results |
| **YAML definitions** | Portable, versioned, reviewable collections, environments and workflows that you can commit to git |

## Core: the AXL language and DAG engine

At the heart of APIBox are two components built from scratch:

- **AXL (APIBox expression language).** One small language, with its own lexer, Pratt parser (error recovery, line and column diagnostics), static checker and evaluator. It powers every `{{ }}` template, assertion, extraction and condition. It is expression-only: no loops, no assignment and no I/O. Its numbers are lossless, and secrets stay marked through every operation that uses them, so derived values are redacted too.
- **DAG engine.** Works out the dependency graph from which step uses which step's output, then runs independent steps in parallel with bounded workers, retries with backoff, `stop` and `continue` failure policies, and deadlines. Unknown variables, unknown steps and cycles are rejected before any request is sent. Because every read creates a dependency, parallel runs are deterministic.

Collections, environments and request chaining are built on these two components. They're verified by a **conformance table of workflow programs**, **golden tests for parse errors**, and a **parallel run against local `httptest` servers that passes `go test -race`**.

```yaml
steps:
  - id: register
    request: { method: POST, url: "{{ env.base_url }}/users" }
    assert: [ "status == 201" ]
    extract: { user_id: body.id }
  - id: login
    request: { ref: auth/login }
    extract: { token: body.access_token }
  - id: fetch    # depends on register and login (inferred from its references)
    request:
      method: GET
      url: "{{ env.base_url }}/users/{{ steps.register.user_id }}"
      headers: { Authorization: "Bearer {{ steps.login.token }}" }
    retry: { attempts: 3, backoff: 200ms, on: [transport_error, status_5xx] }
    assert: [ "status == 200", "body.id == steps.register.user_id" ]
```

## Capability areas

1. **HTTP engine and diagnostics:** all common methods and body types, HTTP/1.1 and HTTP/2, redirect policy, proxies, custom CAs, streaming with body limits, and `httptrace` timing (DNS, connect, TLS, TTFB).
2. **Workspaces, collections, environments and history:** nested folders, deterministic variable precedence, searchable history that excludes secrets by default.
3. **Authentication:** Basic, Bearer, API key, OAuth 2.0 (PKCE and client credentials) and JWT inspection, with OS-backed credential storage.
4. **Automated testing:** assertions written as AXL expressions (status, headers, duration, body paths, JSON Schema) with human, JSON and JUnit XML reports.
5. **Workflow language and DAG engine (core):** the AXL language plus a parallel scheduler with value extraction, conditions, bounded retries, failure policies and cycle detection.
6. **Performance testing:** a bounded worker pool, rate control, warm-up, and P50/P90/P95/P99 latency.
7. **Specifications and interoperability:** OpenAPI 3.x import and validation, Postman collection import, and native export.
8. **TUI, observability and extensibility:** structured logs, execution IDs and versioned extension interfaces.

### A taste of the target CLI

```bash
apibox init payments-api
apibox env create development && apibox env use development
apibox get https://api.example.com/users
apibox post https://api.example.com/users --json '{"name":"Ada"}'
apibox test Users
apibox workflow run user-lifecycle
apibox bench https://localhost:8080/health --requests 500
```

```yaml
# collections/users.yaml (illustrative; the schema is versioned)
name: Get user
request:
  method: GET
  url: "{{ base_url }}/users/1"
tests:
  - name: Returns success
    assert: status == 200
  - name: Responds within threshold
    assert: duration < 500ms
```

## Principles

- **Local-first.** Your data stays on your machine. There is no telemetry.
- **One execution engine.** The CLI, TUI, tests and workflows share the same request semantics.
- **Safe defaults.** TLS verification is on, secrets are redacted centrally, and concurrency and body sizes are bounded.
- **Explicit behaviour.** Timeouts, redirects, retries and variable precedence are documented and tested.
- **Portable definitions.** Human-readable YAML is the source of truth, and SQLite holds local state and history.

## Architecture

APIBox is a modular monolith with strict dependency direction:

```
CLI (Cobra) ─┐
             ├─► Application services ─► Domain ─► Ports ─► SQLite · Credential store · Filesystem · net/http
TUI (Bubble Tea) ┘
```

```
cmd/apibox/            entry point
internal/cli/          Cobra command tree (presentation)
internal/app/          use-case services: request, collection, environment, testing, workflow, benchmark, spec
internal/domain/       entities, invariants, domain errors (no infra or UI imports; enforced by depguard)
internal/lang/         AXL: lexer, parser, checker, evaluator (golden parse-error tests in testdata/)
internal/dag/          dependency inference, cycle detection, parallel scheduler
internal/transport/    the single HTTP transport subsystem
internal/storage/      sqlite (migrations, SQLC queries) and filesystem (YAML)
internal/security/     credentials and central redaction
internal/config/       typed, validated configuration
internal/observability structured logging and correlation IDs
internal/plugins/      internal extension registry
ui/tui/                Bubble Tea model, views, components and keys
pkg/extensions/        public, versioned extension interfaces (when stable)
tests/                 workflow conformance table, integration and e2e suites
docs/                  PRD, architecture, roadmap, ADRs
```

**Stack:** Go · hand-written AXL language and DAG scheduler · Cobra · Bubble Tea and Lip Gloss · SQLite and SQLC · Viper (typed config) · `net/http` and `httptrace` · Zerolog · GitHub Actions

## Development

Requires Go 1.22+ and, optionally, [golangci-lint](https://golangci-lint.run/) v2.

```bash
make build      # bin/apibox with version metadata
make run        # build and print version
make test       # unit tests
make test-race  # race detector
make all        # fmt-check, vet, lint, test, build
make help       # list targets
```

CI runs formatting, vet, golangci-lint, tests on Linux, macOS and Windows, the race detector, cross-compilation for 5 targets, and `govulncheck`.

## Documentation

- [Product Requirements (PRD)](docs/PRD.md)
- [Architecture and technical design](docs/architecture.md)
- [Roadmap](docs/roadmap.md): seven phases over about 15 weeks to v1.0
- [Architecture Decision Records](docs/adr/)

## Roadmap at a glance

| Phase | Focus | Exit deliverable |
|-------|-------|------------------|
| 1 | Foundation and HTTP engine | Functional HTTP CLI |
| 2 | **AXL language and DAG engine** | Conformance-tested language, race-clean parallel scheduler |
| 3 | Workspaces, collections, environments, auth, initial TUI | Local API workspace on AXL |
| 4 | Automated testing and workflow integration | Test and workflow runner |
| 5 | OpenAPI, Postman, diagnostics | Interoperable toolkit |
| 6 | Performance engine, extensions, hardening | Release candidate |
| 7 | Stabilisation, docs, packaging | **v1.0** |

## License

APIBox is released under the [MIT License](LICENSE).

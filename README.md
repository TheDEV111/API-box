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

## Capability areas

1. **HTTP engine and diagnostics:** all common methods and body types, HTTP/1.1 and HTTP/2, redirect policy, proxies, custom CAs, streaming with body limits, and `httptrace` timing (DNS, connect, TLS, TTFB).
2. **Workspaces, collections, environments and history:** nested folders, deterministic variable precedence, searchable history that excludes secrets by default.
3. **Authentication:** Basic, Bearer, API key, OAuth 2.0 (PKCE and client credentials) and JWT inspection, with OS-backed credential storage.
4. **Automated testing:** declarative assertions (status, headers, duration, body, JSONPath, JSON Schema) with human, JSON and JUnit XML reports.
5. **Request chaining and workflows:** a dependency graph of steps, value extraction, conditions, bounded retries and explicit failure policies.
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
  url: "{{base_url}}/users/1"
tests:
  - name: Returns success
    assert:
      status: { equals: 200 }
  - name: Responds within threshold
    assert:
      duration: { less_than: 500ms }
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
internal/transport/    the single HTTP transport subsystem
internal/storage/      sqlite (migrations, SQLC queries) and filesystem (YAML)
internal/security/     credentials and central redaction
internal/config/       typed, validated configuration
internal/observability structured logging and correlation IDs
internal/plugins/      internal extension registry
ui/tui/                Bubble Tea model, views, components and keys
pkg/extensions/        public, versioned extension interfaces (when stable)
tests/                 integration and e2e suites
docs/                  PRD, architecture, roadmap, ADRs
```

**Stack:** Go · Cobra · Bubble Tea and Lip Gloss · SQLite and SQLC · Viper (typed config) · `net/http` and `httptrace` · Zerolog · GitHub Actions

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
- [Roadmap](docs/roadmap.md): six phases over about 12 weeks to v1.0
- [Architecture Decision Records](docs/adr/)

## Roadmap at a glance

| Phase | Focus | Exit deliverable |
|-------|-------|------------------|
| 1 | Foundation and HTTP engine | Functional HTTP CLI |
| 2 | Workspaces, collections, environments, auth, initial TUI | Local API workspace |
| 3 | Automated testing and workflows | Test and workflow runner |
| 4 | OpenAPI, Postman, diagnostics | Interoperable toolkit |
| 5 | Performance engine, extensions, hardening | Release candidate |
| 6 | Stabilisation, docs, packaging | **v1.0** |

## License

APIBox is released under the [MIT License](LICENSE).

# 0001. Modular monolith instead of microservices

- **Status:** Accepted
- **Date:** 2026-12-16

## Context

APIBox is a local-first developer tool that ships as one native executable. It has no hosted backend, and the only remote dependency during normal use is the API the user targets. The CLI, the TUI, the test runner and the workflow engine must share identical request semantics.

## Decision

Build APIBox as a single Go module and executable, organised into layered packages (presentation → application → domain → infrastructure ports). Enforce the boundaries by package layout under `internal/` and by lint rules (`depguard` keeps `internal/domain` free of CLI, TUI, storage and transport imports).

## Alternatives considered

- **Microservices or a client-server split.** These add deployment, IPC and versioning costs for no user benefit in a local tool, and they contradict the local-first principle.
- **A flat package structure.** It is faster to start, but it erodes the "one execution engine" guarantee as the CLI and TUI grow.

## Consequences

- One binary to build, test and distribute across platforms.
- The boundaries are a matter of convention plus lint, so reviewers must enforce dependency direction.
- Out-of-process plugins (see ADR 0008) remain possible later without restructuring the core.

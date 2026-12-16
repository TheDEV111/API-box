# 0012. Inferred-dependency DAG with a single-coordinator scheduler

- **Status:** Accepted
- **Date:** 2026-12-17

## Context

Workflows must run independent steps in parallel, with bounded concurrency, retries, failure policies, deadlines and cycle detection. Authors shouldn't have to hand-maintain dependency lists that can drift from what the steps actually use. Parallelism must not make results depend on timing, and the implementation must pass the Go race detector against real local servers.

## Decision

Implement the engine in the leaf package `internal/dag`:

- **Dependencies are inferred, not declared.** The AXL checker collects every `steps.<id>` reference in a step's templates, assertions, extractions, condition and retry settings. Each reference becomes an edge. An optional `after: [...]` adds ordering-only edges for side effects that carry no data, such as cleanup.
- **Validate before running.** Check for unique IDs, unknown steps and unknown fields. Run Kahn's topological sort, and if it finds a cycle, extract the concrete cycle path with a DFS. Each edge in the reported path points to the reference that created it. All of this happens before any request is sent.
- **One coordinator goroutine owns all mutable state.** That state is step statuses, remaining-dependency counts, recorded outputs and the ready queue. A bounded worker pool receives immutable inputs (the step and a snapshot of its ancestors' outputs) and returns outcomes over a channel.
- **Isolation.** A step writes only to `steps.<id>.*`. Every read creates an edge, so a step can only read outputs that are final before it starts. Results are therefore independent of scheduling order.
- **Retries run in the worker.** Backoff can be cancelled. POST and PATCH are never retried unless the step opts in.
- **Failure policies.** `stop` cancels the run context. `continue` skips the descendants of a failed step.
- **Concurrency is opt-in.** The default concurrency is 1, and a configured cap applies.

## Alternatives considered

- **Explicit `depends_on` lists.** They are simple, but they drift from the actual data use. A missing entry becomes a race, and an extra entry silently removes parallelism.
- **A shared variable map protected by a mutex.** It is race-free, but results would depend on completion order.
- **Spawning a goroutine per ready step.** Concurrency would be unbounded, and the scheduler would be harder to cancel and observe.
- **A third-party DAG library.** It would add a dependency, and it would not fit our inference and verification hooks.

## Consequences

- The graph follows directly from the program, so missing dependencies can't occur.
- Race freedom follows from the design. The `-race` suite and the 100-run determinism test confirm it.
- Ordering without data flow must use `after`.
- `workflow check --graph` makes the inferred structure visible for review.

# 0012. Single-coordinator DAG scheduler with ancestor-only data flow

- **Status:** Accepted
- **Date:** 2026-12-17

## Context

Workflows must run independent steps in parallel, with bounded concurrency, retries, failure policies, deadlines and cycle detection. Parallelism must not make results depend on timing, and the implementation must pass the Go race detector against real local servers.

## Decision

Implement the scheduler in the leaf package `internal/dag`:

- **Validate before running.** Check for unique IDs and unknown dependencies, then run Kahn's topological sort. If it finds a cycle, extract the concrete cycle path with a DFS and report it. Compute each step's ancestor set as a bitset. All of this happens before any request is sent.
- **One coordinator goroutine owns all mutable state.** That state is step statuses, remaining-dependency counts, recorded outputs and the ready queue. A bounded worker pool receives immutable inputs and returns outcomes over a channel.
- **Ancestor-only data flow.** A step writes only to `steps.<id>.*` and reads an immutable snapshot of its ancestors' outputs. The AXL checker rejects references to non-ancestor steps. Together these make results independent of scheduling order.
- **Retries run in the worker.** Backoff can be cancelled. POST and PATCH are never retried unless the step opts in.
- **Failure policies.** `stop` cancels the run context. `continue` skips the descendants of a failed step.
- **Concurrency is opt-in.** The default concurrency is 1, and a configured cap applies.

## Alternatives considered

- **A shared variable map protected by a mutex.** It is race-free, but results would still depend on completion order, which is nondeterministic.
- **Spawning a goroutine per ready step.** Concurrency would be unbounded, and the scheduler would be harder to cancel and observe.
- **A third-party workflow or DAG library.** It would add a dependency, and our extraction scoping and verification hooks would not fit it well.

## Consequences

- Race freedom follows from the design. The `-race` suite confirms it rather than being the only safeguard.
- The 100-run determinism test is meaningful because the design guarantees determinism.
- Workflows can't pass data between parallel siblings. Authors must declare a dependency, which is the intended behaviour.

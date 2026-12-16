# 0011. Purpose-built expression language (AXL)

- **Status:** Accepted
- **Date:** 2026-12-17

## Context

APIBox evaluates dynamic values in four places: templates (`{{ }}`), assertions, extractions and conditions. The PRD forbids arbitrary Go template execution on workspace files and rules out a scripting runtime for v1. Variable precedence, secret redaction and workflow determinism all depend on how expressions are resolved. The project also needs a substantial, verifiable core feature.

## Decision

Design and implement one small expression language, AXL, with a hand-written lexer, a Pratt parser, a static checker and a tree-walking evaluator, in the leaf package `internal/lang`.

- Expression-only. There are no loops, no assignment, no user-defined functions and no I/O, and every expression terminates.
- Values follow the JSON data model, plus durations and byte sizes. Numbers are lossless, and types are never converted implicitly between strings and numbers.
- AXL uses its own path syntax (`body.items[0].id`) instead of JSONPath.
- A sensitivity flag propagates from secret inputs to every derived value.
- The parser recovers from errors and reports line and column diagnostics. Golden tests in `internal/lang/testdata/parse_errors/` pin them.
- A conformance table of workflow programs (`tests/conformance/`) and expression cases (`internal/lang/testdata/expressions/`) are the normative specification. Every grammar change starts with conformance cases.
- The grammar is frozen for v1. Proposals for loops, assignment or user-defined functions are out of scope.

## Alternatives considered

- **Go `text/template`.** It is unsafe on untrusted files, its error positions are poor, and it has no static checking or secret tracking.
- **An embedded engine (CEL, expr-lang).** These are mature and fast, but we would not control the error messages or the sensitivity tracking. They would also add a large dependency, and they would not infer dependencies from our workflow graph. They would also remove the core engineering work this project is meant to demonstrate.
- **Structured YAML assertions (`status: {equals: 200}`).** They are verbose, they can't express combinations, and templates and conditions would still need a separate mechanism.

## Consequences

- We own a parser, so we must fuzz it and keep the conformance table complete.
- Templates, assertions, extractions and conditions share one implementation and one set of error formats.
- Static checking catches errors before any request is sent.
- Deterministic parallel execution becomes enforceable at check time (see ADR 0012).

# Architecture Decision Records

Major decisions are recorded here as `NNNN-short-title.md`, using [template.md](template.md).
Each ADR states its context, decision, alternatives, consequences and status.

| # | Decision | Status |
|---|----------|--------|
| [0001](0001-modular-monolith.md) | Modular monolith instead of microservices | Accepted |
| 0002 | Go standard HTTP transport as the foundation | Planned |
| 0003 | SQLite for local structured state | Planned |
| 0004 | YAML for portable project definitions | Planned |
| 0005 | Shared application services for CLI and TUI | Planned |
| 0006 | OS-backed credential storage | Planned |
| 0007 | Declarative tests before arbitrary scripting | Planned |
| 0008 | Internal interfaces before external plugin execution | Planned |
| 0009 | Bounded worker pool for performance testing | Planned |
| 0010 | Explicit file/database synchronisation model | Planned |
| [0011](0011-axl-expression-language.md) | Purpose-built expression language (AXL) | Accepted |
| [0012](0012-dag-scheduler.md) | Single-coordinator DAG scheduler with ancestor-only data flow | Accepted |

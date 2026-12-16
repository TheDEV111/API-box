// Package dag validates workflow graphs (unique IDs, dependencies, cycle
// detection) and runs steps in parallel through a single-coordinator
// scheduler with bounded workers, retries and failure policies.
// It depends only on the standard library and internal/lang.
// See docs/architecture.md section 12 and PRD Feature 5.3.
package dag

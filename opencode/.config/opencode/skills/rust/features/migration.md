# Porting Legacy Code to Rust

Treat a port as a behavior-preserving rewrite followed by deliberate optimization, not a line-by-line translation. Establish an executable oracle and a measured baseline before changing the implementation.

Before building or running code from an unfamiliar repository, resolve the build and run commands and working directory, inspect them, and confirm them with the user. Treat cloned code as untrusted.

## Baseline and parity

Capture representative inputs, golden outputs, error paths, and edge cases from the legacy program. Record the build and run commands, hardware, input distribution, and metrics such as wall time and peak memory.

Compare the Rust port against the legacy oracle across deterministic seeds. Define the comparison before running it:

- exact equality for discrete outputs, ordering, and errors;
- absolute and relative tolerance for floating-point values, with an explicit NaN, infinity, and signed-zero policy;
- controlled seed generation and iteration order.

Keep every failing seed as a regression case. Root-cause a divergence before changing the tolerance; an epsilon that hides a logic difference is not parity. See `testing.md` and `numeric.md`.

## Safety and structure

Default new and fully ported crates to safe Rust. Put `#![forbid(unsafe_code)]` at the crate root when the crate has no FFI or other justified unsafe requirement; it constrains the crate, not its dependencies. Replace legacy raw pointers, manual allocation, and mutable globals with ownership, slices, and explicit state before considering an unsafe escape hatch.

Port domain types and invariants before porting call sites. Replace out-parameters with return values, boolean mode flags with enums or builders, and shared mutable state with ownership or message passing. Keep functions and control flow reviewable; decompose deeply nested imperative loops into named operations or iterators. Split monoliths around behavior boundaries; a file-size target is a review heuristic, not a language rule.

## Staged performance

Measure each stage on the same workload, target, and hardware:

1. legacy baseline;
2. idiomatic safe Rust;
3. data-oriented layout or SIMD where the access pattern supports it;
4. profile-guided optimization.

Report wall time, throughput, peak memory, allocation count, and code size where they matter. Do not claim a speedup from a different workload, a microbenchmark, or a debug build. Keep the benchmark commands, environment, and results with the change; migration telemetry is evidence, not a production monitoring substitute. See `performance.md`, `memory.md`, and `optimization.md`.

## Verification gates

Before cutover, run the repository's formatter and linter on the supported feature matrix, then unit, integration, doc, and property tests. Add Miri, sanitizers, or fuzzing where unsafe code or untrusted parsing is involved. Coverage (for example, 95% branch coverage) can be a project gate, but it is not proof of correctness; a failing parity seed remains a test. Work in bounded fix-and-retest cycles; if a failure remains after the agreed budget, record the gap rather than looping indefinitely.

Remove the legacy path only after the replacement handles the documented behavior, error cases, and operational limits. Record intentional behavior changes and remaining gaps.

## Load next

- Unsafe policy: `unsafe.md`
- Ownership and state: `ownership.md`
- Differential tests: `testing.md`
- Numeric tolerance: `numeric.md`
- Data layout: `memory.md`
- Optimization stages: `optimization.md`
- Call-site reshaping: `api-design.md`
- Module layout: `project-structure.md`
- Error behavior: `domain-error.md`
- Wire compatibility: `serde.md`
- Documentation contracts: `documentation.md`

## Attribution

Migration guidance adapted from Google's [`migrate-to-rust`](https://github.com/google/skills/blob/main/skills/developers/migrate-to-rust/SKILL.md) skill (Apache-2.0).

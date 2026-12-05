---
name: rust
description: Use for Rust implementation, review, migration, API design, async/concurrency, unsafe code, Cargo, testing, or performance work. Load only the guides that match the decision.
invocation_policy: automatic
---

# Rust

This file routes Rust work. Read the matching feature guide before answering or editing; do not answer from this index alone. Load adjacent guides when a task crosses a boundary, and proceed with general Rust knowledge when no guide matches.

## Preflight

Inspect the target crate before proposing code: `Cargo.toml`, workspace configuration, `rust-version`, edition, selected toolchain, enabled dependency features, and relevant runtime or framework. Treat the locally installed compiler as distinct from the crate's MSRV. Mark nightly-only, version-sensitive, and crate-specific guidance explicitly.

Follow repository conventions where they remain safe and correct. Preserve public APIs and serialized formats unless the change is deliberately breaking. Make the smallest sound change; add an abstraction or optimization only when the requirement or a measurement justifies it.

## Feature guides

| Decision or work | Read |
|---|---|
| Ownership, borrowing, lifetimes, interior mutability, `Copy` vs `Clone` | `features/ownership.md` |
| `Result`, `Option`, error types, propagation, context | `features/error-handling.md` |
| Error classification, retries, fallback, resilience at boundaries | `features/domain-error.md` |
| Resource ownership, `Drop`, guards, pools, transactions | `features/lifecycle.md` |
| Unsafe, FFI, raw pointers, `MaybeUninit`, `Send`/`Sync` | `features/unsafe.md` |
| Public APIs, builders, compatibility, `#[must_use]` | `features/api-design.md` |
| Traits, generics, dispatch, dyn compatibility | `features/traits.md`, `features/zero-cost.md` |
| Newtypes, type-state, invariants, `PhantomData` | `features/type-safety.md`, `features/type-driven.md` |
| Naming, casing, API vocabulary | `features/naming.md` |
| Closures, callbacks, `Fn` bounds | `features/closures.md` |
| Conversions, `From`/`TryFrom`/`FromStr` | `features/conversions.md` |
| Pattern matching, destructuring, `let ... else` | `features/patterns.md` |
| Async runtime, cancellation, channels, spawning | `features/async.md` |
| Threads, locks, atomics, parallelism | `features/concurrency.md` |
| Numeric range, overflow, casts, floats | `features/numeric.md` |
| Serialization and wire compatibility | `features/serde.md` |
| Collections and memory layout/allocation | `features/collections.md`, `features/memory.md` |
| Measured runtime or build optimization | `features/performance.md`, `features/optimization.md` |
| Tests, property tests, concurrency tests | `features/testing.md` |
| Documentation and doctests | `features/documentation.md` |
| Logging, tracing, diagnostics | `features/observability.md` |
| Macros and code generation | `features/macros.md` |
| Const evaluation and const generics | `features/const-compiletime.md` |
| Domain models and domain vocabulary | `features/domain-modeling.md` |
| Crate/module layout, workspaces, MSRV | `features/project-structure.md` |
| Dependencies, feature flags, FFI, bindings | `features/ecosystem.md` |
| Clippy, rustfmt, CI lint policy | `features/linting.md` |
| Porting legacy code, behavior parity, staged performance | `features/migration.md` |
| Review risks | `features/anti-patterns.md` |

For a review, read `features/anti-patterns.md` and the guides for each changed concern; for a port, also read `features/migration.md`. Some feature guides link to deeper notes under `features/patterns/`; follow those links when the task needs detail.

## Domain guides

Read the domain guide alongside the feature guides that govern the concrete decision:

| Domain | Read | Also read |
|---|---|---|
| HTTP services and clients | `domain-web/SKILL.md` | `features/async.md`, `features/concurrency.md`, `features/error-handling.md`, `features/observability.md` |
| Command-line applications | `domain-cli/SKILL.md` | `features/error-handling.md`, `features/project-structure.md`, `features/async.md` when applicable |
| Financial systems | `domain-fintech/SKILL.md` | `features/numeric.md`, `features/domain-modeling.md`, `features/error-handling.md`, `features/observability.md` |

## Cross-cutting rules

- For a rewrite or port, establish a behavioral baseline and parity tests before optimizing.
- Validate and convert untrusted input into domain types at external boundaries.
- Add context at meaningful semantic or ownership transitions.
- Propagate errors to a deliberate handling boundary; report or log once there.
- Choose synchronization, representation, dependencies, and optimization from required semantics and measured workload, not from defaults.

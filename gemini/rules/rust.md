---
trigger: model_decision
description: Rust development standards, modern edition idioms, and safety conventions. Activate when reading, writing, reviewing, or debugging Rust code or Cargo.toml projects.
---

# Rust Development Standards

## 1. Edition & Stdlib First
- Check `edition` (`2021` / `2024`) and `rust-version` in `Cargo.toml`. Prefer stdlib `std::sync::LazyLock` / `OnceLock`, `std::thread::scope`, and native `async fn` in traits (avoid `lazy_static!`, `once_cell`, or `#[async_trait]` unless `dyn Trait` is required).

## 2. Ownership, Types & Error Design
- **Borrow Over Clone**: Prefer borrowing, slicing (`&str`, `&[T]`), `impl AsRef<Path>`, or `Cow<'_, str>` over `.clone()` workarounds.
- **Make Illegal States Unrepresentable**: Model domain invariants with `enum` ADTs and Newtypes rather than raw primitives or boolean flags; eagerly derive `Debug, Clone, PartialEq, Eq, Hash, Default` on public types.
- **No `.unwrap()` in Production**: Propagate with `?` / `.context(...)`, or use `.expect("invariant rationale")` only for provably unreachable failures.
- **Library vs. Binary Errors**: Use structured enumerable errors (`thiserror`) in libraries and `anyhow` / `eyre` with I/O context in binaries. Mark important pure functions and guards `#[must_use]`.
- **Safe Rust**: Avoid `unsafe` unless required by FFI or a proven bottleneck; every `unsafe` fn/block must document its safety invariants (`# Safety` / `// SAFETY: ...`).

## 3. Async & Verification (Targeted First)
- **Never Block Async Executors**: Offload blocking stdlib I/O or heavy CPU loops via `tokio::task::spawn_blocking` / `tokio::fs`; never hold a `std::sync::MutexGuard` across `.await`.
- Place unit tests in `#[cfg(test)] mod tests` (`use super::*;`).
- Verify targeted crates first: `cargo fmt --check`, `cargo clippy -- -D warnings`, and `cargo test <test_name>` (or `-p <crate>`).

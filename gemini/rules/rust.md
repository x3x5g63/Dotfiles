---
trigger: model_decision
description: Rust development standards, modern edition idioms, and safety conventions. Activate when reading, writing, reviewing, or debugging Rust code or Cargo.toml projects.
---

# Rust Development Standards

Follow idiomatic Rust conventions ([Rust API Guidelines](https://rust-lang.github.io/api-guidelines/), [Effective Rust](https://www.lurklurk.org/effective-rust/), and `clippy` pedantic/idiomatic lints).

## 1. Modern Rust Edition & Version-Aware Syntax Sugar

- **Target Edition & MSRV**: Inspect `edition` (`2021` or `2024`) and `rust-version` in `Cargo.toml`. Always prioritize modern language syntax sugar and stdlib APIs supported by the project's toolchain over legacy boilerplate:
  - **Pattern Matching & Control Flow**:
    - Use `let ... else { return/break/continue ... };` for early returns on refutable patterns instead of deeply nested `if let` or `match`.
    - Use `if let` / `while let` chains (`if let Some(a) = x && let Ok(b) = y`) where supported (Edition 2024 / Rust 1.88+) to flatten nested conditionals.
    - Use inline format variable capture (`format!("{user_id}")`, `println!("{err:?}")`) instead of positional arguments.
  - **Modern Initialization & Static State**:
    - Use stdlib `std::sync::LazyLock` and `std::sync::OnceLock` (or `std::cell::LazyCell` / `OnceCell`) instead of external `lazy_static!` or `once_cell` crates.
    - Use `std::thread::scope` for borrowing non-`'static` data across threads instead of unnecessary `Arc` cloning.
  - **Async & Traits (Rust 1.75–1.85+ / Edition 2024)**:
    - Use native `async fn` in traits and return-position `impl Trait` in traits (RPITIT) instead of the `#[async_trait]` macro unless dynamic dispatch (`dyn Trait`) is explicitly required.
    - Use native async closures (`async move |x| { ... }`) on Rust 1.85+ / Edition 2024.
    - Be aware of Edition 2024 RPIT lifetime capture rules (`use<..>` precise capturing syntax when restricting captured lifetimes).
  - **Modern Stdlib Helpers**:
    - Use `Option::is_none_or` and `Result::is_ok_and` / `Option::is_some_and` instead of verbose `.map_or(false, ...)` or `match`.
    - Use `[T]::split_at_checked`, `Duration::from_mins`/`abs_diff`, `io::Error::other(err)` (Rust 1.74+), and `c"..."` C-string literals (Rust 1.77+).

## 2. Ownership, Borrowing & Zero-Cost Ergonomics

- **Borrow Over Clone**: Do not sprinkle `.clone()` solely to appease the borrow checker. Prefer borrowing, slicing (`&[T]`, `&str`), or `Cow<'_, str>` when mutation is conditional.
- **Flexible Function Signatures**: Accept borrowed views in parameters (`&str` over `&String`, `&[T]` over `&Vec<T>`, `impl AsRef<Path>` for file paths) while returning owned types (`String`, `Vec<T>`, `PathBuf`) when allocating.
- **Iterator Pipelines**: Prefer clear iterator chains (`.iter().filter(...).map(...).collect()`) and `FromIterator` / `IntoIterator` over manual indexed mutation loops unless imperative loops are significantly clearer or use early `?'` returns.
- **Smart Conversion Traits**: Implement `From` (which automatically provides `Into`), `TryFrom`, `AsRef`, and `Deref` (only for smart pointers, never to simulate inheritance).

## 3. Error Handling & Panic Discipline

- **No `.unwrap()` in Production Paths**: Never use `.unwrap()` in library or production application logic.
  - Propagate recoverable errors with `?`, `.context(...)`, or combinators (`.ok_or`, `.ok_or_else`, `.map_err`).
  - If an invariant is provably guaranteed, use `.expect("clear invariant rationale why this cannot fail")`.
- **Library vs. Application Errors**:
  - **Libraries**: Define structured, enumerable error types (using `thiserror` or manual `std::error::Error` + `Display` implementations) so callers can match failure variants.
  - **Applications / Binaries**: Use `anyhow` / `eyre` (or a top-level application error enum) with rich context at I/O boundaries.
- **`#[must_use]`**: Annotate important pure functions, builders, and custom result/guard types with `#[must_use]`.

## 4. Type System & API Design

- **Make Illegal States Unrepresentable**: Use algebraic data types (`enum`) and the **Newtype pattern** (`struct UserId(u64);`) instead of raw primitives or boolean flags.
- **Standard Derives**: Eagerly derive standard traits on public data types where applicable: `#[derive(Debug, Clone, PartialEq, Eq, Hash, Default)]`.
- **Safe Rust by Default**: Avoid `unsafe` blocks unless interfacing with FFI or proving a critical performance bottleneck. Every `unsafe fn` must document `# Safety` requirements, and every `unsafe` block must carry a `// SAFETY: ...` comment explaining why all invariants hold.

## 5. Async & Concurrency

- **Never Block the Async Executor**: In `tokio` / async contexts, never call blocking stdlib I/O (`std::fs`, `std::net`, `std::thread::sleep`) or heavy CPU loops directly on async worker threads; use `tokio::fs`, `tokio::time::sleep`, or offload to `tokio::task::spawn_blocking`.
- **Lock Contention**: Prefer `parking_lot` or `std::sync::Mutex` for short synchronous critical sections (never hold a sync `MutexGuard` across an `.await` point); use `tokio::sync::Mutex` only when the lock must be held across `.await`.

## 6. Testing & Verification

- **Unit & Doc Tests**: Place unit tests in a `#[cfg(test)] mod tests` block using `use super::*;`; keep public API examples tested in doc comments.
- **Verification (Targeted First)**: Format touched files with `cargo fmt --check`, lint affected targets/packages with `cargo clippy -- -D warnings`, and run targeted tests (`cargo test <test_name>` or `-p <crate>`) before running full workspace suites on cross-cutting changes.

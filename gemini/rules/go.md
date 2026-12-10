---
trigger: model_decision
description: Go development standards and idiomatic conventions. Activate when reading, writing, reviewing, or debugging Go code or go.mod projects.
---

# Go Development Standards

## 1. Version-Aware Stdlib First

- Check the `go` directive in `go.mod` first and prefer modern stdlib APIs supported by that version over legacy patterns or external libraries (`log/slog`,
  `slices`/`maps`/`cmp`, `errors.Join`, `iter.Seq`, `os.Root`, `t.Context()`, `b.Loop()`).

## 2. Error Handling, Context & Resource Lifecycle

- **Handle Once & Inspect Properly**: Either log and handle an error, or wrap and return it (`fmt.Errorf("action: %w", err)`)—never log and return at every
  layer. Inspect errors with `errors.Is` / `errors.As`.
- **No `panic` in Business Logic**: Reserve `panic` strictly for unrecoverable startup initialization failures.
- **Context Discipline**: Pass `ctx context.Context` as the first parameter; never store it in a struct. Immediately `defer cancel()` after
  `WithTimeout`/`WithCancel`, and check `ctx.Err()` / `<-ctx.Done()` in long-running loops.
- **Close Resources**: Always `defer` closing `http.Response.Body`, files, and DB rows/connections.

## 3. Concurrency & Hot-Path Allocations

- **No Fire-and-Forget Goroutines**: Every goroutine must have a clear exit path (`ctx`, channel, `sync.WaitGroup`, or `errgroup.WithContext`).
- **Channel & Mutex Discipline**: Only the sender closes a channel; never embed `sync.Mutex`/`sync.RWMutex` in exported structs (document which fields a mutex
  protects).
- **Avoid Obvious Allocations**: Use `strings.Builder` for string concatenation in loops, and pre-allocate slices/maps when capacity is known
  (`make([]T, 0, n)`).

## 4. Package, Interface & DI Design

- **Consumer-Side Interfaces**: Define small interfaces (1–3 methods) in the **consuming** package (_accept interfaces, return structs_); never use pointers to
  interfaces.
- **Explicit Wiring & Naming**: Inject dependencies via constructors (`NewService(...)`); avoid `init()` side effects, mutable package globals, circular
  dependencies, generic `utils/`/`common/` packages (keep private code in `internal/`), package-name stuttering (`http.Server`, not `http.HTTPServer`), and
  `Get` prefixes on getters.

## 5. Testing & Verification (Targeted First)

- Use table-driven tests with `t.Run`, `t.Helper()`, and `t.Cleanup()`; isolate integration tests behind build tags (`//go:build integration`).
- Format touched files with `goimports` + `gofumpt` (fallback `gofmt`).
- Verify affected packages first: `go test -race ./path/to/pkg` and `golangci-lint run ./path/to/pkg/...` (falling back to `-c ~/.config/nvim/.golangci.yml`
  when the project has no `.golangci.*`); run `./...` only for cross-cutting changes.

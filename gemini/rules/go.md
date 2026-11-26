---
trigger: model_decision
description: Go development standards and idiomatic conventions. Activate when reading, writing, reviewing, or debugging Go code or go.mod projects.
---

# Go Development Standards

Follow idiomatic Go conventions ([Effective Go](https://go.dev/doc/effective_go), [Google Go Style Guide](https://google.github.io/styleguide/go/), [Uber Go Style Guide](https://github.com/uber-go/guide/blob/master/style.md)).

## 1. Modern Go Idioms & Stdlib First (Version-Aware)

- **Target Version Detection**: Check the `go` directive in `go.mod` first. Always prefer the newest standard library APIs and syntax sugar supported by the project's Go version rather than legacy patterns or third-party utilities:
  - **Go 1.18+**: Use `any` (never `interface{}`), type parameters/generics for type-safe collections/helpers, `strings.Cut` / `bytes.Cut` (instead of `Index` + slicing), `net/netip` (instead of `net.IP`), and `atomic.Bool` / `atomic.Int64` / `atomic.Pointer[T]`.
  - **Go 1.20+**: Use `errors.Join` for multi-error aggregation, `context.WithCancelCause` / `context.Cause`, and `http.NewResponseController`.
  - **Go 1.21+**: Use built-in `min`, `max`, and `clear`; stdlib `slices`, `maps`, and `cmp` packages (`cmp.Or` for default fallback values); structured logging via `log/slog`; `sync.OnceFunc` / `sync.OnceValue` / `sync.OnceValues`; and `context.WithoutCancel` / `context.AfterFunc`.
  - **Go 1.22+**: Rely on per-iteration loop variable scoping (never write redundant `v := v` rebindings); use `for i := range n` integer ranges; use enhanced `net/http.ServeMux` method and wildcard routing (`"GET /items/{id}"`) instead of external routers when stdlib suffices; use `math/rand/v2` and `slices.Concat`.
  - **Go 1.23+**: Use range-over-func iterators (`iter.Seq`, `iter.Seq2`) with `slices.Collect`, `slices.Sorted`, `maps.Keys`, `maps.Values`, `maps.Collect`; rely on automatic `time.Timer` / `time.Ticker` GC recovery and clean `Stop()` channel draining.
  - **Go 1.24+**: Use `t.Context()` in tests (instead of manual `context.WithCancel` + `t.Cleanup`), `b.Loop()` in benchmarks (instead of `for i := 0; i < b.N; i++`), `omitzero` struct JSON tag, generic type aliases, and `os.Root` for traversal-safe filesystem access.
- **No Deprecated APIs**: Never use `io/ioutil`, `math/rand.Seed`, `strings.Title`, or `reflect.SliceHeader`.

## 2. Error Handling

- **Never Ignore Errors**: Explicitly check and handle every returned `error`.
- **Wrap & Inspect**: Wrap errors with context via `fmt.Errorf("action: %w", err)` (or `errors.Join` for parallel/cleanup errors) and inspect with `errors.Is` / `errors.As`.
- **Handle Once**: Either log and handle an error, or wrap and return it—never log and return the same error at every layer.
- **No `panic` in Business Logic**: Reserve `panic` strictly for unrecoverable startup initialization failures.
- **Return Style**: Prefer `(result, error)` over named return values unless needed for documentation or deferred error modification.

## 3. Context & Resource Lifecycle

- **First Parameter**: Pass `ctx context.Context` as the first parameter of I/O, RPC, service, and repository functions; never store `context.Context` in a struct.
- **Always Cancel**: Pair `context.WithTimeout` / `context.WithCancel` immediately with `defer cancel()`.
- **Close Resources**: Always `defer` closing `http.Response.Body`, files, and DB rows/connections, checking close errors where writes matter.
- **Respect Cancellation**: Check `ctx.Err()` or `select` on `<-ctx.Done()` in long-running loops.

## 4. Concurrency

- **No Fire-and-Forget Goroutines**: Every goroutine must have a clear exit path (`ctx`, channel, `sync.WaitGroup`, or `errgroup.WithContext`).
- **Protect Shared State**: Never embed `sync.Mutex` / `sync.RWMutex` directly in exported structs; document which fields a mutex protects.
- **Channel Ownership**: Only the sender closes a channel.
- **Race Safety**: Verify concurrent code with `go test -race`.

## 5. Package, Interface & DI Design

- **Consumer-Side Interfaces**: Define interfaces in the **consuming** package (*accept interfaces, return structs*). Keep interfaces small (1–3 methods); never use pointers to interfaces.
- **Explicit Wiring**: Inject dependencies via constructors (`NewService(...)`); avoid `init()` side effects and mutable package globals.
- **Clean Boundaries**: Put private packages under `internal/`; avoid generic `utils/` or `common/` dumping grounds and circular dependencies.

## 6. Naming & Performance

- **Idiomatic Naming**: Use `camelCase`/`PascalCase` (no `snake_case` except `_test.go` / OS-arch suffixes), avoid package-name stuttering (`http.Server`, not `http.HTTPServer`), and omit `Get` prefixes on getters (`u.Name()`).
- **Short Receivers**: Use consistent 1–2 letter receiver names (e.g., `r *Repo`).
- **Hot Paths**: Pre-allocate slices/maps when capacity is known (`make([]T, 0, n)`) and use `strings.Builder` for loop concatenation.

## 7. Testing & Tooling

- **Table-Driven Tests**: Use table-driven tests with `t.Run`, mark helpers with `t.Helper()`, clean up with `t.Cleanup()`, and use `t.Context()` (Go 1.24+) and `b.Loop()` for benchmarks.
- **Isolation**: Keep unit tests fast in `*_test.go` alongside code; isolate integration tests behind build tags (e.g., `//go:build integration`).
- **Verification (Targeted First)**:
  - Format touched files with `goimports` + `gofumpt` (installed in `$GOPATH/bin`; fallback to `gofmt`).
  - Verify affected packages first (`go test -race ./path/to/pkg` and `golangci-lint run ./path/to/pkg/...`, falling back to `-c ~/.config/nvim/.golangci.yml` when the project has no `.golangci.*`); run full `./...` suites only for cross-cutting changes.

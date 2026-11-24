---
trigger: model_decision
description: Go development standards and idiomatic conventions. Activate when reading, writing, reviewing, or debugging Go code or go.mod projects.
---

# Go Development Standards

Follow idiomatic Go conventions ([Effective Go](https://go.dev/doc/effective_go), [Google Go Style Guide](https://google.github.io/styleguide/go/), [Uber Go Style Guide](https://github.com/uber-go/guide/blob/master/style.md)).

## 1. Modern Go & Stdlib First

- **Version Awareness**: Target the Go version declared in `go.mod`; do not use features newer than the project's target version or deprecated APIs.
- **Standard Library First**: Prefer stdlib (`log/slog`, `slices`, `maps`, `cmp`, `errors.Join`, `net/http`) over third-party dependencies unless stdlib is insufficient.
- Use `any` instead of `interface{}` and modern loop/stdlib idioms.

## 2. Error Handling

- **Never Ignore Errors**: Explicitly check and handle every returned `error`.
- **Wrap & Inspect**: Wrap errors with context via `fmt.Errorf("action: %w", err)` and inspect with `errors.Is` / `errors.As`.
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

- **Consumer-Side Interfaces**: Define interfaces in the **consuming** package (_accept interfaces, return structs_). Keep interfaces small (1–3 methods); never use pointers to interfaces.
- **Explicit Wiring**: Inject dependencies via constructors (`NewService(...)`); avoid `init()` side effects and mutable package globals.
- **Clean Boundaries**: Put private packages under `internal/`; avoid generic `utils/` or `common/` dumping grounds and circular dependencies.

## 6. Naming & Performance

- **Idiomatic Naming**: Use `camelCase`/`PascalCase` (no `snake_case` except `_test.go` / OS-arch suffixes), avoid package-name stuttering (`http.Server`, not `http.HTTPServer`), and omit `Get` prefixes on getters (`u.Name()`).
- **Short Receivers**: Use consistent 1–2 letter receiver names (e.g., `r *Repo`).
- **Hot Paths**: Pre-allocate slices/maps when capacity is known (`make([]T, 0, n)`) and use `strings.Builder` for loop concatenation.

## 7. Testing & Tooling

- **Table-Driven Tests**: Use table-driven tests with `t.Run`, mark helpers with `t.Helper()`, and clean up with `t.Cleanup()`.
- **Isolation**: Keep unit tests fast in `*_test.go` alongside code; isolate integration tests behind build tags (e.g., `//go:build integration`).
- **Verification**: Format with `gofmt`/`goimports` and verify with `go vet ./...`, `go test -race ./...`, and `golangci-lint` (if configured).

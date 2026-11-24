# Go Development Standards

Write readable, idiomatic Go conforming to [Effective Go](https://go.dev/doc/effective_go), [Google Go Style Guide](https://google.github.io/styleguide/go/), and [Uber Go Style Guide](https://github.com/uber-go/guide/blob/master/style.md).

## 1. Modern Go & Stdlib First
- **Version Awareness**: Target the Go version declared in `go.mod`; avoid features newer than the project's target version or deprecated patterns.
- **Standard Library First**: Prefer stdlib (`log/slog`, `slices`, `maps`, `cmp`, `errors.Join`, `net/http`) over adding third-party dependencies unless stdlib is insufficient.
- Use `any` instead of `interface{}` and modern Go idioms.

## 2. Modularity & Naming
- **Single Responsibility**: Keep functions focused and concise; split complex logic into well-named helpers.
- **Idiomatic Naming**: Use `camelCase`/`PascalCase` (no `snake_case` except `_test.go` and platform suffixes). Avoid package-name stuttering (`http.Server`, not `http.HTTPServer`) and `Get` prefixes on getters (`u.Name()`).
- **Receivers**: Keep method receivers short and consistent (1–2 letters, e.g., `func (r *Repository)`).
- **Package Boundaries**: Use `internal/` for non-exported packages; avoid generic `utils/` or `common/` packages.

## 3. Error Handling
- **No Silent Failures**: Always check and handle every returned `error`.
- **Wrap & Inspect**: Wrap errors with context using `fmt.Errorf("context: %w", err)` and inspect with `errors.Is` / `errors.As`.
- **Handle Once**: Either log and handle an error, or wrap and return it—never log and return the same error at every layer.
- **No `panic` in Business Logic**: Reserve `panic` strictly for unrecoverable startup failures.
- **Return Style**: Return `(result, error)` rather than named returns unless needed for documentation or deferred error handling.

## 4. Context & Resource Lifecycle
- **First Parameter**: Accept `ctx context.Context` as the first parameter in handlers, services, and repositories; never store `context.Context` in a struct field.
- **Always Cancel**: Pair `context.WithTimeout` / `context.WithCancel` immediately with `defer cancel()`.
- **Close Resources**: Always `defer` closing `http.Response.Body`, files, and DB rows/connections.
- **Respect Cancellation**: Check `ctx.Err()` or `<-ctx.Done()` in long-running loops and before expensive operations.

## 5. Concurrency
- **No Fire-and-Forget Goroutines**: Every goroutine must have a clear exit boundary (`ctx`, channel, `sync.WaitGroup`, or `errgroup.WithContext`).
- **Protect Shared State**: Never embed `sync.Mutex` / `sync.RWMutex` directly in exported structs; document synchronization invariants.
- **Channel Ownership**: Only the sender closes a channel.
- **Race Safety**: Verify concurrent code with `go test -race`.

## 6. Interface & Dependency Injection
- **Consumer-Side Interfaces**: Define interfaces in the package that **consumes** them (*accept interfaces, return structs*). Keep interfaces small (1–3 methods); avoid pointers to interfaces.
- **Explicit Wiring**: Inject dependencies via constructors (`NewService(repo Repository)`). Avoid `init()` side effects and mutable package globals.

## 7. Performance
- Use `strings.Builder` for string concatenation in loops or hot paths.
- Pre-allocate slices and maps when capacity is known (`make([]T, 0, length)`).
- Reuse buffers in hot loops to reduce allocations.

## 8. Testing & Verification
- **Table-Driven Tests**: Use table-driven tests with `t.Run`, mark test helpers with `t.Helper()`, and use `t.Cleanup()` for teardown.
- **Isolation**: Keep unit tests in `*_test.go` alongside the code; isolate integration tests behind build tags (e.g., `//go:build integration`).
- **Verification**: Format with `gofmt`/`goimports`, and run `go vet ./...`, `go test -race ./...`, and `golangci-lint` (when configured).

---
trigger: model_decision
description: Go development standards and idiomatic conventions. Activate when reading, writing, reviewing, or debugging Go code or go.mod projects.
---

# Go Development Standards

## 1. Version-Aware Stdlib First

- Check the `go` directive in `go.mod` first and prefer modern stdlib APIs supported by that version over legacy patterns or external libraries (`log/slog`,
  `slices`/`maps`/`cmp`, `errors.Join`, `iter.Seq`, `os.Root`, `t.Context()`, `b.Loop()`).

## 2. Error Handling & Concurrency

- **Handle Once**: Either log and handle an error, or wrap and return it (`fmt.Errorf("action: %w", err)`)—never log and return the same error at every layer.
- **No `panic` in Business Logic**: Reserve `panic` strictly for unrecoverable startup initialization failures.
- **No Fire-and-Forget Goroutines**: Every goroutine must have a clear exit path (`ctx`, channel, `sync.WaitGroup`, or `errgroup.WithContext`).
- **Channel & Mutex Discipline**: Only the sender closes a channel; never embed `sync.Mutex`/`sync.RWMutex` in exported structs (document which fields a mutex
  protects).

## 3. Package, Interface & DI Design

- **Consumer-Side Interfaces**: Define small interfaces (1–3 methods) in the **consuming** package (_accept interfaces, return structs_); never use pointers to
  interfaces.
- **Explicit Wiring**: Inject dependencies via constructors (`NewService(...)`); avoid `init()` side effects, mutable package globals, circular dependencies,
  and generic `utils/` or `common/` dumping grounds (keep private code in `internal/`).

## 4. Testing & Verification (Targeted First)

- Use table-driven tests with `t.Run`, `t.Helper()`, and `t.Cleanup()`; isolate integration tests behind build tags (`//go:build integration`).
- Format touched files with `goimports` + `gofumpt` (fallback `gofmt`).
- Verify affected packages first: `go test -race ./path/to/pkg` and `golangci-lint run ./path/to/pkg/...` (falling back to `-c ~/.config/nvim/.golangci.yml`
  when the project has no `.golangci.*`); run `./...` only for cross-cutting changes.

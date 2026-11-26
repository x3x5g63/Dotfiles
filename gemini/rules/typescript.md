---
trigger: model_decision
description: TypeScript 7 (Project Corsa / native Go compiler) and modern ECMAScript (ES2025+) development standards. Activate when reading, writing, reviewing, or debugging TypeScript/JavaScript (.ts, .tsx, .js, .jsx, .mts, .cts) or package.json/tsconfig.json projects.
---

# TypeScript 7 & Modern ECMAScript Standards

Follow strict, type-safe **TypeScript 7** conventions (native Go compiler / Project Corsa) and modern ECMAScript (`ES2025+`) idioms, aligned with `oxlint`, `oxfmt`, and native runtime type-stripping (Node.js / Bun / Deno).

## 1. TypeScript 7 Native Era & Erasable Syntax First

- **Erasable Syntax Only (`erasableSyntaxOnly`)**: Write pure, zero-runtime-emission TypeScript compatible with native runtime type-stripping and TS 7 defaults:
  - **Ban Runtime `enum` & `namespace`**: Never use `enum`, `const enum`, or runtime `namespace` declarations. Use literal union types (`type Status = "idle" | "loading" | "done"`) or `as const` objects (`const Status = { Idle: "idle", ... } as const`).
  - **Ban Class Parameter Properties**: Declare class fields explicitly instead of `constructor(public readonly x: number)` parameter properties.
  - **Ban Legacy Module & Assertion Syntax**: Never use `import =` / `export =`, `<Type>value` angle-bracket casts, or `/// <reference>` triple-slash directives.
- **Verbatim Module Syntax (`verbatimModuleSyntax`)**:
  - Always mark type-only imports and exports explicitly with `import type { Foo }` or `import { type Foo, bar }` and `export type { Foo }` so bundlers and the TS 7 parallel compiler can elide types without cross-file symbol resolution.
  - Use explicit file extensions (or `allowImportingTsExtensions` / `rewriteRelativeImportExtensions` where configured) for relative ESM imports when targeting native Node/ESM.
- **Isolated Declarations Ready (`isolatedDeclarations`)**:
  - When `isolatedDeclarations` is enabled or when authoring shared library public APIs, provide explicit parameter and return type annotations on **exported** functions, methods, and variables so parallel type-checkers (`tsc --checkers` / `oxc`) can emit `.d.ts` files per-file; in internal application/UI code, allow natural return-type inference when clear.
- **TypeScript 7 Modern Type Operators & Inference**:
  - **`satisfies` + `as const`**: Use `satisfies` (`const cfg = { ... } satisfies Config`) to validate shapes without widening literal inference; combine as `as const satisfies Config` for immutable validated configuration objects.
  - **`const` Type Parameters**: Use `function define<const T extends readonly string[]>(items: T)` to infer narrow readonly tuple/literal types at call sites without requiring callers to write `as const`.
  - **`NoInfer<T>`**: Wrap passive generic positions in `NoInfer<T>` (`function createFSM<S extends string>(initial: NoInfer<S>, states: S[])`) to prevent unintended type widening.
  - **Inferred Type Predicates & Control-Flow Narrowing**: Rely on TypeScript's automatic type predicate inference for `.filter(Boolean)` / `.filter((x) => x !== null)` instead of manual `as` casts, and use discriminated unions with exhaustive `satisfies never` checks in `switch`/`default` branches.
  - **Standard Decorators & Explicit Resource Management**:
    - Use Stage 3 ECMAScript standard decorators (never legacy `experimentalDecorators`).
    - Use `using` and `await using` with `[Symbol.dispose]()` / `[Symbol.asyncDispose]()` (`Disposable` / `AsyncDisposable` / `DisposableStack` / `AsyncDisposableStack`) for deterministic cleanup of locks, file handles, timers, and DB connections.

## 2. Modern ECMAScript Built-ins & Syntax Sugar (ES2024–ES2026+)

- **Iterator Helpers (ES2025)**: Use lazy `Iterator.prototype` helpers (`.map()`, `.filter()`, `.take()`, `.drop()`, `.flatMap()`, `.toArray()`, `Iterator.from()`) on large or infinite sequences/Maps/Sets to avoid intermediate array allocations.
- **Set Composition & Grouping (ES2024/ES2025)**:
  - Use native `Set` methods: `.union()`, `.intersection()`, `.difference()`, `.symmetricDifference()`, `.isSubsetOf()`, `.isSupersetOf()`, `.isDisjointFrom()`.
  - Use `Object.groupBy(items, fn)` and `Map.groupBy(items, fn)` instead of manual `.reduce()` accumulators.
- **Immutable Array & Indexing Methods**:
  - Use `.toSorted()`, `.toReversed()`, `.toSpliced()`, and `.with(index, value)` instead of mutating `.sort()` / `.reverse()` / `.splice()`.
  - Use `.at(-1)` and `.findLast()` / `.findLastIndex()` instead of `arr[arr.length - 1]` or reversing arrays.
- **Modern Promises & Async Control**:
  - Use `Promise.withResolvers<T>()` instead of outer `let resolve, reject` boilerplate.
  - Use `Promise.try(fn)` (ES2025+) to uniformly wrap synchronous-or-async callbacks into a Promise chain without `new Promise` or `Promise.resolve().then(fn)`.
  - Use `Promise.allSettled()` when handling partial failures and `AbortSignal.timeout(ms)` / `AbortSignal.any([...])` for cancellation.
- **Objects, Regex & Safe Built-ins**:
  - Use `structuredClone(obj)` for deep cloning, `Object.hasOwn(obj, key)` for property checks, and `RegExp.escape(str)` (ES2025+) when building dynamic regular expressions from user strings.
  - Use `??`, `?.`, and logical assignment operators (`??=`, `||=`, `&&=`). Never use `||` for default values when `0`, `""`, or `false` are valid inputs.

## 3. Strict Type Safety & Zero `any`

- **Ban `any`**: Never introduce explicit `any`. Use `unknown` at untrusted boundaries (JSON parsing, external I/O, `catch (err: unknown)`) and narrow via type guards, `typeof`/`instanceof`, or schema validators (`zod`, `valibot`).
- **Ban Non-Null Assertions (`!`)**: Do not silence the compiler with `value!`. Handle `null`/`undefined` explicitly via guard clauses or `??`.
- **Ban Unjustified Type Assertions**: Prefer narrowing or `satisfies` over `as Type`. If `@ts-expect-error` is unavoidable (e.g., in tests), always include a description (`// @ts-expect-error: reason`) and never use `@ts-ignore` or `@ts-nocheck`.
- **Simple Array Syntax**: Use `T[]` (and `readonly T[]`) for simple element types and `Array<T>` / `ReadonlyArray<T>` only for complex union/intersection types (`oxlint: typescript/array-type`).

## 4. Modules, Functions & Error Handling

- **Named Exports First**: Always use explicit named exports (`export function ...`, `export const ...`) rather than `export default` (`oxlint: import/no-default-export`), except where mandated by framework config conventions.
- **Acyclic Dependency Graph**: Never introduce circular module imports (`oxlint: import/no-cycle`).
- **Immutability by Default**: Use `const` bindings and mark parameter/return properties `readonly` at module boundaries.
- **Options Object Pattern**: When a function accepts 4+ parameters or multiple ambiguous optional/boolean flags, accept a single typed `options` object with destructuring defaults.
- **Causal Error Wrapping & `return await`**:
  - Always chain original errors via `new Error("context message", { cause: err })`.
  - Always `return await promise` inside `try { ... } catch` blocks (`oxlint: typescript/return-await`) so rejections are caught locally.
  - Never leave floating promises unhandled.

## 5. TypeScript 7 Tooling & Verification

- **TS 7 `tsconfig.json` Baseline**: Do not reintroduce removed legacy options (`target: "es5"`, `module: "amd" | "umd" | "system"`, `baseUrl` without `paths`, `experimentalDecorators`). Prefer modern `strict: true`, `moduleResolution: "bundler"` (or `"nodenext"`), `verbatimModuleSyntax: true`, and `erasableSyntaxOnly: true`.
- **Verification (Targeted First)**:
  - Format touched files with `oxfmt` (installed via Homebrew; uses project `.oxfmtrc.json` or falls back to `oxfmt -c ~/.config/nvim/.oxfmtrc.json`).
  - Lint touched files with `oxlint` (installed via Homebrew; uses project `.oxlintrc.json` or falls back to `oxlint -c ~/.config/nvim/.oxlintrc.json`).
  - Type-check with TypeScript 7 `tsc --noEmit` when modifying types or interfaces.

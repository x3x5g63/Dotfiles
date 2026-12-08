---
trigger: model_decision
description: TypeScript 7 (Project Corsa / native Go compiler) and modern ECMAScript (ES2025+) development standards. Activate when reading, writing, reviewing, or debugging TypeScript/JavaScript (.ts, .tsx, .js, .jsx, .mts, .cts) or package.json/tsconfig.json projects.
---

# TypeScript 7 & Modern ECMAScript Standards

## 1. TypeScript 7 & Erasable Syntax Baseline
- Target `strict: true`, `erasableSyntaxOnly: true` (use literal unions or `as const` objects instead of `enum`/`namespace`, no class parameter properties), and `verbatimModuleSyntax: true` (`import type` / `export type`).
- When `isolatedDeclarations` is enabled or authoring shared library public APIs, annotate explicit parameter and return types on exported symbols.
- Prefer `satisfies` / `as const satisfies`, `const` type parameters, `NoInfer<T>`, discriminated unions with exhaustive `satisfies never`, and `using` / `await using` (`Disposable`) over manual casts or cleanup boilerplate.
- Prefer non-mutating ES2025+ stdlib APIs (`Iterator.prototype` helpers, `Set` set-ops, `Object.groupBy`, `.toSorted()`/`.toReversed()`/`.with()`, `Promise.withResolvers`, `Promise.try`, `structuredClone`, `??`).

## 2. Boundary Safety & Module Design
- Treat untrusted boundaries (JSON, external I/O, `catch (err: unknown)`) as `unknown` and narrow via type guards or schema validators (`zod`, `valibot`)—never silence errors with `any`, `!`, or `@ts-ignore`.
- Prefer `const` bindings, `readonly` at module boundaries, named exports (unless framework-mandated), and an `options` object when a function takes 4+ parameters or multiple boolean flags.
- Chain errors via `new Error("context", { cause: err })` and handle all promises (use `return await` inside `try/catch`).

## 3. Tooling & Verification (Targeted First)
- Format touched files with `oxfmt` (fallback `oxfmt -c ~/.config/nvim/.oxfmtrc.json`).
- Lint touched files with `oxlint` (fallback `oxlint -c ~/.config/nvim/.oxlintrc.json`).
- Run TypeScript 7 `tsc --noEmit` when modifying types or interfaces.

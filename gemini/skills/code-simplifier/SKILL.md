---
name: code-simplifier
description: Simplifies and refines recently modified code for clarity, consistency, and maintainability while strictly preserving exact behavior. Use after implementing a feature or fixing a bug to clean up diffs without altering functionality.
---

# Code Simplifier

Refine recently modified code to improve clarity, consistency, and maintainability while preserving its exact runtime behavior.

## Scope

- By default, inspect only recently modified code (`git diff` and `git diff --staged`, or files touched in the current session).
- Only broaden scope if the user explicitly asks to simplify a wider directory or module.

## Core Principles

1. **Preserve Exact Behavior**: Never change what the code does—only how it does it. Keep all outputs, side effects, error semantics, and public contracts intact.
2. **Follow Active Project Standards**: Respect the repo's `GEMINI.md`, `AGENTS.md`, `.agents/rules/*.md`, and applicable global rules (`~/.gemini/config/rules/*.md`) rather than imposing arbitrary style preferences.
3. **Enhance Clarity**:
   - Reduce nesting with guard clauses / early returns.
   - Eliminate dead code, unused imports, redundant variables, and speculative abstractions.
   - Consolidate duplicated logic into a single clear helper when it genuinely removes repetition.
   - Replace nested ternary operators with clear `if/else` or `switch` blocks.
   - Prefer explicit, readable code over dense one-liners or overly clever tricks.
   - Remove redundant comments that merely restate what the code does; preserve comments explaining *why*.
4. **Avoid Over-Simplification**:
   - Do not merge unrelated responsibilities into a single function just to reduce file or function count.
   - Do not remove helpful abstractions that clarify domain boundaries or make debugging/testing easier.

## Workflow

1. Inspect `git status --short`, `git diff`, and `git diff --staged` to locate all modified sections.
2. Identify opportunities to flatten control flow, remove duplication, and tighten naming/types without changing behavior.
3. Apply minimal, surgical edits.
4. Run targeted formatters, linters, and tests on the affected files/packages to verify behavior remains intact.
5. Summarize the simplifications made and report the exact verification commands run.

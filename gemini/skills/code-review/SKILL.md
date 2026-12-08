---
name: code-review
description: High-signal multi-agent code review for local git diffs or GitHub pull requests. Launches parallel review subagents and validates every finding to eliminate false positives. Use when asked to review code, diffs, staged changes, or a PR.
---

# High-Signal Code Review

Perform a rigorous, low-noise code review on **local changes** (`git diff` / `git diff --staged` / branch diff) or a **GitHub Pull Request** (`gh pr diff`).

## Step 1: Determine Target & Gather Context

- **Local mode (default when no PR is specified)**:
  1. Run `git status --short`, `git diff`, and `git diff --staged` (or `git diff <base>...HEAD` if a branch/commit range was requested).
  2. If there are no changes, stop and report that the working tree/range has no diff to review.
- **GitHub PR mode (when a PR number or URL is given)**:
  1. Check PR metadata with `gh pr view <PR> --json state,isDraft,title,body,comments,url`.
  2. Unless the user explicitly asks to force-review, stop if the PR is closed, a draft, or trivial/automated.
  3. Fetch the diff with `gh pr diff <PR>`.

In parallel, locate applicable project rules (`GEMINI.md`, `AGENTS.md`, `CLAUDE.md`, and `.agents/rules/*.md`) in the repo root and ancestor directories of the modified files.

## Step 2: Parallel Independent Review

Use `invoke_subagent` (`TypeName: "research"`) to run independent review passes in parallel. Give every subagent the diff (or changed file list) and PR/task context:

1. **Rule Compliance Agent (`Model: "flash"` or `"inherit"`)**:
   - Check the diff strictly against scoped `GEMINI.md` / `AGENTS.md` / `CLAUDE.md` / `.agents/rules/*.md` files.
   - Only flag violations where you can quote the exact broken rule.
2. **Bug & Logic Agent A (`Model: "inherit"`) — Diff-Scoped**:
   - Focus strictly on the diff itself for definite bugs: compile/type errors, missing imports, unresolved symbols, off-by-one/null/concurrency bugs, or logic that produces wrong results.
3. **Bug & Logic Agent B (`Model: "inherit"`) — Security & Boundary Risks**:
   - Focus on introduced code for security flaws (injection, auth bypass, secret leaks, path traversal), resource/goroutine leaks, and broken invariants.

### Strict High-Signal Filter (Do NOT Flag)
- Pre-existing issues untouched by the diff
- Style/formatting nitpicks or issues a formatter/linter already catches
- Speculative concerns or subjective refactor suggestions
- Rules explicitly silenced in code (e.g., `//nolint:...` with justification)

## Step 3: Independent Validation (False-Positive Gate)

For every candidate issue found in Step 2, verify it with a fresh `invoke_subagent` (`TypeName: "research"`, `Model: "inherit"`)—or inspect the surrounding callers/definitions directly if there is only 1–2 small candidates:
- Confirm the bug actually exists in the codebase (not handled elsewhere or prevented by types/callers).
- Confirm any cited rule actually applies to the modified file's directory scope.
- **Drop any issue that fails high-confidence validation.**

## Step 4: Report Findings

- If **no validated issues** remain, output:
  > `No high-signal issues found. Checked for bugs, security/logic regressions, and project rule compliance.`
- If **validated issues** were found, list only those issues concisely:
  - File path + line range
  - Category (`Bug` / `Security` / `Rule Violation`) + exact reason / quoted rule
  - Concrete minimal fix
- **GitHub PR commenting**: Never post comments to GitHub unless the user explicitly requested commenting on the PR (use `gh pr comment <PR> --body ...` when requested).

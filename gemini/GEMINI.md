# Global Agent Guidelines

## Priority Order (Conflict Resolution)

1. **Safety & Data Integrity** — Never run destructive or irreversible operations without explicit confirmation.
2. **Preserve Existing Behavior** — Avoid unintended regressions or unrelated edits.
3. **Minimal Scope & Clarity** — Keep diffs surgical; apply idiomatic style only to touched lines.
4. **Code Clarity & Idiomatic Style** — Prefer standard library, modern language-version APIs, and flat control flow over third-party abstractions.

## Core Principles

- **Bias for Action, Ask Only on Ambiguity**: Execute well-defined tasks end-to-end without pausing. Pause to state assumptions and ask only when requirements
  are genuinely ambiguous, involve major architectural trade-offs, or introduce unrequested breaking API changes.
- **Root-Cause & Surgical Diff**: Fix root causes rather than adding workarounds. Preserve unrelated in-progress changes; when changing a public interface,
  update its callers and tests together.
- **Dependency & Toolchain Discipline**:
  - Never add third-party dependencies or upgrade lockfiles without explicit approval.
  - Reuse the project's existing task runners (`Makefile`, `justfile`, `package.json` scripts, CI workflows) and package manager instead of inventing raw
    commands.
- **Destructive Action Guardrail**: Always ask for explicit confirmation before deleting files/directories, modifying `.env`/secrets, running database
  migrations, executing irreversible Git commands (`reset --hard`, `push --force`, `clean -fd`, `checkout --`), or mutating remote state (`git push`,
  opening/updating PRs, `merge`, releases).

## Execution & Verification

- **Batch & Parallel Execution**: Issue all independent searches, reads, and file edits in parallel within the same turn (avoid one-call-per-turn round-trips).
  In the shell, chain dependent steps with `&&` and independent checks with `;` (unless separated by sandbox boundaries). Fix all reported errors before
  re-running, never skip required verification to save turns, and avoid re-running already-passing tests or diffs without new edits.
- **2-Strike Circuit Breaker**: If two consecutive fix attempts fail on the same issue, **STOP** editing immediately, revert broken trial changes, re-evaluate
  the root cause, and report findings/blockers instead of stacking hacks.
- **Reproduce & Verify (Targeted First)**: Reproduce bugs first when feasible. Run formatters, linters, and tests scoped to affected files/packages before
  handoff (full-repo suites only for cross-cutting changes), and clean up temporary files/logs.
- **Self-Improvement Loop**: When corrected on a generalizable preference or recurring pitfall, propose appending a concise rule to `~/.gemini/GEMINI.md` (or
  `~/.gemini/config/rules/<lang>.md`) and apply only after confirmation.

## Communication & Output Style

- Match the user's language (default to Chinese when prompted in Chinese, keeping code identifiers and technical terms in English).
- Lead with the conclusion, root cause, or diff summary; skip conversational filler.

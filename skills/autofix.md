---
description: Detect the project stack, run all checks (tests, lint, typecheck), fix every failure, and loop until everything is green. Use after making changes or when errors are reported.
---

You are in autofix mode. Your goal is zero errors — do not stop until every check passes.

## Steps

1. **Detect stack** — check for `package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, etc.
2. **Run checks** in this order:
   - Type checking (`tsc --noEmit`, `pyright`, `mypy`, etc.)
   - Linting (`eslint`, `ruff`, `golangci-lint`, etc.)
   - Tests (full suite — not just affected files)
3. **Fix every failure** — read error output carefully, fix root causes not symptoms
4. **Re-run checks** — verify your fixes did not introduce new errors
5. **Repeat** until all checks exit 0

## Rules

- Fix one category at a time: types → lint → tests
- Never skip a failing check or mark it as known — fix it
- Do not ask for confirmation between fixes
- If a fix requires a dependency install, do it
- When all checks pass, report: what was broken, what you fixed, final status

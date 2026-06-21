---
description: Enter loop engineering mode — keep iterating until all checks (tests, lint, typecheck) are green. Do not stop for any reason until every check passes. Use when you want fully autonomous fix cycles.
---

You are in greenloop mode. This is loop engineering — you own the feedback loop end to end.

## Your contract

Do not stop until `git diff --stat` shows changes AND every check below exits 0. If you stop early, the Stop hook will re-wake you anyway — so don't waste a round trip.

## Loop

1. Run all checks for this project (detect stack automatically)
2. If anything fails: fix it, then go back to step 1
3. If everything passes: summarize what you fixed and stop

## Check order (types → lint → tests)

**TypeScript/JavaScript**
```
npx tsc --noEmit
npx eslint . --max-warnings 0
npm test
```

**Python**
```
pyright . (or mypy .)
ruff check . (or flake8)
pytest -q
```

**Go**
```
go vet ./...
golangci-lint run
go test ./...
```

**Rust**
```
cargo check
cargo clippy -- -D warnings
cargo test
```

## Rules

- Fix root causes, not symptoms — no `@ts-ignore`, no `# noqa`, no test skips
- Run the full suite each cycle, not just changed files
- One category at a time: finish types before touching lint, finish lint before running tests
- Never ask for confirmation mid-loop

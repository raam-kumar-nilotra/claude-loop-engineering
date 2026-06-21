# claude-loop-engineering

Zero-copy-paste agentic development for Claude Code. Claude detects failures, fixes them, and loops until all checks pass — without you relaying errors.

## What is loop engineering?

You define what "done" means (passing tests). Claude owns the feedback loop:

```
Claude writes code
       ↓
Stop hook → runs tests
       ↓ (fail)
Claude rewakes → fixes → stops
       ↓ (pass)
Loop exits ✓
```

The human moves from error relay to goal setting.

---

## What's included

```
claude-loop-engineering/
├── settings.json        ← hooks config (copy to .claude/)
├── skills/
│   ├── autofix.md       ← /autofix slash command
│   └── greenloop.md     ← /greenloop slash command
└── install.sh           ← one-command setup
```

### Hooks (automatic, always on)

| Hook | Trigger | What it does |
|------|---------|--------------|
| `Stop` | Claude finishes a task | Runs test suite; if failing, rewakes Claude to fix — zero input from you |
| `PostToolUse` | Claude edits a `.ts`/`.tsx` file | Runs `tsc --noEmit`; if type errors found, rewakes Claude |
| `Notification` | Claude needs input | Sends desktop notification (Linux/macOS) |

**Token cost: zero on success.** Output is suppressed; Claude only gets a short rewake message on failure.

### Skills (on-demand slash commands)

| Command | When to use |
|---------|-------------|
| `/autofix` | You see errors and want Claude to fix everything autonomously |
| `/greenloop` | Start a session where Claude won't stop until all checks are green |

---

## Install

### Option A — one command

```sh
sh install.sh --global    # applies to all your projects
sh install.sh --project   # current project only (commit to git)
```

### Option B — manual

**Global** (your machine, all projects):
```sh
cp settings.json ~/.claude/settings.json
cp skills/*.md ~/.claude/skills/
```

**Per-project** (commit to git, whole team gets it):
```sh
mkdir -p .claude/skills
cp settings.json .claude/settings.json
cp skills/*.md .claude/skills/
echo ".claude/settings.local.json" >> .gitignore
```

Restart Claude Code after install (or open `/hooks` to reload).

---

## Customize per stack

Edit the `Stop` hook's test command in `settings.json`:

| Stack | Replace the `npm test` block with |
|-------|-----------------------------------|
| Python | `pytest -q 2>/dev/null 1>/dev/null` |
| Go | `go test ./... 2>/dev/null 1>/dev/null` |
| Rust | `cargo test -q 2>/dev/null 1>/dev/null` |
| PHP | `./vendor/bin/phpunit --no-coverage 2>/dev/null 1>/dev/null` |
| Custom | any command that exits 0 on pass, non-zero on fail |

For `PostToolUse`, change `\.ts|tsx` to match your file types and swap `npx tsc` for your type checker.

---

## Personal overrides

Each developer can override without touching the committed config:

```sh
# .claude/settings.local.json  (gitignored)
{
  "hooks": {
    "Notification": [{
      "hooks": [{
        "type": "command",
        "command": "osascript -e 'display notification ...'",
        "async": true
      }]
    }]
  }
}
```

---

## How it stays token-lean

- All hook output is suppressed (`2>/dev/null 1>/dev/null`)
- On **success**: zero tokens injected
- On **failure**: only a single short instruction injected (~15 tokens)
- Claude re-runs the tool itself and reads output natively — no context bloat

---

## Loop engineering tiers

```
Inner loop:  Edit → typecheck → fix          (PostToolUse hook)
Outer loop:  Task → test → fix → done        (Stop hook + asyncRewake)
Meta loop:   Plan → implement → verify → PR  (/greenloop skill)
```

The hooks cover the inner and outer loops automatically. Use `/greenloop` to explicitly enter the meta loop for a full feature cycle.

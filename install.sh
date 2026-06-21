#!/bin/sh
# Install claude-loop-engineering hooks and skills
# Usage: sh install.sh [--global | --project]

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
MODE="${1:-}"

print_usage() {
  echo "Usage: sh install.sh [--global | --project]"
  echo ""
  echo "  --global   Install to ~/.claude/ (applies to all projects)"
  echo "  --project  Install to ./.claude/ (current project only, commit to git)"
  echo ""
  echo "If no flag given, prompts interactively."
}

if [ "$MODE" = "--help" ] || [ "$MODE" = "-h" ]; then
  print_usage
  exit 0
fi

if [ -z "$MODE" ]; then
  printf "Install globally (~/.claude) or per-project (./.claude)? [g/p]: "
  read -r answer
  case "$answer" in
    g|G) MODE="--global" ;;
    p|P) MODE="--project" ;;
    *)   echo "Invalid choice. Use g or p."; exit 1 ;;
  esac
fi

case "$MODE" in
  --global)
    TARGET="$HOME/.claude"
    echo "Installing to $TARGET"
    ;;
  --project)
    TARGET="$(pwd)/.claude"
    echo "Installing to $TARGET"
    ;;
  *)
    print_usage
    exit 1
    ;;
esac

mkdir -p "$TARGET/skills"

# Install settings.json (merge if exists)
SETTINGS_DST="$TARGET/settings.json"
SETTINGS_SRC="$SCRIPT_DIR/settings.json"

if [ -f "$SETTINGS_DST" ]; then
  echo ""
  echo "WARNING: $SETTINGS_DST already exists."
  printf "Overwrite? Existing hooks will be lost. [y/N]: "
  read -r confirm
  case "$confirm" in
    y|Y) ;;
    *) echo "Skipped settings.json — merge manually if needed."; SETTINGS_SRC="" ;;
  esac
fi

if [ -n "$SETTINGS_SRC" ]; then
  cp "$SETTINGS_SRC" "$SETTINGS_DST"
  echo "Installed: $SETTINGS_DST"
fi

# Install skills
for skill in "$SCRIPT_DIR/skills/"*.md; do
  name="$(basename "$skill")"
  cp "$skill" "$TARGET/skills/$name"
  echo "Installed: $TARGET/skills/$name"
done

# Add .gitignore entry for project installs
if [ "$MODE" = "--project" ]; then
  GITIGNORE="$(pwd)/.gitignore"
  if ! grep -q "settings.local.json" "$GITIGNORE" 2>/dev/null; then
    echo ".claude/settings.local.json" >> "$GITIGNORE"
    echo "Added .claude/settings.local.json to .gitignore"
  fi
fi

echo ""
echo "Done. Restart Claude Code (or open /hooks) to activate."
echo ""
echo "Available slash commands:"
echo "  /autofix     — fix all type/lint/test errors autonomously"
echo "  /greenloop   — loop until every check is green"

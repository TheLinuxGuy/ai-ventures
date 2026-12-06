#!/usr/bin/env bash
set -euo pipefail

# Sync repository-managed global Claude instructions and plugins.
#
# Skills are installed separately with scripts/install-skills.sh.
#
# Usage:
#   ./ai-tooling/claude/sync-global-assets.sh
#   ./ai-tooling/claude/sync-global-assets.sh /custom/runtime-dir
#   ./ai-tooling/claude/sync-global-assets.sh --clean
#   ./ai-tooling/claude/sync-global-assets.sh /custom/runtime-dir --clean

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_PLUGINS_DIR="$SCRIPT_DIR/plugins"
SRC_GLOBAL_CLAUDE_MD="$SCRIPT_DIR/CLAUDE.md"
RUNTIME_DIR="$HOME/.claude"
CLEAN=false

for arg in "$@"; do
  case "$arg" in
    --clean)
      CLEAN=true
      ;;
    *)
      RUNTIME_DIR="$arg"
      ;;
  esac
done

if [[ ! -d "$SRC_PLUGINS_DIR" ]]; then
  echo "Source plugins directory not found: $SRC_PLUGINS_DIR" >&2
  exit 1
fi

if [[ ! -f "$SRC_GLOBAL_CLAUDE_MD" ]]; then
  echo "Source global CLAUDE.md not found: $SRC_GLOBAL_CLAUDE_MD" >&2
  exit 1
fi

DEST_PLUGINS_DIR="$RUNTIME_DIR/plugins"
DEST_GLOBAL_CLAUDE_MD="$RUNTIME_DIR/CLAUDE.md"

mkdir -p "$DEST_PLUGINS_DIR"

cp "$SRC_GLOBAL_CLAUDE_MD" "$DEST_GLOBAL_CLAUDE_MD"

synced_plugins=0
for plugin_item in "$SRC_PLUGINS_DIR"/*; do
  [[ -e "$plugin_item" ]] || continue
  plugin_name="$(basename "$plugin_item")"

  rm -rf "$DEST_PLUGINS_DIR/$plugin_name"
  cp -R "$plugin_item" "$DEST_PLUGINS_DIR/$plugin_name"
  synced_plugins=$((synced_plugins + 1))
done

if [[ "$CLEAN" == true ]]; then
  for dest_plugin in "$DEST_PLUGINS_DIR"/*; do
    [[ -d "$dest_plugin" ]] || continue
    plugin_name="$(basename "$dest_plugin")"
    if [[ ! -d "$SRC_PLUGINS_DIR/$plugin_name" ]]; then
      rm -rf "$dest_plugin"
    fi
  done
fi

echo "Synced global CLAUDE.md to $DEST_GLOBAL_CLAUDE_MD"
echo "Synced $synced_plugins plugin(s) to $DEST_PLUGINS_DIR"
if [[ "$CLEAN" == true ]]; then
  echo "Clean mode enabled: removed destination-only plugin folders."
fi

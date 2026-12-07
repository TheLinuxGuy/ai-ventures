#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
INSTALLER="$SCRIPT_DIR/install-skills.sh"
SOURCE_DIR="$REPO_ROOT/skills"
TEST_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/install-skills-test.XXXXXX")"
trap 'rm -rf "$TEST_ROOT"' EXIT

TEST_HOME="$TEST_ROOT/home"
TEST_CODEX_HOME="$TEST_ROOT/codex"
mkdir -p "$TEST_HOME" "$TEST_CODEX_HOME"

echo "Test: dry run creates no files"
HOME="$TEST_HOME" CLAUDE_CONFIG_DIR="$TEST_HOME/.claude" \
  CODEX_HOME="$TEST_CODEX_HOME" COPILOT_HOME="$TEST_HOME/.copilot" \
  "$INSTALLER" --harness all --scope user --dry-run >/dev/null
[[ ! -e "$TEST_HOME/.claude/skills" ]]
[[ ! -e "$TEST_HOME/.copilot/skills" ]]
[[ ! -e "$TEST_CODEX_HOME/skills" ]]
[[ ! -e "$TEST_HOME/.agents/skills" ]]

echo "Test: unknown skills fail clearly"
if HOME="$TEST_HOME" CLAUDE_CONFIG_DIR="$TEST_HOME/.claude" \
  CODEX_HOME="$TEST_CODEX_HOME" COPILOT_HOME="$TEST_HOME/.copilot" \
  "$INSTALLER" --skill missing-skill --dry-run >/dev/null 2>&1; then
  echo "Expected an unknown-skill error, but installation succeeded." >&2
  exit 1
fi

mkdir -p "$TEST_HOME/.agents/skills"
ln -s "$SOURCE_DIR/toilet-paper-value" \
  "$TEST_HOME/.agents/skills/toilet-paper-value"

echo "Test: install all user-scope destinations"
HOME="$TEST_HOME" CLAUDE_CONFIG_DIR="$TEST_HOME/.claude" \
  CODEX_HOME="$TEST_CODEX_HOME" COPILOT_HOME="$TEST_HOME/.copilot" \
  "$INSTALLER" --harness all --scope user >/dev/null
DESTINATIONS=(
  "$TEST_HOME/.claude/skills"
  "$TEST_CODEX_HOME/skills"
  "$TEST_HOME/.agents/skills"
  "$TEST_HOME/.copilot/skills"
)
for destination in "${DESTINATIONS[@]}"; do
  for source in "$SOURCE_DIR"/*; do
    [[ -d "$source" ]] || continue
    diff -qr "$source" "$destination/$(basename "$source")" >/dev/null
  done
  [[ -L "$TEST_HOME/.agents/skills/toilet-paper-value" ]]
done

echo "Test: identical installs are idempotent"
HOME="$TEST_HOME" CLAUDE_CONFIG_DIR="$TEST_HOME/.claude" \
  CODEX_HOME="$TEST_CODEX_HOME" COPILOT_HOME="$TEST_HOME/.copilot" \
  "$INSTALLER" --harness all --scope user >/dev/null

COPILOT_SKILL="$TEST_HOME/.copilot/skills/claude-youtube-summarize"
printf '\nlocal customization\n' >> "$COPILOT_SKILL/SKILL.md"
printf 'preserve this extra file\n' > "$COPILOT_SKILL/local-note.txt"

echo "Test: conflicting files are preserved without --force"
if HOME="$TEST_HOME" CLAUDE_CONFIG_DIR="$TEST_HOME/.claude" \
  CODEX_HOME="$TEST_CODEX_HOME" COPILOT_HOME="$TEST_HOME/.copilot" \
  "$INSTALLER" --harness copilot --scope user >/dev/null 2>&1; then
  echo "Expected a conflict, but installation succeeded." >&2
  exit 1
fi
grep -q 'local customization' "$COPILOT_SKILL/SKILL.md"

echo "Test: --force updates source files and preserves destination-only files"
FORCE_OUTPUT="$(
  HOME="$TEST_HOME" CLAUDE_CONFIG_DIR="$TEST_HOME/.claude" \
  CODEX_HOME="$TEST_CODEX_HOME" COPILOT_HOME="$TEST_HOME/.copilot" \
  "$INSTALLER" --harness copilot --scope user --force
)"
grep -q 'Installation complete (user scope, copilot harness):' <<< "$FORCE_OUTPUT"
grep -q 'updated.*claude-youtube-summarize.*copilot/skills/claude-youtube-summarize' <<< "$FORCE_OUTPUT"
cmp -s "$SOURCE_DIR/claude-youtube-summarize/SKILL.md" \
  "$COPILOT_SKILL/SKILL.md"
cmp -s "$SOURCE_DIR/claude-youtube-summarize/course-reference-template.md" \
  "$COPILOT_SKILL/course-reference-template.md"
[[ -f "$COPILOT_SKILL/local-note.txt" ]]

echo "All skill installer tests passed."

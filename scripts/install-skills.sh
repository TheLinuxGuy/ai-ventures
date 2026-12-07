#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SOURCE_DIR="$REPO_ROOT/skills"
HARNESS="all"
SCOPE="user"
ONLY_SKILL=""
DRY_RUN=false
FORCE=false

usage() {
  local status="${1:-0}"
  cat <<'EOF'
Usage: install-skills.sh [options]

Options:
  --harness all|claude|codex|copilot  Harness to install for (default: all)
  --scope user|workspace             Install to personal or this repo (default: user)
  --skill NAME                       Install one skill (default: all)
  --dry-run                          Show the plan without changing files
  --force                            Overwrite conflicting source files; never deletes extras
  -h, --help                         Show this help
EOF
  exit "$status"
}

while (($#)); do
  case "$1" in
    --harness)
      [ "$#" -ge 2 ] || usage 2
      HARNESS="$2"
      shift 2
      ;;
    --scope)
      [ "$#" -ge 2 ] || usage 2
      SCOPE="$2"
      shift 2
      ;;
    --skill)
      [ "$#" -ge 2 ] || usage 2
      ONLY_SKILL="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --force)
      FORCE=true
      shift
      ;;
    -h|--help)
      usage
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage 2
      ;;
  esac
done

case "$HARNESS" in
  all) HARNESSES=(claude codex copilot) ;;
  claude|codex|copilot) HARNESSES=("$HARNESS") ;;
  *)
    echo "Unsupported harness: $HARNESS" >&2
    usage 2
    ;;
esac

case "$SCOPE" in
  user|workspace) ;;
  *)
    echo "Unsupported scope: $SCOPE" >&2
    usage 2
    ;;
esac

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "Canonical skills directory not found: $SOURCE_DIR" >&2
  exit 1
fi

SKILL_SOURCES=()
SKILL_FOUND=false
for source in "$SOURCE_DIR"/*; do
  [[ -d "$source" ]] || continue
  name="$(basename "$source")"
  [[ -z "$ONLY_SKILL" || "$name" == "$ONLY_SKILL" ]] || continue
  if [[ ! -f "$source/SKILL.md" ]]; then
    echo "Skill is missing SKILL.md: $source" >&2
    exit 1
  fi
  if ! grep -Fqx "name: $name" "$source/SKILL.md"; then
    echo "Skill frontmatter name must match its directory: $source" >&2
    exit 1
  fi
  if ! grep -Eq '^description:[[:space:]]*[^[:space:]]' "$source/SKILL.md"; then
    echo "Skill frontmatter description is required: $source" >&2
    exit 1
  fi
  SKILL_SOURCES+=("$source")
  SKILL_FOUND=true
done

if [[ "$SKILL_FOUND" == false ]]; then
  if [[ -n "$ONLY_SKILL" ]]; then
    echo "Skill not found: $ONLY_SKILL" >&2
  else
    echo "No skills found in: $SOURCE_DIR" >&2
  fi
  exit 1
fi

DESTINATION_ROOTS=()
add_destination() {
  local candidate="$1"
  local existing
  for existing in "${DESTINATION_ROOTS[@]-}"; do
    [[ "$existing" == "$candidate" ]] && return
  done
  DESTINATION_ROOTS+=("$candidate")
}

for harness in "${HARNESSES[@]}"; do
  if [[ "$SCOPE" == "workspace" ]]; then
    case "$harness" in
      claude) add_destination "$REPO_ROOT/.claude/skills" ;;
      codex) add_destination "$REPO_ROOT/.agents/skills" ;;
      copilot) add_destination "$REPO_ROOT/.github/skills" ;;
    esac
  else
    case "$harness" in
      claude)
        add_destination "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills"
        ;;
      codex)
        add_destination "${CODEX_HOME:-$HOME/.codex}/skills"
        add_destination "$HOME/.agents/skills"
        ;;
      copilot)
        add_destination "${COPILOT_HOME:-$HOME/.copilot}/skills"
        ;;
    esac
  fi
done

source_matches_destination() {
  local source="$1"
  local destination="$2"
  local file relative

  while IFS= read -r -d '' file; do
    relative="${file#"$source"/}"
    [[ -f "$destination/$relative" ]] || return 1
    cmp -s "$file" "$destination/$relative" || return 1
  done < <(find "$source" -type f -print0)
}

resolve_directory_symlink() {
  local path="$1"
  local link_target
  local candidate
  link_target="$(readlink "$path")" || return 1
  if [[ "$link_target" == /* ]]; then
    candidate="$link_target"
  else
    candidate="$(dirname "$path")/$link_target"
  fi
  (cd "$candidate" 2>/dev/null && pwd -P)
}

PLAN_SOURCES=()
PLAN_TARGETS=()
PLAN_STATES=()
HAS_CONFLICT=false

for source in "${SKILL_SOURCES[@]}"; do
  name="$(basename "$source")"
  source_real="$(cd "$source" && pwd -P)"

  for destination_root in "${DESTINATION_ROOTS[@]}"; do
    target="$destination_root/$name"
    state="install"

    if [[ -L "$target" ]]; then
      linked_source="$(resolve_directory_symlink "$target" || true)"
      if [[ "$linked_source" == "$source_real" ]]; then
        state="linked"
      else
        state="conflict"
        HAS_CONFLICT=true
      fi
    elif [[ -e "$target" ]]; then
      if [[ ! -d "$target" ]]; then
        state="conflict"
        HAS_CONFLICT=true
      elif source_matches_destination "$source" "$target"; then
        state="current"
      elif [[ "$FORCE" == true ]]; then
        state="update"
      else
        state="conflict"
        HAS_CONFLICT=true
      fi
    fi

    PLAN_SOURCES+=("$source")
    PLAN_TARGETS+=("$target")
    PLAN_STATES+=("$state")
  done
done

if [[ "$DRY_RUN" == true ]]; then
  echo "Dry-run plan ($SCOPE scope, $HARNESS harness):"
else
  echo "Skill install plan ($SCOPE scope, $HARNESS harness):"
fi
for index in "${!PLAN_SOURCES[@]}"; do
  printf '  %-8s %s -> %s\n' "${PLAN_STATES[$index]}" \
    "$(basename "${PLAN_SOURCES[$index]}")" "${PLAN_TARGETS[$index]}"
done

if [[ "$HAS_CONFLICT" == true ]]; then
  echo "Conflicts found; no files were changed. Review them, or rerun with --force to overwrite conflicting source files." >&2
  exit 1
fi

if [[ "$DRY_RUN" == true ]]; then
  exit 0
fi

for index in "${!PLAN_SOURCES[@]}"; do
  source="${PLAN_SOURCES[$index]}"
  target="${PLAN_TARGETS[$index]}"
  state="${PLAN_STATES[$index]}"

  case "$state" in
    install)
      mkdir -p "$(dirname "$target")"
      cp -R "$source" "$target"
      ;;
    update)
      cp -R "$source/." "$target/"
      ;;
    current|linked)
      ;;
    *)
      echo "Unexpected install state: $state" >&2
      exit 1
      ;;
  esac
done

echo "Installation complete ($SCOPE scope, $HARNESS harness):"
for index in "${!PLAN_SOURCES[@]}"; do
  state="${PLAN_STATES[$index]}"
  case "$state" in
    install) result="installed" ;;
    update) result="updated" ;;
    current) result="unchanged" ;;
    linked) result="linked" ;;
  esac
  printf '  %-8s %s -> %s\n' "$result" \
    "$(basename "${PLAN_SOURCES[$index]}")" "${PLAN_TARGETS[$index]}"
done

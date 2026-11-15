# Shared agent skills

This directory is the single source of truth for reusable skills. Keep each
skill, its `SKILL.md`, and any supporting files together. Harness-specific
settings, rules, plugins, and MCP configuration remain in their respective
agent folders.

## Available skills

- [find-docs](find-docs/SKILL.md) — fetch current developer documentation through
  the Context7 CLI. Requires `ctx7`; `npx ctx7 setup` can install a separate
  Claude-specific copy and rule.
- [claude-youtube-summarize](claude-youtube-summarize/SKILL.md) — create
  chapter-aware YouTube references with practical guidance and overlap checks.
  Includes the [course reference template](claude-youtube-summarize/course-reference-template.md).
  Requires `yt-dlp`; local Whisper transcription is recommended and the
  documented `mlx-whisper` workflow requires Apple Silicon, `uv`, and `ffmpeg`.
- [toilet-paper-value](toilet-paper-value/SKILL.md) — compare a toilet paper
  offer against the Tetrion calculator benchmarks. Requires access to product
  pages or other reliable product sources.

## Install

Run from the repository root. By default, the installer installs all skills to
the current user's Claude, Codex, and Copilot locations:

```bash
./scripts/install-skills.sh
```

Choose a harness and scope explicitly:

```bash
./scripts/install-skills.sh --harness copilot --scope user
./scripts/install-skills.sh --harness all --scope workspace --dry-run
./scripts/install-skills.sh --harness claude --scope user --skill find-docs
```

`--scope user` installs to the selected agent's personal skills directory.
`--scope workspace` installs into this repository's native discovery directory:

| Harness | User scope | Workspace scope |
|---|---|---|
| Claude Code | `${CLAUDE_CONFIG_DIR:-~/.claude}/skills/` | `.claude/skills/` |
| Codex CLI | `${CODEX_HOME:-~/.codex}/skills/` | `.agents/skills/` |
| Codex in VS Code | `~/.agents/skills/` | `.agents/skills/` |
| GitHub Copilot in VS Code | `~/.copilot/skills/` | `.github/skills/` |

The Codex user install targets both its CLI directory and the VS Code Codex
harness directory. Set `CODEX_HOME`, `CLAUDE_CONFIG_DIR`, or `COPILOT_HOME` to
use a non-default location.

The installer reports conflicting existing files and makes no changes unless
all destinations are safe to update. Use `--force` to overwrite files that
conflict with the canonical source. It does not delete destination-only files;
review those manually if a skill has removed or renamed supporting files.
Identical existing installs and symlinks to the canonical source are left
alone. Other symlinks are treated as conflicts.

Workspace installs are generated copies and are ignored by Git. Edit skills
only under this `skills/` directory, then rerun the installer. Restart or
refresh the target agent after installing so it discovers the skill.

## Portability

Skills use the shared `SKILL.md` format and common frontmatter fields
(`name`, `description`). Discovery paths, optional metadata, tool access, and
activation behavior differ between harnesses. Keep the core workflow portable;
document dependencies in the skill, and add small harness-specific adapters
only when a real compatibility difference requires them.

Official references:

- [VS Code Agent Skills](https://code.visualstudio.com/docs/agent-customization/agent-skills)
- [Claude Code Skills](https://docs.anthropic.com/en/docs/claude-code/skills)
- [Codex Skills](https://developers.openai.com/codex/skills/)

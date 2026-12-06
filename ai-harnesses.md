# AI harnesses: sessions, storage, and sync

This is a practical guide to the AI development tools used in this repository. Product behavior and settings change, so the official references at the end of each section are the source of truth for the current version.

## What is an AI harness?

An AI harness is the application or runtime that wraps a model and makes it useful for a task. It assembles instructions and context, exposes tools such as file editing and terminal commands, applies permissions, and manages the conversation or work session.

The pieces are related, but not interchangeable:

- **Model:** generates the response (for example, a Claude or GPT model).
- **Harness:** manages the session and tool use (for example, Claude Code, Codex, or GitHub Copilot in VS Code).
- **Editor or execution environment:** where the work is viewed and code runs (for example, VS Code, a local terminal, or a hosted cloud workspace).
- **Skills, plugins, and MCP servers:** add reusable instructions or connect a harness to other tools.

An agent's conversation history is also different from its project files and its persistent instructions or memory. Deleting a chat does not necessarily remove code edits, and syncing settings does not necessarily sync transcripts.

## My current toolkit

| Role | Tools in this setup |
| --- | --- |
| Editor and source control | VS Code, Git, and GitHub |
| Coding harnesses | GitHub Copilot in VS Code, Claude Code, and OpenAI Codex |
| Other assistant surfaces | Claude macOS app and Chrome extension |
| Shared capabilities | Repository-managed skills installed for Claude, Codex, and Copilot; Context7 and other harness-specific plugins or MCP integrations |

These products overlap in what they can do, but keep separate settings and histories unless a documented sync or handoff feature connects them.

## At a glance

| Harness / surface | Where local history lives | Automatic local cleanup | Cross-device behavior |
| --- | --- | --- | --- |
| Claude Code (local CLI / IDE) | Under `~/.claude/projects/` by project; transcripts are JSONL files. `CLAUDE_CONFIG_DIR` can relocate the Claude config and data directory. | Default `cleanupPeriodDays` is 30. This repository's [`ai-tooling/claude/settings.json`](ai-tooling/claude/settings.json) sets it to 365 when that file is installed as the active user settings. | Local CLI transcripts do not automatically become claude.ai chats. A user-managed sync of `~/.claude` (such as the Synology Drive setup described in [`ai-tooling/claude/README.md`](ai-tooling/claude/README.md)) can copy local data between computers. Remote Control exposes a still-running local session to another device; Cloud sessions run on remote infrastructure. |
| OpenAI Codex CLI | Under `$CODEX_HOME/sessions/`; by default this is `~/.codex/sessions/`. `CODEX_HOME` changes the location. | The current Codex configuration reference does not document an age-based local transcript cleanup setting. Do not assume local sessions expire automatically; check the current CLI docs after upgrades. | A local CLI session is not the same as a Codex Cloud task. Cloud tasks belong to the signed-in account and can be accessed from supported Codex surfaces; local sessions stay on their host unless you deliberately move or sync their files. |
| GitHub Copilot in VS Code | VS Code keeps local session data in its application/user data; the local session-history index is a SQLite database. Exact paths vary by OS and VS Code user-data location. | The current session-history docs describe local tracking and deletion, but do not specify an age-based local chat expiry. Archiving or marking done changes how sessions are listed; it is not the same as deleting them. | Session-history sync is an experimental, separate opt-in. The default is off (`chat.sessionSync.enabled: false`); when enabled, history syncs to your GitHub account. |

This table describes session-history storage and cleanup, not provider-side retention of prompts sent to a hosted model. Account, subscription, organization, and privacy settings may govern that separately.

## Claude Code

### Local history and cleanup

Claude Code stores local application data under `~/.claude` by default. Per-project conversation transcripts are in `~/.claude/projects/` as `.jsonl` files. They can contain prompts, assistant messages, tool calls and results, and other data sent during the session; treat them as sensitive.

The `cleanupPeriodDays` setting controls age-based cleanup of eligible Claude Code data, including transcripts:

- The product default is **30 days**.
- The minimum accepted value is **1 day**.
- The repository's [`ai-tooling/claude/settings.json`](ai-tooling/claude/settings.json) currently sets **365 days**. It only takes effect when deployed to Claude Code's active settings file, normally `~/.claude/settings.json`.
- Check the effective configuration with `/status`; see the official [settings reference](https://code.claude.com/docs/en/settings-reference#cleanupperioddays).

### Sync and devices

Local Claude Code sessions do not automatically sync just because you sign in to a Claude account. If you synchronize the `~/.claude` directory yourself, its local transcripts and other files can also be copied; wait for file sync to finish before using the same data from another computer.

Two features are easy to confuse:

- **Remote Control:** the session continues running on your computer, and a browser or mobile app connects to it. The computer and `claude` process must remain available.
- **Cloud sessions:** the session runs in a cloud environment and can continue when your computer is offline.

To tell which one you are using, check the session's launch surface and environment in the Claude UI/CLI. A local session uses the local checkout and is reachable through Remote Control; a cloud session appears as a cloud session and runs in its cloud environment. See the official [application data and cleanup guide](https://code.claude.com/docs/en/claude-directory#application-data), [Remote Control guide](https://code.claude.com/docs/en/remote-control), and [cloud sessions guide](https://code.claude.com/docs/en/claude-code-on-the-web).

## OpenAI Codex

### Local history and cleanup

Codex CLI stores local session data under `$CODEX_HOME/sessions/`, which defaults to `~/.codex/sessions/`. Local CLI configuration is in `~/.codex/config.toml` (or `$CODEX_HOME/config.toml` when using a custom home). The CLI can resume, archive, and delete saved local sessions; archiving hides a session from the active list, while deletion removes it.

The current [Codex configuration reference](https://developers.openai.com/codex/config-file/config-reference) does not document a time-based retention setting for local session transcripts. Do not assume old sessions expire automatically. Use the CLI's [`codex resume`, `codex archive`, and `codex delete` commands](https://developers.openai.com/codex/developer-commands?surface=cli) to manage local sessions.

### Sync and devices

Separate **local Codex sessions** from **Codex Cloud tasks**. A local CLI session is associated with its local Codex data directory and machine. A Codex Cloud task runs in a hosted environment and is associated with the signed-in account; the official [Codex Cloud guide](https://developers.openai.com/codex/cloud) describes opening and continuing cloud work from supported surfaces.

To check where a conversation belongs, use `codex resume` on the machine that created a local session, and check the Codex app/web Cloud task list for hosted tasks. Signing in on two machines does not by itself prove that local CLI transcripts are synced between them. The CLI and IDE extension share Codex configuration layers, but that is not the same as syncing session files.

## GitHub Copilot in VS Code

### Local history and cleanup

VS Code's local session tracking is enabled by default (`github.copilot.chat.localIndex.enabled: true`). Session metadata and searchable history are stored locally, with the local index in a SQLite database. Session lists can show active, archived, or done work; those states organize history rather than necessarily deleting it.

The current VS Code session-history documentation does not specify a default age after which local sessions are deleted. For current local/cloud session counts and sync state, select the Copilot sync status in the Chat view's status bar.

### Sync and devices

Session sync is experimental and **off by default**:

```json
{
  "chat.sessionSync.enabled": false
}
```

Set `chat.sessionSync.enabled` to `true` in VS Code Settings to opt in (local session tracking must also be enabled). In the Chat view, the Copilot status-bar sync indicator shows whether sync is enabled, in progress, or blocked by policy. Synced sessions are private to your GitHub account unless you explicitly share them.

Turning sync off does not delete history already uploaded. To remove uploaded session data, run **Delete Session Sync Data** from the Command Palette, or manage synced sessions from the GitHub **Agents** tab. See VS Code's [session history and sync guide](https://code.visualstudio.com/docs/agents/run/sessions/session-history) and [session management guide](https://code.visualstudio.com/docs/agents/run/sessions/manage-sessions).

## A practical way to check a session

When unsure whether a conversation is local, cloud-backed, or synchronized:

1. **Identify the harness and session type.** A VS Code chat, Claude Code local session, Codex CLI session, and cloud task can have different storage even when they use similar models.
2. **Check the local configuration.** Look for the harness's configured home directory and history/sync settings; a custom home or VS Code user-data directory changes the expected path.
3. **Check the product's sync indicator or account session list.** Local files or a successful sign-in do not prove that transcript sync is on.
4. **Distinguish archive from deletion.** Archived/done sessions may still be recoverable. Use the product's explicit delete controls and verify cloud copies separately.
5. **Treat transcripts as sensitive.** Local transcripts can contain pasted text, file contents, terminal output, and tool results. Review what a filesystem-sync or export feature will copy.

# AI ventures

I’ve been in IT for over 15 years, but coding has never really been my thing—it’s always felt like a tedious part of the job. Now that AI tools are getting good enough to handle a lot of that work, I’m finally interested in building stuff without dreading the process.

This repo is a personal, public space where I’m collecting notes, experiments, and thoughts as I explore how to use the latest AI tools to get things done with as little hands-on coding as possible.

## Development and AI toolkit

These tools overlap, but they have different roles: the editor is where I work, an AI harness manages an agent's context and access to tools, and a model generates responses. My current setup includes:

- **Editor and source control:** [VS Code](vscode/README.md), Git, and GitHub.
- **AI coding harnesses:** GitHub Copilot in VS Code, Claude Code, and OpenAI Codex. Each can work with a repository, but they have separate session histories, settings, and permission models.
- **Other Claude surfaces:** Claude's macOS app and Chrome extension for work that does not always start in a code editor or terminal.
- **Reusable agent capabilities:** shared skills, plus harness-specific plugins and MCP integrations such as Context7. The [shared skills guide](skills/README.md) explains installation across Claude, Codex, and Copilot.
- **Local model downloads:** [GGUF, MLX, and NVFP4 local model reference](ai-tooling/references/local-ai-model-formats-reference.md) for choosing quantization, format, runtime, and hardware-compatible model files.
- **Local model performance:** [Basalt vs. Strata reference](ai-tooling/references/basalt-strata-qwen-flash-next-reference.md) for evaluating expert-routing tradeoffs and task-level speed on Qwen 3.8 Flash-Next.
- **Local inference on Mac:** [Qwen 4 35B-A3B on a 16 GB Mac](ai-tooling/references/qwen4-35b-a3b-16gb-mac-reference.md) for memory budgeting, quantization, and context planning.
- **Harness adapters:** [Training Qwen for a coding harness](ai-tooling/references/harness-adapters-qwen-hugging-face-reference.md) for adapting open models to Pi, Hermes Agent, or OpenCode with RL and LoRA.

See [AI harnesses: sessions, storage, and sync](ai-harnesses.md) for a high-level explanation of harnesses and a practical comparison of where their conversations and settings live, how cleanup works, and how to check whether history is synced.

## Tool configuration and quirks

### Allow Copilot agents to run without approval prompts

Add these settings to your VS Code user `settings.json` to allow tools globally and start new Copilot sessions with **Allow all** permissions:

```json
{
  "chat.tools.global.autoApprove": true,
  "chat.defaultConfiguration": {
    "approvals": "allowAll"
  },
  "chat.agent.maxRequests": 10000,
  "github.copilot.chat.agent.autoFix": true,
  "chat.editing.autoAcceptDelay": 1
}
```

`chat.tools.global.autoApprove` applies across workspaces. `chat.defaultConfiguration.approvals` sets the starting permission level for new Copilot sessions; choose **Allow all** in the session permission picker to change an existing session. These settings skip ordinary tool confirmations, including for destructive actions. Organization policy and sandbox restrictions still apply, but global auto-approval carries risk from mistakes and prompt injection.

The former `github.copilot.chat.agent.runTasks` setting was removed ([microsoft/vscode-docs#8979](https://github.com/microsoft/vscode-docs/issues/8979)). Current VS Code documentation does not list a replacement setting for controlling whether the agent runs workspace tasks; task execution is handled as an agent tool action and follows the session's approval and policy controls.

## Claude Pro notes and setup

I now use Claude Pro across multiple surfaces (CLI, macOS app, and Chrome extension).

- Centralized setup, usage guidance, and cross-device config: [`ai-tooling/claude/README.md`](ai-tooling/claude/README.md)
- Shared CLI config for device sync: [`ai-tooling/claude/settings.json`](ai-tooling/claude/settings.json)
- Global instructions loaded by every session: [`ai-tooling/claude/CLAUDE.md`](ai-tooling/claude/CLAUDE.md)
- Advanced course reference (chapter-by-chapter): [`ai-tooling/references/claude-code-advanced-course-reference.md`](ai-tooling/references/claude-code-advanced-course-reference.md)
- Beginner tutorial reference (plugins, MCP, tips): [`ai-tooling/references/claude-code-beginner-tutorial-reference.md`](ai-tooling/references/claude-code-beginner-tutorial-reference.md)
- Token hacks reference (cost/context optimization): [`ai-tooling/references/claude-code-token-hacks-reference.md`](ai-tooling/references/claude-code-token-hacks-reference.md)
- Limits optimization reference (session/project/config tactics): [`ai-tooling/references/claude-code-limits-optimization-reference.md`](ai-tooling/references/claude-code-limits-optimization-reference.md)
- Context audit reference (baseline + cleanup workflow): [`ai-tooling/references/claude-code-context-audit-reference.md`](ai-tooling/references/claude-code-context-audit-reference.md)
- Elephant-Goldfish Model reference (spec-driven plan → review → drift workflow): [`ai-tooling/references/claude-code-elephant-goldfish-model-reference.md`](ai-tooling/references/claude-code-elephant-goldfish-model-reference.md)
- Cloud software factory reference (Warp: sandboxed, code-defined, self-improving agent pipelines): [`ai-tooling/references/cloud-software-factory-warp-reference.md`](ai-tooling/references/cloud-software-factory-warp-reference.md)
- Trust pyramid reference (lint rules, architecture and verification so agents can merge their own PRs): [`ai-tooling/references/all-code-is-slop-trust-pyramid-reference.md`](ai-tooling/references/all-code-is-slop-trust-pyramid-reference.md)
- Plugins index and guides: [`ai-tooling/claude/plugins/README.md`](ai-tooling/claude/plugins/README.md)
- Codex plugin guide: [`ai-tooling/claude/plugins/codex-chatgpt.md`](ai-tooling/claude/plugins/codex-chatgpt.md)
- Shared agent skills and installer: [`skills/README.md`](skills/README.md)
- Rules index (global session behaviors): [`ai-tooling/claude/rules/README.md`](ai-tooling/claude/rules/README.md)

## Shared agent skills

- Canonical skills for Claude, Codex, and Copilot: [`skills/`](skills/README.md)
- Install skills into personal or workspace discovery paths: [`scripts/install-skills.sh`](scripts/install-skills.sh)

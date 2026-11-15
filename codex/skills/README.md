# Codex skills location retired

Skills are maintained once in the repository's shared [`skills/` directory](../../skills/README.md)
and can be installed into Codex with:

```bash
./scripts/install-skills.sh --harness codex --scope user
```

For workspace discovery, use `--scope workspace` to install into
`.agents/skills/`.

The old `codex/skills/toilet-paper-value` path is retained as a symlink for
existing device-local links; edit the canonical copy under `skills/` instead.

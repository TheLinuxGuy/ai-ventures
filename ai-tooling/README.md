# AI tooling

This directory separates reusable AI harness configuration from course and video references.

## Structure

- [`claude/`](claude/README.md): Claude-specific setup, settings, plugins, rules, and sync assets.
- [`references/`](references/): Chapter-by-chapter references derived from AI videos and courses.
- [`references/plugins/`](references/plugins/): Plugin-specific video references.

## Local model references

- [GGUF, MLX, and NVFP4 model formats](references/local-ai-model-formats-reference.md): choose a model format and quantization for your hardware.
- [Basalt vs. Strata for Qwen 3.8 Flash-Next](references/basalt-strata-qwen-flash-next-reference.md): compare engine speed, expert-skip quality tradeoffs, and real task time.
- [Qwen 4 35B-A3B on a 16 GB Mac](references/qwen4-35b-a3b-16gb-mac-reference.md): understand active-weight memory, sparse SSD access, KV cache, and Mac memory tiers.
- [Harness adapters for Qwen 3.8](references/harness-adapters-qwen-hugging-face-reference.md): train open models for Pi, Hermes Agent, or OpenCode and choose specialist versus super-adapters.

Use the [root README](../README.md) for the complete repository overview.

# Harness Adapters: Training Qwen for a Coding Harness Reference

Source video: https://www.youtube.com/watch?v=4nnFw0TPDKM

## Purpose of this guide

Use harness adapters to improve an open model for the exact coding agent and task distribution you actually run. This guide separates the model-training recipe, benchmark evidence, and practical deployment choices for Pi, Hermes Agent, OpenCode, and a merged super-adapter.

## Video metadata

- Title: Harness Adapters - Train Your Model to Your Harness
- Creator: Sam Witteveen
- Duration: 16:23
- Published: 2026-11-23

## Global prerequisites

- A target open-weight model and one or more agent harnesses.
- Real coding tasks with deterministic verification: tests, build checks, benchmark graders, or verifiable business assertions.
- A training environment that can run the model, harness, sandbox, and RL trainer together.
- GPUs sufficient for vLLM serving and training; the reference project used two NVIDIA B200 GPUs.
- A held-out evaluation set that is not used for training or adapter selection.
- A model-serving stack that supports LoRA merging or loading adapters.

## Official documentation to keep open

- Hugging Face article: https://huggingface.co/blog/harness-adapters-at-scale
- Harness Hub: https://huggingface.co/harness-hub
- Harness adapter collection: https://huggingface.co/collections/harness-hub/qwen38-27b-harness-adapters
- Pi adapter: https://huggingface.co/harness-hub/Qwen3.8-27B-pi-adapted
- Hermes adapter: https://huggingface.co/harness-hub/Qwen3.8-27B-hermes-adapted
- OpenCode adapter: https://huggingface.co/harness-hub/Qwen3.8-27B-opencode-adapted
- Super-adapter: https://huggingface.co/harness-hub/Qwen3.8-27B-super-adapter
- Training example: https://github.com/huggingface/trl/tree/main/examples/async_grpo_harbor
- OpenEnv Harbor integration: https://openenv.github.io/OpenEnv/main/environments/harbor

## Overlap with existing notes

- Existing repository coverage:
  - [AI harnesses: sessions, storage, and sync](../../ai-harnesses.md) explains the model/harness distinction.
  - [GGUF, MLX, and NVFP4 Local Model Reference](local-ai-model-formats-reference.md) covers model format and hardware compatibility.
- Overlap:
  - Both guides distinguish a model from the runtime or harness around it.
- Distinction:
  - This guide is tactical and strategic about adapting model weights to a harness and workload. The existing harness guide covers session storage and sync, while the model-format guide covers selecting model files.

## Chapter-by-chapter reference

### 0:00 Intro

- **Concept:** Frontier model teams increasingly ship a model and harness together. Open models and open harnesses usually are not co-trained, so the combination is left to the user.
- **Prerequisites:** Understand that a harness includes prompts, tool schemas, context management, and agent-control behavior.
- **When to use:** When a base model is strong in general but its tool use or answer quality is inconsistent inside a specific agent workflow.
- **Example:** Compare the same Qwen3.8-27B weights under Pi, OpenCode, and Hermes instead of assuming each harness behaves identically.

### 1:19 Hugging Face's harness adapters

- **Concept:** Hugging Face trained small LoRA adapters for Qwen3.8-27B, one for each of three harnesses. They complement frozen base weights and aim to improve both correctness and efficiency.
- **Prerequisites:** A LoRA-compatible serving stack and a benchmark that evaluates the model inside each actual harness.
- **When to use:** Use a specialist adapter when one team or product consistently uses a single harness.
- **Example:** Load the Pi adapter for Pi, the Hermes adapter for Hermes Agent, or the OpenCode adapter for OpenCode.

### 2:44 Why fit a model to a harness?

- **Concept:** A general-purpose model is trained to perform broadly, not to match a specific tool schema or context policy. Harnesses can differ in tool names, system prompts, compaction behavior, and whether earlier reasoning turns remain in context.
- **Prerequisites:** Instrument or record the target harness rather than reconstructing it from a generic agent loop.
- **When to use:** When harness-specific behavior materially changes benchmark scores or tool-call counts.
- **Example:** In the project's example, Pi discards early reasoning turns while OpenCode and Hermes retain them.

### 3:58 Higher score, half the tokens

- **Concept:** Fitting the model to the harness can reduce both overthinking and unnecessary tool use. On Terminal-Bench 2.1 under Pi, the base model scored 39.1% and used about 2.9K tokens per task; the adapter reached about 55% pass@1 with 1.5K average tokens.
- **Prerequisites:** Capture token counts and tool calls alongside pass/fail, not only a final success score.
- **When to use:** Use this result pattern when you care about latency or cost as well as benchmark correctness.
- **Example:** Report pass@1, average tool calls, total tokens, and failures in the same table before and after adaptation.

### 7:38 What is a harness adapter?

- **Concept:** A harness adapter is a LoRA fine-tune: a small set of extra weights on top of frozen model weights, trained with RL inside one specific harness.
- **Prerequisites:** LoRA/PEFT support and a reward signal that can evaluate complete agent outcomes.
- **When to use:** When the desired behavior can be measured in a sandbox and transfer of general model quality is less important than fitting a target workload.
- **Example:** The Qwen3.8-27B LoRA is attached with `all-linear`, trained with AsyncGRPO, and served or merged into the base model.

### 8:50 Training inside the real harness

- **Concept:** Run the exact shipped harness in a sandbox instead of reimplementing a generic agent loop. A proxy records model outputs and the RL trainer learns from those traces.
- **Prerequisites:** Harbor/OpenEnv-compatible task containers, the target harness already installed, and a proxy or rollout recorder.
- **When to use:** Use this for harness-bound behavior: tool selection, short trajectories, context compaction, and harness-specific control flow.
- **Example:** The project used Docker images containing Pi 1.5.2, OpenCode 2.2.7, or Hermes Agent v0.22.6, plus TRL AsyncGRPOTrainer and the Harbor/OpenEnv stack.

### 11:02 Reward and compute

- **Concept:** The final reward combines task correctness with a small tool-efficiency bonus. Task selection excludes work solved by every attempt and work solved by no attempt, leaving examples the model solves only sometimes.
- **Prerequisites:** A verifier that tests the right outcome, wrong-answer controls, and an eligibility/difficulty filter.
- **When to use:** Use GRPO when multiple agent rollouts for the same task provide mixed scores and comparative learning signal.
- **Example:** The reward uses verifier pass/fail plus a 0.1 efficiency bonus. Each base-model rollout ran several times to classify tasks as always solved, never solved, or sometimes solved.
- **Compute:** Each final adapter used two B200 GPUs: one for the vLLM server and one for training.

### 11:35 The super-adapter

- **Concept:** The three LoRA updates can be concatenated and merged into one adapter. The project found that applying each rank update at 50% produced the best balance across harnesses.
- **Prerequisites:** PEFT-style LoRA merging support and a small cross-harness benchmark for merge weights.
- **When to use:** Prefer the super-adapter for an application that may switch among two or more of the tested harnesses. Prefer specialists for one stable harness.
- **Example:** The super-adapter used rank 96 as the concatenation of rank-32 updates at half strength. It improved mean pass@1 from 39.5% to 49.0% with thinking off across six harness/benchmark combinations.

### 13:39 The Pi adapter under OpenCode

- **Concept:** A Pi-trained adapter transferred useful behavior to OpenCode. It matched or nearly matched the harness-specific result instead of being confined to Pi.
- **Prerequisites:** Cross-harness holdout tests and matched default settings.
- **When to use:** Test one adapter under the fallback harness before assuming it is completely harness-specific.
- **Example:** Pi reached 54.0% under OpenCode on Terminal-Bench 2.1, compared with 44.8% for the base model and 52.4% for OpenCode's specialist.

### 14:52 Caveats

- **Concept:** Adapter behavior depends on thinking mode, task distribution, harness defaults, and whether the benchmark is representative. The project evaluated thinking off and found that specialist adapters were strongest for individual harnesses.
- **Prerequisites:** Record the exact harness version, model checkpoint, thinking setting, token limit, and evaluation protocol.
- **When to use:** Before generalizing a benchmark gain to a team or domain.
- **Example:** Super-adapter gains were strong in-sample and with thinking on, but a different out-of-distribution AutomationBench loop showed only weak or mixed transfer.

### 15:09 Wrap-up

- **Concept:** The project demonstrates an open, reproducible recipe for co-adapting a model and harness. Reuse the data pipeline for your own verifiable tasks rather than copying these adapters blindly.
- **Prerequisites:** A measured baseline, deterministic reward, sandboxed harness, held-out tasks, and a reversible adapter deployment.
- **When to use:** For teams maintaining a fixed open model and harness stack over a specific workload.
- **Example:** Start with 171 qualified tasks or fewer, train an adapter, compare it against the frozen base model, and promote it only if correctness and efficiency improve on holdouts.

## Practical implementation checklist

1. Pin the base model, harness versions, serving stack, and benchmark.
2. Define deterministic rewards from tests or verifiers; add wrong-answer and no-op controls.
3. Build sandboxed tasks in the real target harness, not a simulated agent loop.
4. Filter out tasks solved by every attempt and by no attempt; retain tasks with mixed base-model outcomes.
5. Capture full rollouts, tool calls, tokens, and verifier results.
6. Start with a LoRA and an efficiency-aware reward; keep the task result separate from implementation quality.
7. Train a specialist adapter for each target harness.
8. Merge a super-adapter only after measuring 1/3, 1/2, and full update strengths.
9. Evaluate specialist and merged adapters on held-out benchmarks with thinking mode and harness settings fixed.
10. Compare pass@1, tool calls, tokens, and latency; reject an adapter if efficiency gains trade away too much correctness.
11. Run an out-of-distribution check to detect narrow specialization.

## Companion files

- Repository overview: [README.md](../../README.md)
- Harness model-versus-harness distinction: [ai-harnesses.md](../../ai-harnesses.md)
- Local model format choices: [GGUF, MLX, and NVFP4 Local Model Reference](local-ai-model-formats-reference.md)
- Engine comparison: [Basalt vs. Strata for Qwen 3.8 Flash-Next](basalt-strata-qwen-flash-next-reference.md)

## Notes and caveats

- Transcript source: local Whisper transcript, with YouTube captions used as a cross-check and the Hugging Face blog used to verify names and benchmark figures.
- Whisper misheard several proper names and model terms, including “Cloud Code,” “Laura adapter,” and “HungFace.” These were corrected in the chapter summary and caveats from the official post and metadata.
- Whisper also garbled the model name and framework terms; the official source identifies Qwen3.8-27B, LoRA, Hugging Face, Harbor, OpenEnv, GRPO, and TRL.
- The YouTube captions were usable but less faithful than Whisper for coverage. No long transcript passages are reproduced in the chapter summary.
- Cross-harness and benchmark numbers can be useful only within the same fixed harness, checkpoint, token budget, and evaluation protocol. The blog explicitly warns against ranking Pi, Hermes, and OpenCode against one another without matched settings.
- Thinking-on versus thinking-off behavior differs. Specialist adapters were trained with thinking off; separate benchmark tables compare thinking mode explicitly.
- Out-of-distribution transfer to AutomationBench was mixed and should not be treated as evidence that every adapter generalizes beyond coding tasks.

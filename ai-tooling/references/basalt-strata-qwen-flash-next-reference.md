# Basalt vs. Strata: Qwen 3.8 Flash-Next Reference

Source video: https://www.youtube.com/watch?v=wC6jsOU4jII

## Purpose

This reference distills Kai's comparison of Strata and Basalt for running Qwen 3.8 Flash-Next locally. Its main lesson is to compare like-for-like model behavior: a faster tokens-per-second result may be trading off expert-routing completeness, while real task-time gains depend on hardware, operating system, memory, and workload.

## Video metadata

- Title: Basalt Runs Qwen 3.8 Flash Next At 224 Token/sec
- Creator: Kai
- Duration: 26:13
- Published: 2026-11-18

## Global prerequisites

- A supported local inference engine and a model pack compatible with it.
- Basic awareness of GPU VRAM, system RAM, CUDA/driver versions, and model quantization.
- A representative local workload that can be run repeatedly with identical prompts, files, context, and output settings.
- Enough disk space and memory to preserve the existing setup while testing an alternative.
- A way to record engine versions, configuration flags, task duration, quality results, and resource usage.

## Project documentation and sources

The video description links to the projects and benchmark material it discusses:

- [Strata source repository](https://github.com/Niko1221/Strata)
- [Strata v0.1.42 release](https://github.com/Niko1221/Strata/releases/tag/v0.1.42)
- [Strata quantization documentation](https://github.com/Niko1221/Strata/blob/main/docs/QUANTS.md)
- [Basalt source repository](https://github.com/jesdga95/basalt)
- [Basalt community benchmarks](https://basalt.jgulfo.com/community)
- [Basalt issue #309](https://github.com/jesdga95/basalt/issues/309)
- [Adamant fork](https://github.com/nixcat-dev/adamant)
- [Akita on Rails benchmark write-up](https://www.akitaonrails.com/en/2026/10/27/llm-benchmark-best-open-source-llms-for-home-hardware/)

These are the sources cited by the video; verify current support, benchmark methodology, and release notes before acting on version-specific claims.

## Overlap with existing notes

- [GGUF, MLX, and NVFP4 local model reference](local-ai-model-formats-reference.md) helps choose a model format and quantization for the machine.
- This guide starts after that choice: it compares engine behavior, expert skipping, and task-level performance for this particular model.
- Use the local-model reference for file selection; use this reference to design a fair engine comparison and decide whether switching is worth the operational cost.

## Chapter-by-chapter reference

### 0:00 Strata vs. Basalt: the 170 tok/s thread

- **Concept:** A striking speed report for the same model and GPU is a reason to investigate, not proof that the runtime alone is faster. File choice, context, output type, configuration, and quality tradeoffs can differ.
- **Prerequisites:** Know the engine, model pack, GPU, and test conditions behind each result.
- **When to use:** When an online benchmark appears much faster than your own local run.
- **Example:** Before switching, record your current engine version, model pack, context length, prompt, output type, and elapsed task time.

### 1:21 Qwen 3.8 Flash-Next and the two engines

- **Concept:** The video describes Strata as a broad-hardware engine and Basalt as a Strata fork optimized for Nvidia Blackwell GPUs. The model is described as a 125-billion-parameter mixture-of-experts model whose active experts are routed dynamically.
- **Prerequisites:** Identify the engine and model-pack versions currently installed.
- **When to use:** Before using engine-specific tuning or interpreting published results.
- **Example:** Keep a short setup record: GPU model, driver/CUDA version, engine release, model pack, and launch flags.

### 2:45 The benchmarks everyone is sharing

- **Concept:** The video reports higher Basalt throughput and lower prompt-processing time in selected tests, but later explains that some comparisons had different expert-skip behavior. Treat the quoted figures as source-reported results, not universal expectations.
- **Prerequisites:** Access to the original benchmark conditions and the same model pack for both engines.
- **When to use:** When deciding whether a headline tokens-per-second result merits a local test.
- **Example:** Re-run the same coding task and prompt under both engines, first matching skip settings and then comparing each engine's preferred configuration separately.

### 4:10 Who can actually run Basalt (RTX 50 only)

- **Concept:** At the time of the video, Basalt is described as requiring an RTX 50-series Blackwell card as its primary GPU, along with CUDA 13 and an R580-or-newer driver. The speaker says RTX 40-series hardware may be a secondary card, not the primary one; other vendors and Macs are outside the stated support.
- **Prerequisites:** Check current Basalt requirements against the installed GPU, driver, and CUDA runtime.
- **When to use:** Before downloading Basalt or spending time converting model files.
- **Example:** If the system's main GPU is an RTX 4080, AMD card, Intel GPU, or Apple Silicon, do not plan a Basalt migration based on this video; re-check current project documentation for changes.

### 5:43 The “RTX 3080” misquote

- **Concept:** The video corrects a circulated benchmark attribution: its cited 218.6-token/s row is said to be an RTX 5080, not an RTX 3080. Benchmark summaries are easy to repeat incorrectly when numbers lose their hardware context.
- **Prerequisites:** Access to the original benchmark table rather than a repost or screenshot.
- **When to use:** Whenever a performance claim seems to include hardware that the engine does not support.
- **Example:** Link to the benchmark row and confirm GPU model, engine version, quantization, and operating system before quoting its result.

### 6:32 How a mixture-of-experts model runs on your GPU

- **Concept:** The model is described as routing tokens through selected experts. Because a consumer GPU cannot hold all experts, engines may keep most data in system RAM and handle GPU misses through transfers or CPU computation.
- **Prerequisites:** Understand that model parameters, active experts, VRAM residency, and system RAM usage are different quantities.
- **When to use:** When diagnosing why a large MoE model runs on a smaller GPU or why speed varies with VRAM and system memory.
- **Example:** Monitor VRAM, RAM, CPU load, and disk activity during a fixed prompt; use the measurements to identify whether misses are transfer-, compute-, or memory-bound.

### 7:52 The route tail skip Strata turns on by default

- **Concept:** The speaker says Strata can skip lower-ranked expert routes to reduce work when experts are unavailable. This makes generation faster but may make the effective computation less complete than the downloaded model suggests. The video says this behavior is enabled by default for some configurations beginning with a particular release.
- **Prerequisites:** Check the installed Strata release, hardware, quantization, config, and current documentation; defaults may differ across versions.
- **When to use:** When reviewing quality changes after an engine update or comparing Strata against another engine.
- **Example:** Inspect the active configuration and compare a representative evaluation with the skip enabled and disabled, recording both quality and speed.

### 9:28 The RTX 5080 case: 80 → 66 tok/s

- **Concept:** The video uses one Windows/RTX 5080 report to show how a speed advantage can be misleading: disabling Strata's skip lowered its rate from roughly 80 to 66 tokens/s, while the reported Basalt full-model run was about 93. Enabling a comparable skip in Basalt raised its speed further.
- **Prerequisites:** Match skip behavior before interpreting engine-to-engine throughput.
- **When to use:** When raw throughput comparisons may hide different model computations.
- **Example:** Publish two results per engine: full-route quality mode and optimized mode, with the exact settings listed beside each number.

### 11:48 What the skip costs in quality

- **Concept:** The video cites tests where the quality effect varies by quantization and VRAM. It reports small differences in some lower-bit evaluations and larger divergence in a cited Q4 case; the speaker also describes a reasoning score drop in one test. These are source-reported results and do not establish the impact for every task.
- **Prerequisites:** A task-specific quality check, such as a fixed coding test suite, factual questions, or chained-reasoning evaluations.
- **When to use:** When choosing between maximum throughput and faithful use of the downloaded model.
- **Example:** Compare outputs against a baseline with fixed prompts and a scoring rubric; include failure cases, not just average tokens/s.

### 14:31 The one-line fix: `STRATA_ROUTE_TAIL_SKIP=0`

- **Concept:** The chapter title names `STRATA_ROUTE_TAIL_SKIP=0` as the setting to disable the skip. The speaker says disabling it can lower speed while restoring the full routing behavior.
- **Prerequisites:** Confirm the exact setting name, scope, and syntax for the installed Strata release before editing configuration. The audio describes a configuration entry and a shell setting, but engine interfaces can change.
- **When to use:** When the current Strata setup is skipping routes and model completeness matters more than peak throughput.
- **Example:** Back up the current config, verify the release-specific documentation, apply the documented equivalent of `STRATA_ROUTE_TAIL_SKIP=0`, then rerun the same quality and performance tests.

### 15:28 Pin your engine version

- **Concept:** The video recommends pinning a known-good engine version because both projects are moving quickly and updates can change memory use, speed, or flags. It mentions component-use and rollback commands, but exact CLI syntax should be checked against the installed version.
- **Prerequisites:** Know the working engine version and retain its release notes/configuration.
- **When to use:** Before an update on a production-like workflow or before a deadline.
- **Example:** Record the working release and model pack; update only in a separate test run, review the changelog, and keep a rollback path.

### 16:14 What switching really gets you: 25% less waiting

- **Concept:** Tokens per second do not translate directly into job completion time because agent tasks also spend time reading context, calling tools, running code, and waiting for tests. The video reports about 25% faster completion in one controlled coding-task comparison.
- **Prerequisites:** A repeatable task with identical inputs and a stopwatch or automated timing.
- **When to use:** When deciding whether a faster engine saves meaningful time in actual use.
- **Example:** Time a four-turn coding task from start to verified test completion; run several repetitions and compare medians rather than extrapolating from token throughput.

### 18:10 Why Basalt's headline numbers run high

- **Concept:** The video says the community headline figure averages chat, prose, and structured output, while structured output can benefit disproportionately from prediction. A headline may therefore overstate ordinary prose speed.
- **Prerequisites:** Know the output types and aggregation method behind a benchmark.
- **When to use:** When comparing advertised throughput with free-form coding or writing.
- **Example:** Separate prose, chat, and JSON measurements in a benchmark report instead of presenting a single blended rate.

### 18:45 Where Basalt struggles: Windows, laptops, parallel agents

- **Concept:** The speaker reports unresolved Windows performance variance, battery-related CPU throttling effects on laptops, and weaker prompt-processing throughput under parallel requests. These limitations may outweigh single-request speedups.
- **Prerequisites:** Test on the intended operating system, power profile, and concurrency level.
- **When to use:** For Windows workstations, mobile systems used unplugged, or shared local inference servers.
- **Example:** Run one task on AC power and battery, then repeat with the intended number of parallel agents; compare task completion time, not only isolated generation speed.

### 21:13 The cost of switching

- **Concept:** Switching may require a separate model-pack format, conversion or redownload, substantial disk space for parallel evaluation, and more maintenance. The video also contrasts project maturity and release cadence, while noting that both engines are changing rapidly.
- **Prerequisites:** Check storage, conversion tooling, model compatibility, release notes, and maintenance capacity.
- **When to use:** Before committing to a new engine or replacing a stable setup.
- **Example:** Keep the existing model and engine intact; budget the needed disk space for a second pack and remove it only after the comparison is complete.

### 22:48 Stay on Strata or switch to Basalt?

- **Concept:** The video recommends staying on Strata outside supported Blackwell hardware, and being cautious on Windows, battery-powered laptops, parallel workloads, or stable setups. Basalt is presented as worth testing primarily on a supported RTX 50-series Linux system with adequate RAM and mostly sequential workloads.
- **Prerequisites:** Map the setup against current engine compatibility and test conditions.
- **When to use:** As a decision gate before any migration.
- **Example:** Stay put if compatibility or workload conditions do not match. If they do, trial Basalt alongside Strata using identical model behavior and real tasks before switching.

### 24:28 What to do first

- **Concept:** The speaker's order of operations is to verify Strata's skip behavior first, pin a known-good version, and only then test Basalt where hardware and workload fit. The final recommendation is to judge full-model behavior with real jobs timed end-to-end.
- **Prerequisites:** A backup config, a verified setting reference, and a repeatable workload.
- **When to use:** When applying the video's recommendations to an existing local setup.
- **Example:** (1) Audit settings and version, (2) compare skip on/off for quality and speed, (3) pin the baseline, (4) test Basalt only if supported, then (5) decide from end-to-end timings.

## Practical evaluation checklist

1. Record GPU, operating system, driver/CUDA, RAM, engine release, model pack, context, and config flags.
2. Verify the currently active expert-skip behavior and confirm its documented setting before changing it.
3. Benchmark the same prompts and files with matched routing behavior.
4. Score model quality on representative tasks as well as tokens per second.
5. Measure full task time, including prompt processing, tool calls, tests, and waiting.
6. Repeat under the actual OS, power profile, and concurrency expected in daily use.
7. Preserve a working engine/config and pin known-good versions before updating.
8. Switch only if the tested end-to-end benefit justifies the storage, conversion, and maintenance cost.

## Companion files

- [GGUF, MLX, and NVFP4 local model reference](local-ai-model-formats-reference.md)
- [AI tooling index](../README.md)

## Notes and caveats

- The reference is based on all 17 chapters, the local Whisper transcript, and the downloaded English captions. The captions were used to cross-check chapter coverage; product terms were taken from Whisper and verified against the source description where possible.
- The transcript and benchmarks are the video's claims, not an independent reproduction. Hardware support, defaults, commands, speed figures, and quality measurements are version-specific and should be checked against current project documentation.
- The audio does not make the exact tail-skip configuration syntax fully clear. The chapter title gives `STRATA_ROUTE_TAIL_SKIP=0`; verify that key and its use for the installed release before changing a config or launch command.

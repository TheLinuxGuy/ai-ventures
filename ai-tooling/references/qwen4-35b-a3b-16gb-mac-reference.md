# Running Qwen 4 35B-A3B on a 16 GB Mac

Source video: https://www.youtube.com/watch?v=SPcXALaeOx0

## Purpose

This reference explains the video's approach to running a 35B mixture-of-experts model on a base-memory Apple Silicon Mac. The central idea is to size memory around what must be accessed for each generated token—not just the total model-file size—and to keep frequently used expert weights resident rather than paging them from SSD.

## Video metadata

- Title: Qwen 4 35B on a 16GB Mac Mini Shouldn't Work. Here's Why It Does.
- Creator: The 10x Stack
- Duration: 12:08
- Published: 2026-12-06

## Global prerequisites

- Apple Silicon Mac with unified memory; the video focuses on a 16 GB M4 Mac mini.
- A runtime and model build that support the model architecture, such as a compatible llama.cpp or MLX-based app.
- Familiarity with model quantization, unified memory, SSD paging, context length, and KV cache.
- A way to monitor memory pressure and benchmark prompt processing and generation separately.
- A representative evaluation set; throughput alone does not establish model quality.

## Official documentation and source material

- [Qwen4-35B-A3B model card](https://huggingface.co/Qwen/Qwen4-35B-A3B)
- [Qwen4 announcement on Hugging Face](https://huggingface.co/blog/qwen4)
- [Unsloth Qwen4 documentation](https://docs.unsloth.ai/models/qwen4)
- [llama.cpp](https://github.com/ggml-org/llama.cpp)
- [MLX](https://github.com/ml-explore/mlx)

The video description also links to [the model creator's social post](https://x.com/BlockInsight214/status/2128845637957615618). Treat third-party benchmarks as reported results, not independent guarantees.

## Overlap with existing notes

- [GGUF, MLX, and NVFP4 local model reference](local-ai-model-formats-reference.md) covers quantization, format, and hardware-compatible file selection.
- This guide narrows in on one model family and one hardware class: MoE active-weight traffic, n-gram embedding offload, KV-cache size, and memory-sensitive Mac setup.
- Use the format guide to choose a compatible file; use this guide to estimate whether a particular quantization and context will fit and remain fast.

## Chapter-by-chapter reference

### 0:00 Bigger Model, Twice the Speed

- **Concept:** The video reports that a 2-bit Qwen 4 35B-A3B build produced about 32 tokens/s on a 16 GB Mac mini, compared with about 17 tokens/s for a 4-bit dense 8B model on the same machine. The larger total parameter count does not mean all parameters are read for each token.
- **Prerequisites:** Confirm the model build, runtime, hardware, context size, and sampling settings behind any claimed comparison.
- **When to use:** When a model's total parameter count or file size seems to rule it out before considering its architecture.
- **Example:** Compare measured generation speed and memory use for both models on the same Mac rather than assuming the 35B model must be slower.

### 1:23 The Pipe That Sets Your Speed

- **Concept:** Apple Silicon uses unified memory shared by CPU and GPU. For token-by-token generation, memory bandwidth and the amount of weight data touched per token place an upper bound on throughput. The speaker estimates about 120 GB/s bandwidth on the M4 Mac mini used in the test.
- **Prerequisites:** Know the Mac chip's memory bandwidth and distinguish theoretical ceilings from real application performance.
- **When to use:** When estimating whether a model's decode rate is plausible or identifying memory traffic as the bottleneck.
- **Example:** For a dense 8B model at 4 bits, the speaker estimates about 5 GB of weight traffic per token; 120 GB/s divided by 5 GB/suggests a theoretical ceiling near 24 tokens/s, before runtime overhead.

### 2:32 Experts: 1GB Per Word, Not 5

- **Concept:** The video describes Qwen 4 35B-A3B as a mixture-of-experts architecture with 40 layers and 256 experts per layer. Its router selects eight experts plus a shared expert for a token, leaving other experts inactive. The speaker estimates around 3B active parameters and roughly 1 GB of 2-bit weight traffic per token.
- **Prerequisites:** Understand the difference between total parameters and active parameters in an MoE model.
- **When to use:** When comparing dense and MoE models or estimating decode bandwidth from a model's active weights.
- **Example:** Compare per-token traffic estimates rather than comparing only the 35B model label with an 8B dense model label.

### 3:04 Why the Last Qwen Didn't Fit

- **Concept:** The video contrasts Qwen 4 with a previous MoE model that had a larger working set in practice. When frequently needed parameters do not fit in GPU-accessible unified memory, some work may run on the CPU, reducing prompt-processing and generation performance.
- **Prerequisites:** Measure actual memory allocation and identify CPU fallback or SSD paging in the selected runtime.
- **When to use:** When a nominally compatible model loads but performs far below expectations.
- **Example:** During a fixed prompt test, monitor memory pressure and CPU/GPU utilization to determine whether model components are spilling out of the fast path.

### 3:51 The Hidden 20B Phrase Book

- **Concept:** The video says the model package includes a large n-gram embedding table (described as a phrase book) and a small drafting component in addition to the main 35B model. It estimates that the n-gram table holds about 20B parameters but is accessed sparsely, so it can live on SSD while the frequently accessed weights remain in memory. The speaker estimates about 16 lookups and 18 KB of table reads per generated token.
- **Prerequisites:** Verify the model-card architecture and the runtime's support for offloading the n-gram table; this is architecture-specific, not a general MoE rule.
- **When to use:** When deciding whether a model package larger than unified memory can still run efficiently because only part of its data needs frequent access.
- **Example:** Confirm that the runtime places the supported lookup table on SSD and keeps the model's active expert weights resident; monitor disk reads to ensure they remain modest after warm-up.

### 5:27 It Fits, and Both Speeds Flip

- **Concept:** The video attributes the 16 GB result to keeping the per-token working set in approximately the 12 GB that macOS makes available to the GPU, while leaving the sparsely accessed table on SSD. It reports improved prompt-processing and generation speeds versus the previous model on the same machine.
- **Prerequisites:** Account for macOS and application overhead; the full 16 GB is not available to model weights.
- **When to use:** When estimating whether a model can run without continuously paging active weights.
- **Example:** Check the runtime's actual resident memory and macOS memory pressure instead of assuming that file size equal to or above unified memory means it cannot run.

### 5:56 Long Chats Barely Slow It Down

- **Concept:** The video explains that KV cache memory grows with context length. It describes Qwen 4 as using Gated DeltaNet in many layers and limiting full attention to selected tokens, reducing the reported cache requirement to around 25 KB per token. In the example, generation declined from about 32 tokens/s with an empty chat to about 29 tokens/s at 16K context.
- **Prerequisites:** Know whether the runtime supports the architecture's attention/cache design and how it allocates KV cache.
- **When to use:** When planning long conversations on a memory-constrained device.
- **Example:** Test speed and memory at the expected context length (for example 4K, 8K, and 16K), rather than validating only an empty prompt.

### 7:13 Is the 2-Bit File Any Good?

- **Concept:** The speaker cites Unsloth evaluations of 300 math, coding, and knowledge questions: about 95% for the full/4-bit files and 93.5% for the 2-bit file. The video also reports lower next-token agreement for 2-bit quantization and notes that very small builds may repeat themselves.
- **Prerequisites:** Use evaluation tasks representative of your own work; small benchmark samples do not predict every use case.
- **When to use:** When trading precision for a model that fits the memory budget.
- **Example:** Run your own coding, reasoning, and factual tests on the 2-bit file and a higher-bit alternative before choosing a daily model.

### 8:56 The Rule: 30 Tokens a Second or 5

- **Concept:** The video argues that offloading a sparsely read table can be inexpensive, while offloading frequently needed experts to SSD can bottleneck every generated token. It attributes very low rates on some devices to expert weights being paged from disk.
- **Prerequisites:** Distinguish intentional sparse lookups from frequent paging of active model weights; check disk activity and memory pressure.
- **When to use:** When a model loads but returns only a few tokens per second or makes the whole Mac sluggish.
- **Example:** Compare performance after ensuring the active experts fit in memory; do not infer that SSD-based table access and SSD-paged experts have equivalent costs.

### 9:36 Best Setup for a 16GB Mac

- **Concept:** The video's suggested configuration is a 2-bit Unsloth `IQ2_XXS` build, approximately 16K context, one loaded model at a time, and closing memory-heavy apps. It says the Unsloth app keeps the n-gram table on SSD, while llama.cpp requires corresponding options. It also suggests disabling thinking for ordinary chat and updating the runtime for architecture support.
- **Prerequisites:** Verify the exact model filename, runtime options, context setting, and thinking-mode controls for the current release.
- **When to use:** As a starting point for testing on a 16 GB Apple Silicon Mac, not as a guaranteed universal configuration.
- **Example:** Start with `IQ2_XXS`, cap context near 16K, close other memory-heavy apps, and benchmark after the model has warmed up.

### 10:20 Was I Wrong About 32GB?

- **Concept:** The video presents memory tiers as quality and context choices: 16 GB for 2-bit, 24 GB for 3- or 4-bit, and 32 GB for 4-bit with more room for long documents. It reports higher rates on larger-memory Macs and a 20–40% speculative-decoding gain in an Unsloth test on an M5 Max.
- **Prerequisites:** Match model quantization, context, runtime, and Mac chip when comparing tiers.
- **When to use:** When buying a Mac for local inference or deciding whether a higher-memory configuration is worth the cost.
- **Example:** If 4-bit quality or longer contexts are important, test whether 24/32 GB materially improves your work before paying for the upgrade.

### 11:04 What to Buy Now

- **Concept:** The speaker reframes memory as determining not only which model runs, but also the achievable quantization quality and conversation length.
- **Prerequisites:** Decide which matters most for your tasks: model capability, quantization fidelity, context length, or concurrent applications.
- **When to use:** When selecting a machine specifically for local models.
- **Example:** Use the same model and workload to compare 16 GB at 2-bit with 24/32 GB at 4-bit; judge output quality and context needs alongside speed.

### 11:35 Back to the Three Bars

- **Concept:** The closing model is that total parameter count is less useful for estimating decode speed than the data the chip must access per token. The video summarizes the Qwen 4 advantage as lower active-weight traffic plus sparse reads from the larger lookup component.
- **Prerequisites:** Have a working estimate of active weight traffic and know whether the runtime keeps it resident.
- **When to use:** When comparing future architectures that combine active and sparsely accessed components.
- **Example:** For a new model, ask what data is read for every token, what can remain on SSD, and whether active weights fit in unified memory before relying on its headline parameter count.

## Practical setup checklist

1. Confirm the exact model card, quantization, and runtime support.
2. Check unified memory available to the GPU after macOS and other apps reserve their share.
3. Keep the frequently accessed expert working set in memory; avoid repeated SSD paging.
4. For a 16 GB test, start with the video-recommended 2-bit `IQ2_XXS` build and a moderate context.
5. Test generation and prompt-processing speeds separately at empty and realistic context lengths.
6. Score representative outputs against a higher-bit baseline; do not equate token agreement with task quality.
7. Watch memory pressure, CPU fallback, and disk activity; change one setting at a time.
8. Use 24/32 GB or more when your workload needs higher quantization quality, longer context, or concurrent apps.

## Companion files

- [GGUF, MLX, and NVFP4 local model reference](local-ai-model-formats-reference.md)
- [Basalt vs. Strata for Qwen 3.8 Flash-Next](basalt-strata-qwen-flash-next-reference.md)
- [AI tooling index](../README.md)

## Notes and caveats

- This guide covers all 13 chapters and is based on the local Whisper transcript, cross-checked against the downloaded English captions. Model terminology was checked against the links in the video description where possible.
- Performance, memory, and quality figures are those reported in the video, not independently reproduced results. Hardware generation, runtime build, model file, macOS version, context, and workload can change results substantially.
- The video discusses newly released model and hardware names. Re-check the model card and runtime documentation for current availability, architecture support, license terms, and quantization files before downloading or purchasing hardware.
- SSD offload behavior is runtime- and component-specific. The guide's recommendation to keep active experts resident should not be read as a general claim that every model component can be moved to disk without a performance penalty.

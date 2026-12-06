# GGUF, MLX, and NVFP4 Local Model Reference

Source video: https://www.youtube.com/watch?v=8VEFXOXcTgM

## Purpose of this guide

Use this guide to choose a local AI model file that fits the available memory and hardware, and to avoid downloading a format or precision level that your runtime cannot use. It separates the three decisions in a Hugging Face listing: how much a model is quantized, what quantization recipe was used, and which runtime format matches the machine.

## Video metadata

- Title: GGUF vs MLX vs NVFP4: Which AI Model Should You Download?
- Creator: Bart Explains Local AI
- Duration: 13:08
- Published: 2026-11-17

## Global prerequisites

- A machine on which you can check available unified memory, RAM, or VRAM.
- A local model runtime such as LM Studio, Ollama, oMLX, or llama.cpp.
- Enough spare memory for the model context and chat state; do not reserve only the model file's size.
- Familiarity with the Hugging Face model page and its Files and Tree navigation.

## Official documentation to keep open

- Hugging Face Hub documentation: https://huggingface.co/docs/hub
- llama.cpp: https://github.com/ggml-org/llama.cpp
- MLX: https://github.com/ml-explore/mlx
- LM Studio: https://lmstudio.ai/
- Ollama: https://ollama.com/
- oMLX: https://omlx.ai/

## Overlap with existing notes

- Existing repository coverage: [README.md](../../README.md) explains AI harnesses and [ai-harnesses.md](../../ai-harnesses.md) explains that a model and a harness are separate components.
- Overlap: Both discuss local AI as a runtime choice rather than a repository implementation detail.
- Distinction: The existing notes cover harness sessions, storage, and sync. This file is a tactical model-selection guide for Hugging Face downloads and local runtimes.

## Chapter-by-chapter reference

### 0:00 So many files for one model

- **Concept:** A model name can represent many files that vary by quantization size, quantization recipe, and runtime format. Selecting the wrong combination can prevent loading or produce severe slowdowns and memory pressure.
- **Prerequisites:** Know the base model name and the memory limit of the target machine.
- **When to use:** Before the first download of any open model on Hugging Face.
- **Example:** For a 27-billion-parameter model, compare a roughly 15 GB 4-bit build with smaller or larger alternatives instead of downloading the full FP16 model.

### 0:58 Why one model comes in so many versions

- **Concept:** Hugging Face hosts a full-precision master model plus community-generated variants that trade precision for file size and hardware compatibility. The same underlying model can therefore be a Blu-ray-sized or phone-sized version of the same weights.
- **Prerequisites:** Understand that community files may be re-uploaded independently and are not necessarily identical in recipe or maintenance quality.
- **When to use:** When a model page contains multiple repositories or many files for the same architecture.
- **Example:** Treat the model family as the capability, but inspect and test the specific quantization, recipe, uploader, and format before deployment.

### 1:51 Piece 1: the size (Q4, Q8 and the Q numbers)

- **Concept:** Quantization stores model parameters with fewer bits. FP16 is approximately 16-bit full precision; Q8 is around 8-bit, Q6 smaller, Q4 a common default, and Q3/Q2 smallest. Lower precision usually saves memory at a quality cost.
- **Prerequisites:** An estimate of usable memory after leaving room for the context and conversation.
- **When to use:** Use Q8 or Q6 for a higher-quality result when spare memory is available. Use Q4 as the first practical test. Consider Q3 or Q2 only when the model must fit and testing matters more than maximum quality.
- **Example:** On a 16 GB Mac with about 12 GB usable, try an approximately 8 GB Q4 model and retain roughly 4 GB for the conversation, rather than selecting the largest file that technically fits.

### 3:52 Piece 2: the recipe (K_M, K_L, IQ, Unsloth UD)

- **Concept:** Letters after the quantization level describe a packing or scaling recipe. K variants protect important parameters more carefully. M means medium and L means large within a level, while IQ recipes aim to improve very small quantizations. Unsloth UD and other uploader-specific names can encode dynamic or brand-specific recipes.
- **Prerequisites:** One already-selected quantization level, such as Q4.
- **When to use:** Prefer a known M or L variant as a safer starting point. Prefer IQ recipes when strong quality is especially important at very low precision. Prefer established uploaders for repeatable, trustworthy files.
- **Example:** Start with `Q4_K_M`; try `Q4_K_L` or an established uploader's Q4 variant if memory is available and quality needs improve. Avoid random-account downloads until their files and checksums have been independently established.

### 6:04 Piece 3: the format (GGUF, MLX, NVFP4)

- **Concept:** Format decides engine and hardware compatibility.
  - **GGUF:** The broad default for llama.cpp-based runtimes. Runs across Windows, macOS, Linux, CPU-only machines, and common GPU combinations.
  - **MLX:** Apple's format for Apple Silicon, commonly labeled 4-bit or 8-bit instead of Q4/Q8.
  - **NVFP4:** Nvidia's 4-bit format for supported current-generation RTX 50-series and Spark hardware. It is primarily a speed optimization, not a memory-saving benefit over comparable 4-bit variants.
- **Prerequisites:** Check the operating system and GPU family before filtering a model page.
- **When to use:** GGUF for broad compatibility. MLX for Apple Silicon performance. NVFP4 only on supported Nvidia hardware.
- **Example:** On an Apple Silicon Mac, choose an MLX 4-bit file and run it in LM Studio or oMLX. On an Intel laptop or AMD Windows machine, choose GGUF. Do not expect NVFP4 acceleration on older Nvidia cards or Macs.

### 8:02 Other names you’ll see (Safetensors, GPTQ, AWQ, FP8, EXL, ONNX)

- **Concept:** These labels identify additional storage formats or server-oriented distributions.
  - **SafeTensors:** Full-precision master weights; usually too large for ordinary desktop use.
  - **GPTQ/AWQ:** Quantized formats commonly used for GPU-serving stacks.
  - **FP8:** Server-oriented 8-bit precision.
  - **EXL2/EXL3:** ExLlama formats for supported single-Nvidia-GPU workloads.
  - **ONNX/OpenVINO:** Cross-chip or Intel-oriented serving formats.
- **Prerequisites:** A runtime-specific format requirement.
- **When to use:** Use GGUF, MLX, or NVFP4 for most home setups. Use GPTQ/AWQ/FP8/EXL2/EXL3/ONNX/OpenVINO only when a serving stack or hardware profile explicitly requires them.
- **Example:** Avoid downloading a SafeTensors repository as a first attempt for LM Studio or Ollama; those runtimes need their supported quantized format.

### 8:56 The apps that run them (LM Studio, Ollama, oMLX, llama-server)

- **Concept:** The runtime is the compatibility bridge between a model file and the host hardware. LM Studio provides a visual model search and fit estimate, Ollama provides a simple local server and command-line workflow, oMLX focuses on Apple MLX models, and llama-server is the lower-level server path behind GGUF workflows.
- **Prerequisites:** Install a runtime that explicitly supports the chosen format.
- **When to use:** LM Studio for discovery and desktop experimentation. Ollama for background local serving and editor or agent integration. oMLX for Mac-focused all-day MLX workloads. llama-server or a compatible low-level engine for explicit server control.
- **Example:** Search for a model in LM Studio, verify format and memory fit, download `Q4_K_M`, then start a local server if an editor or agent needs an OpenAI-compatible endpoint.

### 10:41 What to pick for your machine

- **Concept:** The hardware matrix narrows the choice:
  - Apple Silicon: prefer MLX; LM Studio or oMLX are practical options.
  - Windows with Nvidia: GGUF in LM Studio or Ollama is the broad default.
  - Supported current Nvidia 50-series or Spark: consider NVFP4 for speed.
  - Intel laptops or AMD GPUs: GGUF in LM Studio is the simple starting point.
- **Prerequisites:** Confirm total memory and whether the GPU is actually supported by the chosen runtime.
- **When to use:** Before each model download, especially after changing machines or upgrading GPUs.
- **Example:** Use a Q4_K_M GGUF for a Windows AMD or Intel system. Use an MLX 4-bit file for an M-series Mac. Add NVFP4 only for hardware the runtime explicitly accelerates.

### 11:28 Mistakes to avoid

- **Concept:** Common failures come from choosing storage category or size without operational context: downloading SafeTensors accidentally, filling memory with a model and leaving no context budget, assuming a just-released model is compatible, and trusting unknown uploaders.
- **Prerequisites:** A verification step after download and a runtime update policy.
- **When to use:** Use this checklist before and immediately after downloading a model.
- **Example:** If a new model fails to load on day one, update the runtime; if it still fails, wait for engine support. For the first download, choose a reputable uploader and a supported format rather than the largest file.

## Practical implementation checklist

1. Check usable RAM, unified memory, or VRAM.
2. Reserve several gigabytes for context and conversation state.
3. Match the format to the machine: MLX for Apple Silicon, GGUF for broad compatibility, NVFP4 only for supported Nvidia hardware.
4. Start with Q4 or 4-bit and prefer K_M or a clearly documented equivalent.
5. Choose an established runtime and uploader.
6. Update the runtime if the model fails on release day.
7. Test the model before adopting it as a daily default.

## Companion files

- Repository overview: [README.md](../../README.md)
- Harness model-versus-harness distinction: [ai-harnesses.md](../../ai-harnesses.md)
- Engine comparison and benchmark guidance: [Basalt vs. Strata for Qwen 3.8 Flash-Next](basalt-strata-qwen-flash-next-reference.md)

## Notes and caveats

- This reference is based on the 13-minute video and cross-checking the Whisper transcript against downloaded YouTube captions. No long transcript passages are reproduced.
- The shell session could not access the user's Brave cookie database due to macOS privacy permissions, so the public YouTube metadata and captions were used. This limitation does not change the chapter map or the video's visible transcript.
- Product support and format availability change quickly. Verify the exact supported formats in the selected runtime before downloading.

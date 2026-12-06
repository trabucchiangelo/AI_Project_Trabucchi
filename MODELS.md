# Models: specs and how to re-run the study

The models are not in the delivered folder. Verifying the saved run needs no model (`README.md ›
How to verify`). The models are needed only to re-run the study; this file names everything needed.

## The models

| Role | Model | Quantisation | Context | Temperature |
|---|---|---|---|---|
| Orchestrator, descriptor, identificator | Qwen3-VL 4B Instruct | Q4_K_M (vision projector F16) | 16,384 tokens | 0.0 |
| Verificator (a different family from the descriptor) | Gemma 3 4B it | Q4_K_M (vision projector F16) | 16,384 tokens | 0.0 |

Max output tokens per call: 16,000. Every parameter is in `code/config.yaml` (`local`, `models`).

## Exact files (Hugging Face, `https://huggingface.co/<repository>/resolve/main/<file>`)

| File | Repository | Bytes | SHA-256 |
|---|---|---|---|
| `Qwen3VL-4B-Instruct-Q4_K_M.gguf` | `Qwen/Qwen3-VL-4B-Instruct-GGUF` | 2,497,281,664 | `66358cb18bb6b3b1b6675aa412c7a88ef01d228f481184d13668e5201c730a0a` |
| `mmproj-Qwen3VL-4B-Instruct-F16.gguf` | `Qwen/Qwen3-VL-4B-Instruct-GGUF` | 836,180,256 | `256f3a43bd4205ffef48d6b92715e1e70b5b0e9aef06522584967513a9985331` |
| `gemma-3-4b-it-Q4_K_M.gguf` | `ggml-org/gemma-3-4b-it-GGUF` | 2,489,757,856 | `882e8d2db44dc554fb0ea5077cb7e4bc49e7342a1f0da57901c0802ea21a0863` |
| `mmproj-model-f16.gguf` | `ggml-org/gemma-3-4b-it-GGUF` | 851,251,104 | `8c0fb064b019a6972856aaae2c7e4792858af3ca4561be2dbf649123ba6c40cb` |

Licenses: Qwen3-VL Apache-2.0; Gemma 3 Gemma Terms of Use.

## Runtime

llama.cpp `llama-server`, build 12359 (commit `b1b770d90`), from
`https://github.com/ggml-org/llama.cpp/releases`. The code starts one server per model and stops
them at the end; the experiment talks to them through llama.cpp's Anthropic-compatible API. Each
server is started as:

```
llama-server -m <gguf> --mmproj <mmproj> --host 127.0.0.1 --port <8081|8082> -c 16384 --jinja
```

Ports 8081 (Qwen) and 8082 (Gemma) must be free. A server already running elsewhere is not used.

Author's machine: Windows 11, Intel Core i9-12900HK, 64 GB RAM, CPU only (no GPU).

## How to re-run

1. Point `code/config.yaml › local` to your files: `server` (the `llama-server` executable) and,
   for each model, `gguf` and `mmproj`. Paths are relative to `code/` or absolute. Alternatively,
   keep the config and place the files next to the unzipped `deliverable/` folder:
   `local_llm/llama.cpp/llama-server.exe` and `local_llm/models/<the four files>`.
2. Short test (5 model calls, a few minutes): `RUN.cmd demo` on Windows, or
   `python scripts/smoke_test.py --backend local` from `code/`.
3. Full study: `RUN.cmd full new` on Windows, or `python -m src.run --backend local` from `code/`,
   then the analysis and checks (`code/README.md › Run`). Use `full new`: plain `full` re-checks the
   delivered run instead of starting a new one.

On macOS or Linux use your own Python (`pip install -r code/requirements.txt`); `RUN.cmd` and the
bundled Python in `code/runtime/` are for Windows.

**Time.** The study in its final design (`code/plan.md › D14`) makes 520 model calls (80
descriptions, 80 audits, 360 identifications) plus the orchestrator's turns: about 6–7 hours on the
author's CPU, from latencies measured in the pilots. The first design (1,840 calls, run 1) needed
at least about 31 hours. A GPU build of llama.cpp is much faster.

**What to expect.** Each run records the server build and the SHA-256 of every weight file in
`runs/<run>/manifest.json`. With other files, another quantisation or another llama.cpp build or
hardware, the answers can differ even at temperature 0, so the numbers of a new run can differ from
those of the delivered run; the checks apply to both.

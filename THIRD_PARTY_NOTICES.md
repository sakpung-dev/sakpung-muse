# Third-Party Notices

## Native C++ / CUDA Runtime (`sakpung_muse_server.exe`, `sakpung_muse_server_dma.exe`)

- **Zero third-party C++ libraries bundled.** The native Windows x64 runtime links only against the C++ standard library, Windows Winsock2 (`ws2_32.lib`), and NVIDIA CUDA Runtime / cuBLAS dynamic libraries (`cudart`, `cublas64_12.dll` / `cublasLt64_12.dll`) supplied by the user's CUDA 12.8+ installation.

## Python HTTP Bridge (`sakpung_muse_http_server.py`)

Uses Python standard library modules plus the following optional/runtime packages listed in `requirements.txt`:

- **Hugging Face `transformers`** — Apache License 2.0 (tokenizer & chat template rendering)
- **Hugging Face `huggingface-hub`** — Apache License 2.0 (model weight download)
- **Pillow (`PIL`)** — MIT-CMU License (optional image preprocessing for Zero-VRAM Vision `image_url` requests)

## Model Weights & Upstream Foundations

- **`meta-models/Muse-Glimmer-1.5-30B`** — Apache License 2.0 (base 52-layer dense architecture, tokenizer, chat template, config)
- **`Blackfrost-Research/Muse-Glimmer-1.5-30B-DERISKED`** — Apache License 2.0 (derisked BF16 checkpoint base and verbatim BF16 vision tower)
- **DFlash-2 Speculative Drafter Architecture** — Block-diffusion speculative decoding architecture family; SAKPUNG on-policy weights (`dflash2-nvfp4-ko.sakp`) are independently trained by SAKPUNG and released under Apache License 2.0.

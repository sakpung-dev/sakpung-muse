<div align="center">

# SAKPUNG (삭풍 朔風) · Muse-Glimmer 1.5 30B (`v0.3.0`)

**Single-GPU Windows x64 CUDA Runtime for Muse-Glimmer 1.5 30B Dense (F70-Merged `HybNV4`)**
**HybNV4 (NVFP4 + FP8) · 100% Lossless W4A16 Activations · 100% Lossless BF16 KV Cache**

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-38bdf8?style=flat-square)](LICENSE)
[![Release: v0.3.0](https://img.shields.io/badge/Release-v0.3.0-34d399?style=flat-square)](https://github.com/sakpung-dev/sakpung-muse/releases/tag/v0.3.0)
[![Hugging Face](https://img.shields.io/badge/Weights-Hugging%20Face-fbbf24?style=flat-square)](https://huggingface.co/sakpung/Muse-Glimmer-1.5-30B-NVFP4)
[![Website](https://img.shields.io/badge/Web-sakpung.com-a78bfa?style=flat-square)](https://sakpung.com)

</div>

---

![SAKPUNG Muse-Glimmer RTX Summary](media/SAKPUNG-Muse-RTX.png)

## 한국어 설명

- **F70 통합 단일 `.sakp` 1원화 (`HybNV4` · `16.87 GiB`):** 끈기(쉽게 포기하지 않는 성향)·멀티스텝 툴 호출·웹검색 신뢰성을 본체에 직접 병합(런타임 LoRA 오버헤드 `0`)한 단일 `muse-glimmer-1.5-30b-hybnv4.sakp`와, 이 타깃에 100% on-policy로 맞춘 20,000-step 22개 카테고리 Mega-QAT 드래프터 `dflash2-nvfp4-ko.sakp` 한 세트로 **RTX 5090 (`32 GB`, `sm_120a`) · RTX 4090 (`24 GB`, `sm_89`) · RTX 3090 (`24 GB`, `sm_86`) · 16 GB (`RTX 5080 / 5070 Ti / 4080 / 4070 Ti`) · 12 GB (`RTX 5070 / 4070 / 3060 12G`)** 전 기종에서 **`HybNV4 (NVFP4/FP8)` 기준 100% 무손실 `W4A16` 활성화 + 100% 무손실 `BF16` KV 캐시**로 동작합니다.
- **RTX 5090 (`400 W` 고정 · `c=1` 단일 요청 실측):** **`T=0` `252.6 tok/s`** (`step 13.87 ms`, `acc 3.71`) · **`T=0.35` `226.5 tok/s`** (`step 14.18 ms`, `acc 3.38`), 드래프터 죽은 VRAM `-1.87 GiB` 회수 + 제로-스파이크(`0–20 MiB`) 로드로 **순수 VRAM 무손실 BF16 KV `902,080` 토큰** (`16`슬롯 기본 `807,040` · `--host-kv-gb 1.5` 병행 시 `1M+`).
- **RTX 5080 16 GB 실기 검증 완료 (`SAKPUNG_C1_MAXSPEED=1` · `k=48`):** 실제 윈도우 데스크톱(상시 앱 `0.8–1.6 GiB` 점유 · PCIe 5.0 ×8 보드 `~21.2 GB/s`, 소비전력 `137 W`)에서 **`N=15` (`peak 15,155 MiB`, 스파이크 `0 MiB`, `161,408` 무손실 BF16 KV)** 기준 `bench_muse_http.py` **`T=0` `21.7` / `T=0.35` `19.9 tok/s` (파이썬 코드 `34.3 tok/s`)**, **`N=14`** 한국어 384-tok 장문 **`24.1 tok/s` (기술 산문 `27.9 tok/s`)** 실측 확인 (`N=15`↔`N=17` 100% 비트동일). 헤드리스 `28.51 GB/s` (`N=12`) 환경에서는 **`37.7` (`T=0`) / `32.4 tok/s` (`T=0.35`)**, 단일 GPU **PCIe 5.0 ×16 (`~50–55 GB/s`)** 환경 환산은 **데스크톱 `N=15` `~54–58 tok/s` · 헤드리스 `N=12` `~68–76 tok/s`** 입니다.
- **12 GB (`N=30–32`, `c=1` 최속 DMA):** `peak 11.24 GiB`, **`80,704` 무손실 BF16 KV**, `PCIe 5.0 ×8` (`28.51 GB/s`) 실측 **`15.9 tok/s`** (`PCIe 5.0 ×16` 환산 `~31–33 tok/s`), 16 GB와 100% 비트동일.
- **Zero-VRAM Streaming Vision:** `vision-vit-bf16.safetensors` (`50L BF16 ViT`, GPU 상주 `0.000 MiB`)를 선택 다운로드해 OpenAI `image_url` 멀티모달 요청을 즉시 처리할 수 있습니다.

---

## What's New in `v0.3.0`

1. **Unified F70-Aligned Target + 20k Mega-QAT Drafter:** `muse-glimmer-1.5-30b-hybnv4.sakp` bakes SAKPUNG's F70 persistence and tool/search behavioral tuning directly into `HybNV4` weights (`0` runtime LoRA overhead, `11/12` behavioral suite pass: `4/4` grit, `4/4` web-search), paired 1:1 with `dflash2-nvfp4-ko.sakp` (20,000-step 22-domain on-policy Mega-QAT + FP32 Master EMA + Post-Quant NVFP4 WiSE-FT) and bundled `drafter-lattice-v12.bin` + `shortlist-top64k.bin`.
2. **Zero-Tradeoff `-1.87 GiB` Drafter Compaction & Zero-Spike Boot (`0–20 MiB`):** Eliminated permanent `DraftPool` VRAM retention (`-1,783.6 MiB` original File7 + `-228.5 MiB` temporary 64K `listHead` + `-29 MiB` unused Screen buffer) and switched File7 ingestion to host-mapped staging. On RTX 5090 (`32 GB`), pure-VRAM lossless BF16 KV expands to **`902,080` tokens** (`max_slots=1`, or `807,040` at `max_slots=16`) with zero speed or quality tradeoff (`SHA16` 100% bit-exact).
3. **3-Architecture Unified Release (`sm_120a` / `sm_89` / `sm_86`):** Added native Ampere `sm_86` support via bit-exact software FP8/E4M3 conversion (`e4m3->f16`: `0/256`, `f32->e4m3`: `0/65,536`, `e2m1->f16`: `0/256` hardware parity errors). All 6 release binaries (`clean956` + `dma956` across 3 architectures) compile with **`0` errors / `0 bytes` register spill**.
4. **16 GB & 12 GB `c=1` Max-Speed DMA Engine (`SAKPUNG_C1_MAXSPEED=1`):** Verified live on a real **Windows desktop RTX 5080 (16 GB)** alongside `0.8–1.6 GiB` of desktop apps (`0 MiB` boot spike, `161,408` lossless BF16 KV, `137 W` under load, 100% bit-exact parity across `N=15` and `N=17`). Desktop-safe defaults (`-StreamLayers 15` on 16 GB / `32` on 12 GB) work out of the box, while headless `0 MiB` servers can pass `-StreamLayers 12` / `30` for peak speed.

---

## Quick Start (One-Shot Setup)

### Minimum System Requirements

- **OS:** Windows 10 / 11 x64
- **GPU & Driver:** NVIDIA CUDA `12.8+` driver (`cublas64_12.dll` / `cublasLt64_12.dll` on `PATH` or installed CUDA 12.8 Toolkit)
  - `sm120a` ZIP: RTX 5090 (32 GB) / RTX 5080 / 5070 Ti (16 GB) / RTX 5070 (12 GB)
  - `sm89` ZIP: RTX 4090 (24 GB) / RTX 4080 / 4070 Ti Super / 4060 Ti (16 GB) / RTX 4070 Ti / 4070 (12 GB)
  - `sm86` ZIP: RTX 3090 (24 GB) / RTX 3080 Ti / 3080 12 GB / 3060 (12 GB)
- **System RAM:** `32 GB` minimum (`64 GB+` recommended for `1M` Host KV or 16 GB / 12 GB DMA streaming)
- **Python:** `3.10+` with **`transformers>=5.0.0`** and **`jinja2>=3.1.0`** (`pip install -r requirements.txt`)
- **Disk Space:** `~21 GB` text-only (`~25 GB` with Zero-VRAM Vision)

### Step 1 — Download Prebuilt Runtime ZIP (`v0.3.0`)

Download the ZIP matching your GPU architecture from [Releases `v0.3.0`](https://github.com/sakpung-dev/sakpung-muse/releases/tag/v0.3.0) and extract it:

| Architecture | Target GPUs | Release Asset |
| :--- | :--- | :--- |
| **Blackwell (`sm_120a`)** | RTX 5090 · 5080 · 5070 Ti · 5070 | `sakpung-muse-v0.3.0-win64-sm120a.zip` |
| **Ada (`sm_89`)** | RTX 4090 · 4080 · 4070 Ti · 4060 Ti · 4070 | `sakpung-muse-v0.3.0-win64-sm89.zip` |
| **Ampere (`sm_86`)** | RTX 3090 · 3080 Ti · 3080 12G · 3060 12G | `sakpung-muse-v0.3.0-win64-sm86.zip` |

### Step 2 — Install Python Dependencies & Download Exact Weights

```powershell
pip install -r requirements.txt

# Download exact required weights (~20.2 GB, text-only):
hf download sakpung/Muse-Glimmer-1.5-30B-NVFP4 `
  muse-glimmer-1.5-30b-hybnv4.sakp `
  dflash2-nvfp4-ko.sakp `
  config.json generation_config.json tokenizer.json tokenizer_config.json chat_template.jinja `
  --local-dir .\models
```

Optional Vision add-on (download into the same `.\models` folder — auto-loaded at `0.000 MiB` GPU VRAM):
```powershell
hf download sakpung/Muse-Glimmer-1.5-30B-NVFP4 vision-vit-bf16.safetensors --local-dir .\models
```

### Step 3 — One-Click Launch

```powershell
# RTX 5090 (32 GB · 807K-902K pure-VRAM BF16 KV; pass -HostKvGb 1.5 for 1M+):
.\start_5090.ps1 -ModelDir .\models

# RTX 4090 (24 GB · sm89 ZIP) or RTX 3090 (24 GB · sm86 ZIP):
.\start_4090.ps1 -ModelDir .\models
.\start_3090.ps1 -ModelDir .\models

# 16 GB GPUs (RTX 5080 / 5070 Ti / 4080 / 4070 Ti · desktop-safe N=15, k=48):
.\start_16gb_c1.ps1 -ModelDir .\models
# Headless 0-MiB 16 GB GPU (max speed N=12):
# .\start_16gb_c1.ps1 -ModelDir .\models -StreamLayers 12 -ReserveMb 2200

# 12 GB GPUs (RTX 5070 / 4070 / 3060 12G · desktop-safe N=32, k=48; pass -StreamLayers 30 if headless):
.\start_12gb_c1.ps1 -ModelDir .\models
```

### Step 4 — Verify `/health` & `/v1/chat/completions`

```powershell
curl.exe http://127.0.0.1:8765/health

curl.exe -s http://127.0.0.1:8765/v1/chat/completions `
  -H "Content-Type: application/json" `
  -d "{\"model\":\"sakpung-muse-glimmer-1.5-30b\",\"messages\":[{\"role\":\"user\",\"content\":\"Hello! Summarize HybNV4 in one sentence.\"}],\"max_tokens\":128,\"temperature\":0.35}"
```

To run the built-in `c=1` benchmark on your GPU:
```powershell
python .\bench_muse_http.py --url http://127.0.0.1:8765 --max-tokens 384
```

**OpenAI Client Setup (Open WebUI / Cherry Studio / SillyTavern):**
- **Base URL:** `http://127.0.0.1:8765/v1`
- **API Key:** any non-empty string (or set `SAKPUNG_API_KEY` env var to enforce Bearer auth)
- **Model ID:** `sakpung-muse-glimmer-1.5-30b`

### Troubleshooting FAQ (4-Line Quick Fixes)

1. **`cublas64_12.dll` not found:** Install CUDA `12.8` Runtime/Toolkit and ensure `C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.8\bin` is in `PATH`.
2. **`TokenizersBackend` or `jinja2` error:** Ensure `transformers>=5.0.0` and `jinja2>=3.1.0` are installed (`pip install -U -r requirements.txt`).
3. **VRAM tight on a 16 GB or 12 GB desktop GPU:** If heavy desktop apps use `>1.6 GiB` VRAM, raise `-StreamLayers` by 1–2 (e.g. `.\start_16gb_c1.ps1 -ModelDir .\models -StreamLayers 17`, verified `0 MiB` spike at `14.6 GiB` total including desktop apps).
4. **Port `8765` or `8095` already in use:** Pass `-Port 8766 -BackendPort 8096` to any `start_*.ps1` launcher.

---

## Certified Benchmarks (`c=1` Primary · Own Lossless W4A16 + BF16 KV Baseline)

> **Precision Policy:** All default measurements below run **100% lossless BF16 activations (`W4A16`)** and **100% lossless BF16 KV cache** over the identical `HybNV4` (NVFP4 + FP8) container. Every speed figure is measured against our own engine baselines only.

### 1. RTX 5090 (`32 GB` · `sm_120a` · `400.00 W` Fixed · `clean956`)

| Mode / Sampling | Concurrency | **Measured Gen (`tok/s`)** | Step (`ms`) | Verify / Draft (`ms`) | Acc / Step | Peak / Steady VRAM | Lossless BF16 KV | SHA-16 |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **`T=0.00` (Greedy)** | **`c=1`** | **`252.58`** | `13.87` | `12.30 / 1.43` | `3.71` | `29.74 / 29.72 GiB (+20M)` | **`902,080` VRAM** (`1M+` w/ 1.5G Host) | `e9eef3df3ce59e7c` |
| **`T=0.35` (`p=0.88, k=20`)** | **`c=1`** | **`226.52`** | `14.18` | `12.42 / 1.58` | `3.38` | `29.74 / 29.72 GiB (+20M)` | **`902,080` VRAM** (`1M+` w/ 1.5G Host) | `1ea6b3e444ad0ca3` |
| Multi-user Paged KV (`v0.1` cert) | `c=2` / `c=16` (`W4A16`) | `394.4` / `776.2` | `26.24` / `42.95` | — | `6.24` / `2.92` | `< 30.5 GiB` | `807K–902K` VRAM / `1M+` w/ Host | bit-exact |
| Multi-user `--auto-d2` (`c>=3`) | `c=16` (`D2` opt-in) | `1,051.5` | `31.53` | — | `2.90` | `< 30.5 GiB` | `807K–902K` VRAM / `1M+` w/ Host | `98.91%` top-1 |

### 2. RTX 4090 (`24 GB` · `sm_89` · Same `.sakp` Files)

Measured on stock RTX 4090 (`24 GB`, `v0.1` baseline — `0-bit` FP4 dequant drift vs `sm_120a`, `SHA16=d1ca5c937f805309`):

| Mode | Concurrency | **Measured Gen (`tok/s`)** | Step (`ms`) | Acc / Step | Notes |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **`W4A16 + DFlash-2` (`--max-slots 8`)** | **`c=1`** | **`196.1–196.4`** | `25.70` | `5.35` | `4.40×` over `--no-draft` (`44.6 tok/s`); `v0.3.0` `-1.87 GiB` compact expands VRAM KV to `~220K+` (`1M` w/ Host KV) |
| `W4A16 + DFlash-2` | `c=2` / `c=16` | `326.4` / `625.4` | `30.63` / `53.14` | `6.24` / `2.94` | 100% lossless W4A16 + BF16 KV |

### 3. Real RTX 5080 (16 GB) & 16 GB / 12 GB `c=1` Max-Speed DMA (`SAKPUNG_C1_MAXSPEED=1`, `k=48`)

![SAKPUNG Muse-Glimmer DMA Scaling](media/SAKPUNG-Muse-DMA.png)

> **PCIe Measurement Disclosure:** Real RTX 5080 desktop tests ran on a motherboard bifurcated to **PCIe 5.0 ×8 (`~21.2 GB/s` sustained H2D)** with `0.8–1.6 GiB` of live Windows desktop apps active (`137 W` load). Headless `N=12` / `N=30` tests ran on **PCIe 5.0 ×8 (`28.51 GB/s`)** under strict 16 GB / 12 GB VRAM caps. Because total step time is `92.8%–97.5%` PCIe wire-bound, single-GPU **PCIe 5.0 ×16 (`~50–55 GB/s`)** figures are shown separately as bandwidth-scaled estimates.

| Hardware & Profile | Peak / Steady VRAM | Lossless BF16 KV | **Measured (`PCIe 5.0 ×8`)** | Step (`ms`) / Notes | **Projected `PCIe 5.0 ×16`** | SHA-16 Parity |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Real RTX 5080 Desktop (`N=15, k=48`, default)** | **`15.16 / 15.16 GiB`** (`0M` spike, incl. desktop) | **`161,408` tok** (`8K` V + `153K` H) | **`21.69` (`T=0`) / `19.91` (`T=0.35`)** · **Code `34.30 tok/s`** | `~21.2 GB/s` ×8 · `137 W` | **`~54–58 tok/s`** | `53d551ac199b100f` |
| **Real RTX 5080 Desktop (`N=14, k=48`, KO 384)** | **`15.22 / 15.22 GiB`** (`0M` spike, incl. desktop) | **`161,408` tok** (`8K` V + `153K` H) | **`24.13 tok/s`** · **Tech prose `27.93 tok/s`** | `151.9 ms` (`ver 148.1 / drf 3.4`, `acc 3.82`) | **`~58–62 tok/s`** | bit-exact |
| **Real RTX 5080 Desktop (`N=17, k=48`, extra margin)** | **`14.61 / 14.61 GiB`** (`0M` spike, incl. desktop) | **`161,408` tok** (`8K` V + `153K` H) | **`19.95 tok/s`** (`T=0`) · **Code `31.08 tok/s`** | `2.47 GiB` free margin · `132 W` | **`~48–52 tok/s`** | `53d551ac199b100f` (**100% match vs N=15**) |
| **Headless 16 GB (`N=12, k=48`, `28.51 GB/s`)** | **`15.09 / 15.07 GiB`** (`+20M`) | **`161,408` tok** (`8K` V + `153K` H) | **`37.67` (`T=0`) / `32.35` (`T=0.35`)** | `101.76 ms` (`92.8%` wire eff) | **`~68–76 tok/s`** (`T=0.35 ~60–65`) | `54303ae54f821453` |
| **Headless 12 GB (`N=30, k=48`, `28.51 GB/s`)** | **`11.24 / 11.22 GiB`** (`+20M`) | **`80,704` tok** (`4K` V + `76K` H) | **`15.86 tok/s`** (`T=0`) | `241.99 ms` (`97.5%` wire eff) | **`~31–33 tok/s`** | `54303ae54f821453` (**100% match vs N=12**) |

---

## Architecture & Precision Details

![SAKPUNG Muse-Glimmer Architecture Detail](media/SAKPUNG-Muse-Detail.png)

- **HybNV4 (`16.87 GiB` single `.sakp`):** 12 sensitive layers (`L0–L3`, `L12–L15`, `L48–L51`) keep all 5 attention projections (`Q/Gate/K/V/O`) in FP8 E4M3; the remaining 40 layers keep `K/V` in FP8 E4M3 and `Q/Gate/O/MLP` in NVFP4 E2M1; embeddings & RMS norms remain verbatim BF16.
- **Zero-VRAM Streaming Vision:** `vision-vit-bf16.safetensors` (`809` verbatim BF16 tensors) streams read-only via host `mmap` with FP32 50-layer residual accumulation (`0.000 MiB` resident GPU VRAM).
- **Baked F70 Behavioral Tuning:** Persistence, multi-step tool calling, and web-search reliability are merged directly into `muse-glimmer-1.5-30b-hybnv4.sakp` (`11/12` behavioral eval: `4/4` grit, `4/4` web-search) with zero runtime LoRA overhead, and `dflash2-nvfp4-ko.sakp` is distilled 100% on-policy against this exact target.

---

## Honest Limitations

- **Direct `sm_86` (RTX 3090 / 3060 12 GB) & True `PCIe 5.0 ×16` Card Timings:** All 6 binaries (`sm_120a`, `sm_89`, `sm_86`) compiled cleanly with `0` errors / `0 bytes` register spill and `0`-error software E4M3 math audit (`0/256`, `0/65,536`, `0/256`), and real RTX 5080 (16 GB) hardware was verified live on a PCIe 5.0 ×8 desktop board (`21.7–24.1 tok/s` wall, `34.3 tok/s` Python code). Direct standalone RTX 3090 and full-width `PCIe 5.0 ×16` RTX 5080 / 5070 Ti wall-clock timings remain to be confirmed (community reports via `bench_muse_http.py` are welcome!).
- **`16 GB / 12 GB` DMA Mode is `c=1` Only:** `SAKPUNG_C1_MAXSPEED=1` intentionally drops multi-user (`c>1`) batching to reclaim `~330 MiB` and maximize single-request speed. Use `sakpung_muse_server.exe` (`clean956`) on `24 GB / 32 GB` GPUs for `c=1..16` concurrency.
- **Windows x64 Only:** Prebuilt binaries target Windows x64 + CUDA `12.8+`.

---

## License & Staged Release Scope

- **License:** Apache License, Version 2.0 (see [LICENSE](LICENSE), [NOTICE](NOTICE), and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)).
- **Source & Binary Release Scope:**
  - [`sakpung-muse-v0.1.0-source.zip`](https://github.com/sakpung-dev/sakpung-muse/releases/tag/v0.3.0) provides the clean-room Apache-2.0 core CUDA/C++ runtime, `.sakp` container packer, vision extractor, and OpenAI/ATEM HTTP bridge source.
  - `sakpung-muse-v0.3.0-win64-{sm120a,sm89,sm86}.zip` provide the staged acceleration prebuilt Windows x64 binaries (`clean956` + `dma956`), `v12` drafter lattice/shortlist tables, and one-click PowerShell launchers.
- **Checksums:** See [SHA256SUMS.txt](SHA256SUMS.txt) (release ZIPs) and [MODEL-SHA256SUMS.txt](MODEL-SHA256SUMS.txt) (Hugging Face weights).

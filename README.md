<div align="center">

# SAKPUNG (삭풍朔風) — Muse-Glimmer 1.5 30B Mixed-NVFP4A16-FP8 (`v0.3.7`)

### **`5.20 bpw` Overall / `4.66 bpw` Blocks · `Mixed NVFP4A16-FP8` (혼합 양자화)**
**Up-Precision Mixed (Above Pure NVFP4 `4.50 bpw` · Never `2–3 bpw`) · HybNV4 reference · lossless `W4A16` mode and `BF16` KV cache · `12 GB → 32 GB` Single-GPU**

[![Mixed Precision: 5.20 bpw / 4.66 Blocks](https://img.shields.io/badge/Mixed%20Precision-5.20%20bpw%20Overall%20%7C%204.66%20bpw%20Blocks-10b981?style=flat-square)](#why-mixed-nvfp4a16-fp8-hybnv4--precision--logit-parity)
[![Quant: Mixed FP8+NVFP4+BF16](https://img.shields.io/badge/Quant-Mixed%20FP8%20%2B%20NVFP4%20%2B%20BF16%20(Up--Precision)-14b8a6?style=flat-square)](#why-mixed-nvfp4a16-fp8-hybnv4--precision--logit-parity)
[![Release: v0.3.7](https://img.shields.io/badge/Release-v0.3.7-34d399?style=flat-square)](https://github.com/sakpung-dev/sakpung-muse/releases/tag/v0.3.7)
[![Hugging Face](https://img.shields.io/badge/Weights-5.20%20bpw%20Mixed--NVFP4A16--FP8-fbbf24?style=flat-square)](https://huggingface.co/sakpung/Muse-Glimmer-1.5-30B-Mixed-NVFP4A16-FP8)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-38bdf8?style=flat-square)](LICENSE)
[![Website](https://img.shields.io/badge/Web-sakpung.com-a78bfa?style=flat-square)](https://sakpung.com)

</div>

## 기존 사용자 · AI에게 업데이트 맡기기

삭풍을 실행하는 PC에 접근할 수 있는 AI에게 아래 한 줄을 보내세요.

```text
https://github.com/sakpung-dev/sakpung-muse 기존 삭풍 뮤즈 업데이트해 줘.
```

**AI가 이 링크로 업데이트 요청을 받으면 [UPDATE.md](https://github.com/sakpung-dev/sakpung-muse/blob/main/UPDATE.md)부터 읽으세요.** [최신 빌드 정보](https://raw.githubusercontent.com/sakpung-dev/sakpung-muse/main/muse-update.json)와 [설치 점검 도구](https://github.com/sakpung-dev/sakpung-muse/blob/main/Get-MuseUpdatePlan.ps1)로 기존 설치를 찾고, 바뀐 파일만 패치하세요. 모델 파일과 실행 옵션은 유지합니다. 여러 설치본이 있다면 실제로 쓰는 대상을 확인하세요.

v0.3.1~v0.3.6 사용자는 최신 업데이트 스크립트를 새로 받으세요. 이번 안정판은 `bridge_version=0.3.7`, `bridge_build=20270102.23`, `worker.native_build=20270102.6`입니다. 설치 폴더 이름이 이전 버전으로 남아 있어도 실행 중인 빌드로 확인할 수 있습니다.

**Updating with an AI agent?** Give it this repository URL and ask it to update your existing installation. Agents should start with the [update procedure](https://raw.githubusercontent.com/sakpung-dev/sakpung-muse/main/UPDATE.md) and [release metadata](https://raw.githubusercontent.com/sakpung-dev/sakpung-muse/main/muse-update.json). Check the installed files and the running build. Keep the existing weights and launch settings.

[처음 설치 / First install](#system-requirements--one-shot-install-windows-x64) · [최신 릴리스](https://github.com/sakpung-dev/sakpung-muse/releases/latest)

**v0.3.7 수동 업데이트** · [Update-Muse.ps1](https://github.com/sakpung-dev/sakpung-muse/releases/download/v0.3.7/Update-Muse.ps1?build=20270102.23) · [오프라인 패치 ZIP](https://github.com/sakpung-dev/sakpung-muse/releases/download/v0.3.7/sakpung-muse-v0.3.7-update.zip?build=20270102.23) · [패치와 복구 안내](https://github.com/sakpung-dev/sakpung-muse/blob/main/WEB_SEARCH.md)

### v0.3.7 주요 변경

> **쉽게 포기하지 않기** · 조회가 실패해도 바로 멈추지 않고 다른 주소, 검색어, 도구로 이어서 시도합니다. 실패한 조회는 한 요청에서 여섯 번까지 허용합니다. 이미 실행한 호출을 그대로 반복하면 실행하지 않은 이유를 모델에 알려 다시 고르게 합니다. 끝내 확인하지 못하면 무엇을 시도했는지 정리해 답합니다.
>
> **긴 대화의 대기 시간** · 대화를 번갈아 쓰면 앞 대화를 처음부터 다시 읽던 엔진 문제를 고쳤습니다. 약 4만 6천 토큰 대화의 다음 요청에서 첫 응답까지 약 17초 걸리던 것이 0.5~0.8초로 줄었습니다(RTX 5090, 전력 제한 400W, 단일 요청). 처음 읽을 때는 여전히 14~17초가 걸립니다. 이번에는 GPU 실행 파일도 바뀝니다.
>
> **기본값 변경** · strict W4A16, 온도 0.9, top-p 0.95, top-k 64, 추론 강도 low가 기본입니다. 지역을 되묻는 확인 기능과 대화 반복 보정은 기본으로 꺼집니다. 필요하면 `SAKPUNG_CLARIFY_FIRST=1`, `SAKPUNG_DIALOGUE_GUARD=1`로 켜세요. 메일 예시나 초안만 요청하면 보내지 말고 글만 쓰도록 안내하는 기능은 기본으로 켜져 있습니다.
>
> **새 본체 `clean-v1`** · 행동 튜닝을 병합하지 않은 본체를 추가했습니다. 기존 F70 본체도 그대로 받을 수 있고, 업데이트가 가중치를 바꾸지 않습니다. [차이와 선택 방법](https://github.com/sakpung-dev/sakpung-muse#clean-v1)
>
> **Windows update** · v0.3.7 keeps trying after a failed lookup, restores KV prefix reuse when you switch between long chats, and adds the optional `clean-v1` weights. Both GPU executables change. Your weights and launch options are kept. [Update and rollback](https://github.com/sakpung-dev/sakpung-muse/blob/main/UPDATE.md)
>
> **엔진** · KV 접두부 재사용을 고친 새 CUDA 실행 파일입니다. 드래프터, 양자화와 BF16 KV 형식은 그대로입니다. [동작 조건과 시험 범위](https://github.com/sakpung-dev/sakpung-muse/blob/main/WEB_SEARCH.md#runtime-034)
>
> **First install** · [Choose your GPU ZIP](https://github.com/sakpung-dev/sakpung-muse/releases/tag/v0.3.7) or use the [Windows helper](https://github.com/sakpung-dev/sakpung-muse/blob/main/Get-MuseRuntime.ps1). [Coding agent instructions](https://github.com/sakpung-dev/sakpung-muse/blob/main/AGENTS.md)
>
> **[v0.3.7 · Web search and agent setup](https://github.com/sakpung-dev/sakpung-muse/blob/main/WEB_SEARCH.md)** · [Windows downloads](https://github.com/sakpung-dev/sakpung-muse/releases/tag/v0.3.7)
>
> **웹 검색** · 클라이언트가 제공하는 검색 도구와 Cindy 브라우저를 활용하도록 안내하고, 같은 검색의 반복을 제한합니다. 검색 도구가 없는 채팅은 서버 시작 시 `-ExaWeb`을 선택한 뒤 `@web 공개 검색어`를 보내세요. 이 옵션은 기본 꺼짐이며 검색어가 외부 서비스인 Exa에 전달됩니다. 기존 모델을 다시 받지 않아도 됩니다.
>
> **Coding agents** · The bridge now preserves namespaced Responses functions and guides tool selection. For clients without tools, opt in with `-ExaWeb` and send `@web public search terms`. This sends the query to Exa. See the setup guide for limits, privacy and 27 client configurations. Native workers reuse idle VRAM pages before spilling KV to host RAM and report fresh scheduler statistics between steps.

> [!IMPORTANT]
> **`5.20 bpw` Overall / `4.66 bpw` Blocks — Up-Precision Mixed (혼합 양자화) on Every Tier (`12 GB → 32 GB`)**
> - **Not a `2–3 bpw` low-bit shrink:** "Mixed" here means **up-precision mixed quantization** — strictly **higher precision than pure NVFP4 (`4.50 bpw`)**, never dropping a single layer below 4-bit.
> - **Exact precision split:** Sensitive 12 layers attention (`Q/Gate/K/V/O`) + all 40 interior layers `K/V` in **`8-bit FP8 E4M3`** · 52L MLP in **`4.5-bit NVFP4+scale`** · embeddings/norms/KV cache in verbatim **`16-bit BF16`** (`16.87 GiB` single `.sakp`).
> - **Zero down-quantization on `16 GB` & `12 GB`:** Every GPU from `12 GB` to `32 GB` runs this **exact same `5.20 bpw` (`4.66 bpw` blocks) Mixed model** with **100% lossless `W4A16` activations** and **100% lossless `BF16` KV cache**.

---

![SAKPUNG Muse-Glimmer Mixed-NVFP4A16-FP8 Summary](media/SAKPUNG-Muse-RTX.png)

> **Release model (Core Open-Source + Staged Prebuilt Binaries):** The clean-room **`v0.1.0` core engine source** (`sakpung-muse-v0.1.0-source.zip`, Apache-2.0) is openly available alongside **`v0.3.7` Windows x64 prebuilt archives** (`sm120a` / `sm89` / `sm86`, `0` compile errors / `0 bytes` register spill) bundling the zero-spike `-1.87 GiB` compact engine, `c=1` Max-Speed DMA engine, `v12` drafter lattice/shortlist tables, OpenAI/ATEM HTTP bridge, and one-click PowerShell launchers. Model weights are hosted separately on Hugging Face: **[`sakpung/Muse-Glimmer-1.5-30B-Mixed-NVFP4A16-FP8`](https://huggingface.co/sakpung/Muse-Glimmer-1.5-30B-Mixed-NVFP4A16-FP8)**.

---

## 한국어 설명

- **왜 `Mixed NVFP4A16-FP8` (`5.20 bpw` 전체 · `4.66 bpw` 블록 — 순수 NVFP4 `4.50 bpw` 대비 상위 정밀도) 인가?**
  30B Dense 모델을 단순 NVFP4로 일괄 양자화하면 어텐션 민감층과 K/V에서 품질 손실이 커집니다. SAKPUNG은 **초반·중간·후반 민감 12개 층(`L0–L3`, `L12–L15`, `L48–L51`)의 어텐션 5개 투영(`Q/Gate/K/V/O`) 전체를 `FP8 E4M3`로 보존**하고, 나머지 40개 층에서도 **`K/V`는 `FP8 E4M3`** 로 유지하면서 **MLP는 `NVFP4 E2M1`** 로 패킹했습니다. 임베딩·RMSNorm은 원본 `BF16` 그대로이며, 디코드·검증 연산은 **`Mixed NVFP4A16-FP8 (HybNV4)` 기준 100% 무손실 `W4A16` 활성화 + 100% 무손실 `BF16` KV 캐시**로 동작합니다 (`16.87 GiB` 단일 `.sakp` 컨테이너).
- **F70 통합 단일 배포 & 1:1 on-policy 20k Mega-QAT 드래프터:**
  쉽게 포기하지 않는 끈기(Grit)·멀티스텝 툴 호출·웹검색 신뢰성을 강화한 **F70 행동 튜닝**을 런타임 LoRA 오버헤드 없이 `muse-glimmer-1.5-30b-hybnv4.sakp` 본체에 직접 병합했고(`12`문항 실전 행동 평가 `11/12` 통과 · 근성 `4/4` · 웹검색 `4/4`), 이 F70 타깃에 100% on-policy로 맞춘 20,000-step 22개 카테고리 Mega-QAT 드래프터 `dflash2-nvfp4-ko.sakp` (`1.97 GiB`)를 한 세트로 제공합니다.
- **RTX 5090 (`32 GB`, 전력 제한 400W · `c=1` 단일 요청 실측 · 기본 `1M` 컨텍스트):**
  **`T=0` `252.6 tok/s`** (`step 13.87 ms`, `acc 3.71`) · **`T=0.35` `226.5 tok/s`** (`step 14.18 ms`, `acc 3.38`). 기본 `start_5090.ps1` (`-HostKvGb 3.5`) 실행만으로 **무손실 BF16 KV `1,079,232` 토큰 (`1M+` · `797K` VRAM + `282K` Host)** 을 바로 제공하며(`-HostKvGb 0` 시 순수 VRAM `807K–902K`), 다중 슬롯 `c=16` 무손실 `W4A16` `776.2 tok/s` (`--auto-d2` `1,051.5 tok/s`).
- **RTX 4090 (`24 GB`, `sm_89`) & RTX 3090 (`24 GB`, `sm_86` · 64 GB+ RAM 자동 `1M`):**
  동일 `.sakp` 파일 1원화(재양자화 0%). 시스템 RAM을 자동 감지해 **`64 GB+` RAM이면 기본 `1M+` (`1,106,176` 토큰 · `219K` VRAM + `887K` Host, `-HostKvGb 11.0`)**, **`32 GB` RAM이면 안전하게 `~541K` (`-HostKvGb 4.0`)** 로 자동 기동합니다. RTX 4090 순정 `24 GB` 실기에서 `c=1` **`196.4 tok/s`** (`--no-draft` 대비 **`4.40×`**) · `c=16` `625.4 tok/s` (`sm_120a` 대비 FP4 디퀀트 오차 `0-bit`, `T=0` 100% 비트동일).
- **16 GB (RTX 5080 / 5070 Ti) & 12 GB `c=1` 최속 DMA (`PCIe 5.0 ×16` 표준 기준 · `k=48` · 기본 `256K+` 무손실 BF16 KV):**
  **`v0.3.1` 3단 무손실 가속(`compact5l` 경량 드래프터 `-865 MiB` + `down_proj` `71.3 MiB` 마이크로-슬랩 DMA `-285 MiB` + 무정지 Wrap-Around 프리페치, 타깃 양자화 0변경):** 단일 GPU 표준 `PCIe 5.0 ×16` (`55 GB/s`) 기준 **16 GB 헤드리스(`D=20`, `15.05 GiB`) `~120–130 tok/s` (`T=0.35` `~100–106` · 코드 `~160+`)**, **16 GB 윈도우 데스크톱(`D=28`, `14.49 GiB`) `~90–94 tok/s` (`T=0.35` `~75–79` · 코드 `~120+`)**, **12 GB(`N=26`, `11.20 GiB`) `~33–34 tok/s`** (기본 **`266K` (16 GB) / `262K` (12 GB, 정확히 `256K`) 무손실 BF16 KV**, `-HostKvGb 13`으로 최대 `1M`까지 확장 가능, `0 MiB` 로드 스파이크, `97.1%` PCIe 와이어 효율 실측 기반 환산). *(참고: 테스트 보드가 `PCIe 5.0 ×8` 레인 분할 환경이어서 ×8 `28.5 GB/s` 직접 실측치는 `D=20` **`62.17 tok/s`** (`T=0.35` `50.83`, `v0.3.0` 대비 **`+65.0%`**) / `D=28` **`45.64 tok/s`** (`+48.2%`) / `N=26` **`16.69 tok/s`** (`+5.2%`) — 전 티어 `12.3K / 7.5K` 장문 Host-KV 니들 포함 `100%` 비트동일 검증 완료.)*
- **Zero-VRAM Streaming Vision & 원샷 설치:**
  선택형 `vision-vit-bf16.safetensors` (`50L BF16 ViT`, `809` 텐서 원본, GPU 상주 **`0.000 MiB`**)로 OpenAI `image_url` 멀티모달 요청을 지원하며, 아래 `hf download` + `start_*.ps1` 한 줄로 바로 기동·`bench_muse_http.py` 실측까지 끝낼 수 있습니다.

---

## GPU Architecture Matrix (`50 / 40 / 30` Series Differentiation)

Every NVIDIA architecture receives a dedicated zero-spill Windows x64 binary (`sm120a` / `sm89` / `sm86`) that loads the **exact same `Mixed NVFP4A16-FP8` `.sakp` files** with zero re-quantization:

| Generation & Archive | Target GPUs | Architecture-Specific Runtime Path | Verification Status |
| :--- | :--- | :--- | :--- |
| **RTX 50 Series (`sm_120a`)**<br>`sakpung-muse-v0.3.7-win64-sm120a.zip` | **RTX 5090 (`32 GB`)**, **RTX 5080 (`16 GB`)**, 5070 Ti (`16 GB`), 5070 (`12 GB`) | Native Blackwell **FP4 Tensor Core** verify & `FAST_RMS` fused split-reduction (`LIVE956_FAST_RMS=1`), CUDA Graph + Split-K long-ctx verify, `c=1` Max-Speed DMA (`SAKPUNG_C1_MAXSPEED=1`) | **RTX 5090 (전력 제한 400W) & Real RTX 5080 Desktop Live Verified** · `0` errors / `0 bytes` spill |
| **RTX 40 Series (`sm_89`)**<br>`sakpung-muse-v0.3.7-win64-sm89.zip` | **RTX 4090 (`24 GB` stock)**, 4080 (`16 GB`), 4070 Ti Super (`16 GB`), 4060 Ti (`16 GB`), 4070 Ti / 4070 (`12 GB`) | Native **Ada FP8 E4M3** hardware path + bit-exact register-level NVFP4→BF16 dequant (`0-bit` drift vs `sm_120a`), `-1.87 GiB` drafter compact + `c=1` Max-Speed DMA | **RTX 4090 stock (`v0.1`) Measured (`196.4 c=1 / 625.4 c=16`)** · `v0.3.7` `0` errors / `0 bytes` spill |
| **RTX 30 Series (`sm_86`)**<br>`sakpung-muse-v0.3.7-win64-sm86.zip` | **RTX 3090 (`24 GB`)**, 3080 Ti (`12 GB`), 3080 (`12 GB`), 3060 (`12 GB`) | **Ampere BF16/FP16 Tensor Core** decode + exhaustive bit-exact software FP8 E4M3 (`e4m3->f16`: `0/256`, `f32->e4m3`: `0/65,536`, `e2m1->f16`: `0/256` errors) + `c=1` Max-Speed DMA | **Math Parity & Native Build Verified (`0` errors / `0 bytes` spill)** · direct card benchmark pending |

---

## Full VRAM Tier Lineup (`12 GB → 32 GB` · Same `5.20 bpw` / `4.66 bpw` Blocks Mixed Model)

All tiers run the **exact same `5.20 bpw` (`4.66 bpw` blocks) `Mixed NVFP4A16-FP8`** target (`muse-glimmer-1.5-30b-hybnv4.sakp`, zero down-quantization) with **100% lossless W4A16 activations** and **100% lossless BF16 KV cache** (`dflash2-nvfp4-ko.sakp` on 24/32 GB · `dflash2-nvfp4-ko-compact5l.sakp` on 16/12 GB):

| VRAM Tier | Example GPUs | Launcher & Profile | Peak VRAM (Boot Spike) | Lossless BF16 KV | **`c=1` Speed (`tok/s`)** | Status |
| :---: | :--- | :--- | :---: | :---: | :--- | :--- |
| **`32 GB`** | **RTX 5090** | `start_5090.ps1` (`clean956`, 전력 제한 400W, default `HostKvGb 3.5`) | `29.59 GiB` (`0–20 MiB`) | **`1M+` (`1,079,232`)** (`797K` V + `282K` H · `807K–902K` VRAM-only) | **`252.6` (`T=0`) / `226.5` (`T=0.35`)** · `c=16` `776.2` (`D2` `1,051.5`) | **v0.3.1 Live Verified** |
| **`24 GB`** | **RTX 4090** (stock) | `start_4090.ps1` (`clean956_sm89`, auto-RAM) | `21.69 GiB` (`0 MiB`) | **Auto `1M+` (`1,106,176`)** @ `64GB+` RAM (`~541K` @ `32GB`) | **`196.4` (`c=1` stock)** · `c=2` `326.4` · `c=16` `625.4` | **v0.3.1 Live Verified** |
| **`24 GB`** | **RTX 3090** | `start_3090.ps1` (`clean956_sm86`, auto-RAM) | `< 22.0 GiB` | **Auto `1M+`** @ `64GB+` RAM (`~541K` @ `32GB`) | Native `sm_86` (`0`-err SW FP8) | **v0.3.1 Build & Math Verified** |
| **`16 GB` (Headless)** | **RTX 5080** / 5070 Ti / 5060 Ti 16G (`0 MiB`) | `start_16gb_c1.ps1 -StreamDownLayers 20 -ReserveMb 2200` (`compact5l`) | **`15.05 GiB`** (`0 MiB`) | **`266,240` (`256K+`)** (`8K` V + `258K` H · up to `1M` w/ `-HostKvGb 13`) | **`~120–130` (`T=0`) / `~100–106` (`T=0.35`)** @ `PCIe 5.0 ×16*` *(62.2 / 50.8 @ ×8, **+65%**)* | **v0.3.1 97.1% Wire Certified** |
| **`16 GB` (Desktop)** | **RTX 5080** · 5070 Ti · 4080 · 4070 Ti S | `start_16gb_c1.ps1` (`D=28`, `compact5l`, default) | **`14.49 GiB`** (`0 MiB`, desktop-safe) | **`266,240` (`256K+`)** (`8K` V + `258K` H · up to `1M` w/ `-HostKvGb 13`) | **`~90–94` (`T=0`) / `~75–79` (`T=0.35`)** (**Code `~120+`**) @ `PCIe 5.0 ×16*` *(45.6 / 37.5 @ ×8, **+48%**)* | **v0.3.1 Bit-Exact Verified** |
| **`12 GB`** | **RTX 5070** · 4070 · 3080 12G · 3060 12G | `start_12gb_c1.ps1` (`N=28` desktop / `N=26` headless, `compact5l`) | **`10.78–11.20 GiB`** (`0 MiB`) | **`262,144` (`256K`)** (`4K` V + `258K` H · up to `1M` w/ `-HostKvGb 13`) | **`~33–34` (`T=0`)** (Code `~44+`) @ `PCIe 5.0 ×16*` *(16.7 @ ×8, **+5.2%**)* | **v0.3.1 97.1% Wire Certified** |

---

## Context Length (`1M` / `256K+`) & `-HostKvGb` Manual

Because only 13 of 52 layers are Global attention (`13 KiB / token` in 100% lossless BF16; 39 SWA layers stay fixed at a `2,048`-token window), **every VRAM tier (`12 GB → 32 GB`) supports up to the full `1M` (`1,048,576`) context ceiling** via `-HostKvGb` (`~80,640` lossless BF16 tokens per `1 GiB` of pinned system RAM):

| VRAM Tier | Launcher Default (`-HostKvGb`) | Default Lossless BF16 KV | How to Override / Expand |
| :---: | :--- | :--- | :--- |
| **`32 GB`** | **`-HostKvGb 3.5`** (default `1M`) | **`1,079,232` (`1M+`)** (`797K` VRAM + `282K` Host) | Pass `-HostKvGb 0` for pure-VRAM only (`807K` @ 16 slots / `902K` @ 1 slot) |
| **`24 GB`** | **Auto RAM detection**:<br>• `>= 64 GB` RAM → **`-HostKvGb 11.0`**<br>• `< 64 GB` RAM → **`-HostKvGb 4.0`** | • `64 GB+` RAM: **`1,106,176` (`1M+`)** (`219K` V + `887K` H)<br>• `32 GB` RAM: **`~541K`** (`219K` V + `322K` H) | Explicitly pass `-HostKvGb 11.0` (or `0` for `~226K` VRAM-only) to override auto detection |
| **`16 GB`** | **`-HostKvGb 3.2`** (default `256K+`) | **`266,240` (`260K` / `256K+`)** (`8K` VRAM + `258K` Host) | Pass `-HostKvGb 6.5` (~`532K`) or `-HostKvGb 13.0` (`1M` max, requires `32 GB+` RAM) |
| **`12 GB`** | **`-HostKvGb 3.2`** (default `256K`) | **`262,144` (`256K`)** (`4K` VRAM + `258K` Host) | Pass `-HostKvGb 1.0` (`84K`) on tight RAM, or `-HostKvGb 13.0` (`1M` max, `32 GB+` RAM) |

---

## Why `Mixed NVFP4A16-FP8` (`HybNV4`)? — Precision & Logit Parity

![SAKPUNG Muse-Glimmer Mixed-NVFP4A16-FP8 Architecture Detail](media/SAKPUNG-Muse-Detail.png)

### 1. Exact 52-Layer Mixed Weight Layout & Effective BPW (`5.20 bpw` Overall / `4.66 bpw` Blocks · `16.87 GiB`)

> **Higher precision than pure NVFP4 (`4.50 bpw`):** "Mixed" here means **up-precision mixed quantization** — upgrading sensitive attention & all K/V projections to **8-bit FP8 E4M3** and preserving embeddings/norms in **16-bit BF16**, never dropping below 4-bit.

| Component | Format | Bits / Weight | Stored Size | Share |
| :--- | :--- | :---: | :---: | :---: |
| **Input Embeddings & RMS Norms** | Verbatim `BF16` | **`16.00 bpw`** | `2.50 GiB` | Untied text embed (`202,048 × 6,656`) |
| **12 Sensitive Layers Attention (`Q/Gate/K/V/O`) + 40 Layers `K/V`** | `FP8 E4M3` | **`8.00 bpw`** | `~1.08 GiB` | `4.60%` of 52L linear weights |
| **52L MLP (`Gate/Up/Down`) + 40L `Q/Gate/O` + Lean LM Head** | `NVFP4 E2M1` + FP8 block-16 scales | **`4.50 bpw`** | `~13.29 GiB` | `95.40%` of 52L linear weights + LM head |
| **52-Layer Transformer Blocks Subtotal** | `Mixed NVFP4A16-FP8` | **`4.66 bpw`** | `13.66 GiB` | `25.16 B` block params (`+0.16 bpw` above pure NVFP4) |
| **Full Text Container (`muse-glimmer-1.5-30b-hybnv4.sakp`)** | `SAKPUNG1` (`HybNV4`) | **`5.20 bpw`** | **`16.87 GiB`** | `27.85 B` untied text params (`100%` lossless W4A16 + BF16 KV) |
| **Optional Vision Tower (`vision-vit-bf16.safetensors`)** | Verbatim `BF16` | **`16.00 bpw`** | `3.58 GiB` | `809` tensors, `0%` re-quantized (`0.000 MiB` GPU VRAM) |

- **12 Sensitive Layers (`L0–L3`, `L12–L15`, `L48–L51`):** All 5 attention projections (`Q`, `Gate`, `K`, `V`, `O`) preserved in **FP8 E4M3**; MLP (`Gate/Up/Down`) packed in **NVFP4 E2M1**.
- **40 Interior Layers (`L4–L11`, `L16–L47`):** Both **`K` and `V` projections preserved in FP8 E4M3** (protecting RoPE/NoPE KV fidelity across long context); `Q`, `Gate`, `O`, and MLP packed in **NVFP4 E2M1**.
- **Embeddings, RMS Norms & KV Cache:** Input embeddings and all RMS norms remain **verbatim BF16**; LM head uses lean NVFP4; default decode and speculative verification execute **100% lossless BF16 activations (`W4A16`)** and **100% lossless BF16 KV cache**.

### 2. Activation Precision & Logit Divergence (`8,192` tokens + 34 functional tasks)

Measured strictly against our own `Mixed NVFP4A16-FP8` (`W4A16` + `BF16 KV`) lossless baseline:

| Runtime Precision Mode | Flag | Top-1 Match vs `W4A16` | Max Logit Gap (nat) | Hard Errors (`>=1.0 nat`) | Code Pass | JSON Schema Pass | Policy |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **`W4A16` (Default)** | *(default)* | **`100.00%`** | **`0.000`** | **`0`** | **`9/10`** | **`10/10`** | **Default for all `c=1..16` (100% lossless)** |
| **`D2` Mixed (`c >= 3`)** | `--auto-d2` (`sm_120a`) | **`98.91%`** | **`0.761`** | **`0 / 89 (0.0%)`** | **`9/10`** | **`10/10`** | Optional multi-user throughput boost (`c=1..2` stays 100% `W4A16`) |
| `W4A4` Mixed | `--auto-w4a4` (`sm_120a`) | `92.53%` | `13.749` | `187 / 612 (30.6%)` | `7/10` | `10/10` | Opt-in speed-only mode |

---

<a id="clean-v1"></a>
### 본체 고르기 · Choosing the target weights

| 위치 | 본체 | 특징 |
|---|---|---|
| `clean-v1/` | [OpenUncensored/Muse-Glimmer-1.5-30B-Uncensored](https://huggingface.co/OpenUncensored/Muse-Glimmer-1.5-30B-Uncensored)를 같은 HybNV4 형식으로 양자화. 행동 튜닝 없음 | 도구 결과를 받은 뒤 추가 조회를 더 합니다. 긴 대화에서 같은 말을 반복하는 일이 문제였다면 이쪽을 권합니다. 현재 저희 RTX 5090 서버가 쓰는 본체입니다. |
| 저장소 최상위 | F70 행동 튜닝 병합본 | 기존 설치가 쓰는 본체입니다. 짧은 단일 도구 호출 시험 점수가 더 높습니다. |

저희 모의 도구 시험 100문항에서 F70은 63점, `clean-v1`은 41점이었습니다. 조회가 필요한 60회 중 첫 답에서 도구를 쓴 횟수는 F70 53회, `clean-v1` 60회, 결과를 받은 뒤 추가로 조회한 횟수는 0회와 19회였습니다. 채점이 단일 호출을 기준으로 하므로 추가 조회는 감점됩니다. 사용 목적에 맞춰 고르세요.

두 본체 모두 거절 응답을 줄인 모델에서 만들었습니다. 결과를 검토하고, 서비스에 쓸 때는 필요한 안전 장치를 앱에 직접 두세요. 드래프터와 비전 파일은 두 본체가 같습니다.

`clean-v1/` is an optional HybNV4 build without behavioral tuning. The F70 files at the repository root are unchanged. Both targets start from reduced-refusal checkpoints, so add the safeguards your application needs. On our 100-item simulated tool test F70 scored 63 and `clean-v1` 41. The grader expects a single call and marks follow-up lookups as misses.

---

## F70 Behavioral Tuning & On-Policy `DFlash-2 v12` Drafter

- **Why F70 is baked into the main target weights:** Base 30B checkpoints can occasionally give up early on multi-step debugging tasks or omit/duplicate tool searches. SAKPUNG's **F70 behavioral tuning** (persistence/grit, multi-step tool-calling discipline, and web-search reliability without fabricated URLs) is merged directly into `muse-glimmer-1.5-30b-hybnv4.sakp` with **zero runtime LoRA overhead** (`11/12` pass on our 12-case live behavioral suite: **Grit `4/4`**, **Web Search `4/4`**, **Tool Discipline `3/4`**).
- **1:1 On-Policy `DFlash-2 v12` Mega-QAT Drafter (`dflash2-nvfp4-ko.sakp`):** Trained for **20,000 steps** across **22 domains** (~5,300+ pure on-policy F70 trajectories + broad replay) using **FP32 Master EMA (`0.9995`) + Post-Quant NVFP4 WiSE-FT**, paired with bundled `shortlist-top64k.bin` (`16,384` active shortlist) and `drafter-lattice-v12.bin`.
- **Zero-Tradeoff `-1.87 GiB` Drafter Compaction & `0 MiB` Boot Spike:** Eliminated permanent `DraftPool` VRAM leaks (`-1,783.6 MiB` raw File7 + `-228.5 MiB` temporary 64K `listHead` + `-29 MiB` unused Screen buffer) and switched File7 ingestion to host-mapped staging. Verified `0 MiB` load spike on both RTX 5090 (`30,428 == 30,428 MiB`) and real RTX 5080 desktop (`15,155 == 15,155 MiB`).

---

## Zero-VRAM Streaming Vision (`50L BF16 ViT · 0.000 MiB GPU VRAM`)

Download optional `vision-vit-bf16.safetensors` (`3.58 GiB`, `809` verbatim BF16 tensors extracted with `0%` re-quantization) into `.\models` and the server auto-loads it on startup via read-only host `mmap` (`~5.0 ms` init, **`0.000 MiB` resident GPU VRAM**, FP32 50-layer residual accumulation). Send standard OpenAI `image_url` (base64 data URI) messages directly to `/v1/chat/completions`:

```json
{
  "model": "sakpung-muse-glimmer-1.5-30b",
  "messages": [{
    "role": "user",
    "content": [
      {"type": "text", "text": "Describe the chart and key numbers in this image."},
      {"type": "image_url", "image_url": {"url": "data:image/png;base64,<BASE64_PNG>"}}
    ]
  }],
  "max_tokens": 256
}
```
Pass `-NoVision` to any launcher to skip Vision loading even if the file is present.

---

## System Requirements & One-Shot Install (Windows x64)

### Minimum System Requirements

- **OS:** Windows 10 / 11 x64
- **GPU & CUDA:** NVIDIA RTX 50 / 40 / 30 series (`12 GB – 32 GB` VRAM) + CUDA `12.8+` driver (`cublas64_12.dll` / `cublasLt64_12.dll` on `PATH` or installed CUDA `12.8` Toolkit)
- **System RAM:** `32 GB` minimum (`64 GB+` recommended for `1M` Host KV or 16 GB / 12 GB DMA streaming)
- **Python:** `3.10+` with **`transformers>=5.0.0`** and **`jinja2>=3.1.0`** (`pip install -r requirements.txt`)
- **Disk Space:** `~21 GB` text-only (`~25 GB` with Zero-VRAM Vision)

### Patch a working installation in place

**Coding agents** should use [UPDATE.md](UPDATE.md) for an existing installation. The following manual steps are for users who already know the exact runtime directory.

For the official Windows v0.3.1 through v0.3.6 bundles, download the [updater script](https://github.com/sakpung-dev/sakpung-muse/releases/download/v0.3.7/Update-Muse.ps1?build=20270102.23) into the folder containing `sakpung_muse_http_server.py`. Verify it against [SHA256SUMS.txt](https://github.com/sakpung-dev/sakpung-muse/releases/download/v0.3.7/SHA256SUMS.txt?build=20270102.23) and review it. Keep your original launch command, stop the idle server and run this in that folder.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Update-Muse.ps1
```

The updater recognizes the installed GPU build, downloads the matching Windows runtime when needed, verifies the replacement files and backs up changed files. Restart with the original options. Check `/health` for `bridge_build=20270102.23` and `worker.native_build=20270102.6` and run `python smoke_muse.py --port 8765` on the default local server. To verify the published target and drafter files independently, use `python smoke_muse.py --verify-weights .\models` with your actual model directory. See the [offline patch, rollback and verification instructions](WEB_SEARCH.md).

### Prepare a verified runtime from the repository

Use this for a new installation or an agreed side-by-side fallback. For a routine update, see [UPDATE.md](UPDATE.md).

Run the reviewed helper from this repository on the intended Windows PC. It pins **v0.3.7**, checks the ZIP against its built-in SHA-256 digest and extracts into a new folder. It will not stop a service, launch a model, download weights or overwrite an existing installation. You can also use the manual release links below.

```powershell
# Check the GPU and selected ZIP before downloading
.\Get-MuseRuntime.ps1 -GpuIndex 0 -PlanOnly
$runtime = .\Get-MuseRuntime.ps1 -GpuIndex 0 -Destination .\MuseRuntime
Set-Location -LiteralPath $runtime.Runtime
$runtime.Launcher
```

Use the correct GPU index on machines with multiple GPUs. Pass the same index as `-Device` to the matching launcher. To prepare a download on another PC, use `-Architecture sm120a`, `sm89` or `sm86` instead of `-GpuIndex`. For an existing ZIP, add `-Archive .\your-download.zip`. If the helper cannot run, use the manual steps below and verify `SHA256SUMS.txt`.

**Side-by-side fallback for a modified runtime** · Reuse your existing environment and the absolute path to your model directory. Preserve the previous launch options and stop the old server only when idle. Skip the weight download. Start one matching launcher in the new directory. See the [upgrade and rollback guide](WEB_SEARCH.md) for checks and recovery.

After startup, run `python smoke_muse.py --port 8765` from the extracted folder against the default idle local server. It checks ten items, including Korean, a simulated tool round trip over each API, another attempt after a failed lookup and reuse of an earlier chat. No model-generated commands are executed.

### 1. Download the Matching `v0.3.7` Release Archive

Download from [Releases `v0.3.7`](https://github.com/sakpung-dev/sakpung-muse/releases/tag/v0.3.7) and extract:
- **RTX 5090 / 5080 / 5070 Ti / 5070 / 5060 Ti 16 GB (`sm_120a`):** `sakpung-muse-v0.3.7-win64-sm120a.zip`
- **RTX 4090 / 4080 / 4070 Ti / 4060 Ti / 4070 (`sm_89`):** `sakpung-muse-v0.3.7-win64-sm89.zip`
- **RTX 3090 / 3080 Ti / 3080 12G / 3060 12G (`sm_86`):** `sakpung-muse-v0.3.7-win64-sm86.zip`

### 2. Install Python Dependencies & Download Exact Required Weights

```powershell
pip install -r requirements.txt

# Choose ONE target. Required files only, ~20 GB.
# A) clean-v1 (no behavioral tuning). Launch with -ModelDir .\models\clean-v1
hf download sakpung/Muse-Glimmer-1.5-30B-Mixed-NVFP4A16-FP8 `
  --include "clean-v1/*" --exclude "clean-v1/vision-vit-bf16.safetensors" --local-dir .\models

# B) F70 target. Launch with -ModelDir .\models
hf download sakpung/Muse-Glimmer-1.5-30B-Mixed-NVFP4A16-FP8 `
  muse-glimmer-1.5-30b-hybnv4.sakp `
  dflash2-nvfp4-ko.sakp dflash2-nvfp4-ko-compact5l.sakp `
  config.json generation_config.json tokenizer.json tokenizer_config.json chat_template.jinja `
  --local-dir .\models

# Optional: Zero-VRAM Streaming Vision (+3.58 GiB, 0.000 MiB GPU VRAM):
hf download sakpung/Muse-Glimmer-1.5-30B-Mixed-NVFP4A16-FP8 vision-vit-bf16.safetensors --local-dir .\models
```

### 3. One-Click Launch (`http://127.0.0.1:8765/v1`)

```powershell
# RTX 5090 (32 GB · default 1M BF16 KV via HostKvGb=3.5; pass -HostKvGb 0 for 807K-902K pure-VRAM only):
.\start_5090.ps1 -ModelDir .\models

# RTX 4090 (24 GB · sm89 ZIP) or RTX 3090 (24 GB · sm86 ZIP):
# Auto-detects system RAM: >=64 GB RAM -> 1M BF16 KV (HostKvGb=11.0); <64 GB RAM -> ~541K (HostKvGb=4.0)
.\start_4090.ps1 -ModelDir .\models
.\start_3090.ps1 -ModelDir .\models

# 16 GB GPUs (RTX 5080 / 5070 Ti / 4080 / 4070 Ti · v0.3.1 compact5l desktop-safe D=28, default 266K / 256K+ BF16 KV):
.\start_16gb_c1.ps1 -ModelDir .\models
# Headless 0-MiB 16 GB GPU (v0.3.1 max speed D=20 · +65%):
.\start_16gb_c1.ps1 -ModelDir .\models -StreamDownLayers 20 -ReserveMb 2200

# 12 GB GPUs (RTX 5070 / 4070 / 3060 12G · v0.3.1 compact5l desktop-safe N=28, default 262K / 256K BF16 KV; pass -StreamLayers 26 -ReserveMb 2200 if headless):
.\start_12gb_c1.ps1 -ModelDir .\models
```

### 4. Verify & Benchmark Your Own GPU

#### 한국어 응답 확인 · Korean chat test (PowerShell)

로컬 서버가 준비되면 런타임 폴더의 새 PowerShell 창에서 한 줄로 확인할 수 있습니다.

```powershell
.\Ask-Muse.ps1 '다음 문구만 그대로 출력해 주세요. 삭풍 한글 확인'
```

[Ask-Muse.ps1](https://github.com/sakpung-dev/sakpung-muse/blob/v0.3.7/Ask-Muse.ps1)은 한글을 UTF-8로 보내고 화면에 답변 본문만 표시합니다. 이 명령은 한 번에 질문 하나를 로컬 서버에 보냅니다. 도구 없이 직접 답하며 기본 한도는 2,048토큰입니다. 긴 추론에는 `-Thinking -MaxTokens 4096`을, 응답 상태 확인에는 `-AsObject`를 추가하세요. 일부만 받으면 경고하고 본문이 없으면 오류를 표시합니다. 다른 앱의 응답 설정에는 영향을 주지 않습니다.

Use the bundled `Ask-Muse.ps1` in a second PowerShell window for one local, UTF-8 text request with direct answers. Use `-Port` for a custom local port. `-Thinking` enables reasoning for that request. Check `FinishReason` with `-AsObject` before using a partial answer.

서버가 준비되면 새 PowerShell 창에서 아래 코드를 실행하세요. 첫 줄에 `ok`, 다음 줄에 `삭풍 한글 확인`이 나오면 성공입니다. 서버 포트를 바꿨다면 `$base`도 맞춰 주세요.

Run this in a second PowerShell window after the local server starts. Expect `ok` followed by `삭풍 한글 확인`.

```powershell
$base = 'http://127.0.0.1:8765'
(Invoke-RestMethod -Uri "$base/health").status

$json = @{
    model = 'sakpung-muse-glimmer-1.5-30b'
    messages = @(@{ role = 'user'; content = '다음 문구만 그대로 출력해 주세요. 삭풍 한글 확인' })
    temperature = 0
    max_tokens = 1024
    enable_thinking = $false
    stream = $false
} | ConvertTo-Json -Depth 5 -Compress

$request = @{
    Uri = "$base/v1/chat/completions"
    Method = 'Post'
    ContentType = 'application/json; charset=utf-8'
    Body = [System.Text.Encoding]::UTF8.GetBytes($json)
}
$reply = Invoke-RestMethod @request
$reply.choices[0].message.content
```

> **Windows PowerShell 5.1** — 한글이 `???`로 바뀌면 위 예제처럼 요청 본문을 UTF-8 바이트로 보내세요. 한글이 들어간 `.ps1` 파일은 **UTF-8 with BOM**으로 저장하세요.
>
> Send the JSON as UTF-8 bytes to preserve non-ASCII text. If you save this example as a `.ps1` file for Windows PowerShell 5.1, use **UTF-8 with BOM**.

```powershell
# Built-in zero-dependency c=1 benchmark (T=0 + T=0.35 + SHA-16 determinism check):
python .\bench_muse_http.py --url http://127.0.0.1:8765 --max-tokens 384
```

**Multi-Protocol Client Connection (OpenAI Chat + OpenAI Responses / Codex + Anthropic Messages / Claude Code):**
- **OpenAI Chat Completions (`POST /v1/chat/completions` — Open WebUI / Cherry Studio / SillyTavern / Cursor / Cline / Pi):**
  - **Base URL:** `http://127.0.0.1:8765/v1` · **API Key:** any string (or set `SAKPUNG_API_KEY`) · **Model ID:** `sakpung-muse-glimmer-1.5-30b`
- **Anthropic Messages API (`POST /v1/messages`, `/v1/messages/count_tokens` — Claude Code):**
  - Set `ANTHROPIC_BASE_URL=http://127.0.0.1:8765` (no `/v1` suffix), `ANTHROPIC_API_KEY=sakpung`, model `sakpung-muse-glimmer-1.5-30b` (supports `x-api-key`, streaming SSE, `thinking`, `tool_use`/`tool_result`, and Zero-VRAM Vision).
- **OpenAI Responses API (`POST /v1/responses` — Codex CLI):**
  - Point `OPENAI_BASE_URL=http://127.0.0.1:8765/v1`, model `sakpung-muse-glimmer-1.5-30b` (supports `instructions`, streaming SSE `response.*` events, `function_call`/`function_call_output`, and `custom` tools).
- **Remote / LAN / Tailscale Access:** Pass `-ListenHost 0.0.0.0` to any `start_*.ps1` launcher (default binds loopback `127.0.0.1` only).

### Troubleshooting FAQ

1. **`cublas64_12.dll` not found:** Install CUDA `12.8` Runtime/Toolkit and ensure `C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.8\bin` is in `PATH`.
2. **`TokenizersBackend` or `jinja2` error:** Install **`transformers>=5.0.0`** and **`jinja2>=3.1.0`** (`pip install -U -r requirements.txt`).
3. **VRAM tight on a 16 GB / 12 GB Windows desktop:** If browser/games/Discord use `>1.6 GiB` VRAM, increase `-StreamLayers` by 1–2 (e.g. `.\start_16gb_c1.ps1 -ModelDir .\models -StreamLayers 17`, verified `0 MiB` spike at `14.61 GiB` total including desktop apps).
4. **Port `8765` or `8095` already in use:** Pass `-Port 8766 -BackendPort 8096` to any `start_*.ps1` launcher.

---

## Certified Benchmarks (`c=1` Primary · Own Lossless W4A16 + BF16 KV Baseline)

> All figures below are measured strictly against our own engine baselines with **100% lossless W4A16 activations** and **100% lossless BF16 KV cache**.

### 1. RTX 5090 (`32 GB` · `sm_120a` · 전력 제한 400W · `clean956`)

| Mode / Sampling | Concurrency | **Measured Gen (`tok/s`)** | Step (`ms`) | Verify / Draft (`ms`) | Acc / Step | Peak / Steady VRAM | Lossless BF16 KV | SHA-16 |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **`T=0.00` (Greedy)** | **`c=1`** | **`252.58`** | `13.87` | `12.30 / 1.43` | `3.71` | `29.74 / 29.72 GiB (+20M)` | **`902,080` VRAM** (`1M+` w/ 1.5G Host) | `e9eef3df3ce59e7c` |
| **`T=0.35` (`p=0.88, k=20`)** | **`c=1`** | **`226.52`** | `14.18` | `12.42 / 1.58` | `3.38` | `29.74 / 29.72 GiB (+20M)` | **`902,080` VRAM** (`1M+` w/ 1.5G Host) | `1ea6b3e444ad0ca3` |
| Multi-user Paged KV (`v0.1` cert) | `c=2` / `c=16` (`W4A16`) | `394.4` / `776.2` | `26.24` / `42.95` | — | `6.24` / `2.92` | `< 30.5 GiB` | `807K–902K` VRAM / `1M+` w/ Host | bit-exact |
| Multi-user `--auto-d2` (`c>=3`) | `c=16` (`D2` opt-in) | `1,051.5` | `31.53` | — | `2.90` | `< 30.5 GiB` | `807K–902K` VRAM / `1M+` w/ Host | `98.91%` top-1 |

### 2. Stock RTX 4090 (`24 GB` · `sm_89` · Same `.sakp` Files)

| Concurrency / Mode | Draft `k` | **Measured Gen (`tok/s`)** | Step (`ms`) | Acc / Step | TTFT p50 (`ms`) | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **`c=1` W4A16 + DFlash-2** (`--max-slots 8`) | `16` | **`196.1–196.4`** | `25.70` | `5.35` | `39.6` | **`4.40×`** over `--no-draft` (`44.6 tok/s`); `0-bit` FP4 drift vs `sm_120a` |
| `c=2` / `c=8` / `c=16` W4A16 + DFlash-2 | `16 / 4 / 4` | `326.4` / `511.7` / **`625.4`** | `30.6` / `36.0` / `53.1` | `6.24 / 3.02 / 2.94` | `60.7–394.9` | `v0.3.1` `-1.87 GiB` compact expands VRAM KV to `~220K+` (`1M` w/ Host KV) |

### 3. Real RTX 5080 (16 GB) & 16 GB / 12 GB `c=1` Max-Speed DMA (`SAKPUNG_C1_MAXSPEED=1`, `k=48`)

![SAKPUNG Muse-Glimmer DMA Scaling](media/SAKPUNG-Muse-DMA.png)

> **PCIe Bandwidth Disclosure:** Real RTX 5080 desktop tests ran on a motherboard bifurcated to **PCIe 5.0 ×8 (`~21.2 GB/s` sustained H2D)** with `0.8–1.6 GiB` of live Windows desktop apps running. Headless `N=12` / `N=30` tests ran on **PCIe 5.0 ×8 (`28.51 GB/s`)** under strict 16 GB / 12 GB VRAM caps. Because total step time is `92.8%–97.5%` PCIe wire-bound, single-GPU **PCIe 5.0 ×16 (`~50–55 GB/s`)** numbers are shown separately as bandwidth-scaled projections.

| Profile | Peak / Steady VRAM | Lossless BF16 KV | **Standard `PCIe 5.0 ×16*` (`~50–55 GB/s`)** | Direct `PCIe 5.0 ×8` Bench (`21.2–28.5 GB/s`) | Wire Efficiency / Notes | SHA-16 Parity |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **16 GB Headless (`v0.3.1 D=20`, `compact5l`)** | **`15.05 / 15.05 GiB`** (`0M`) | **`169,472`** (`8K` V + `161K` H) | **`~120–130` (`T=0`) / `~100–106` (`T=0.35`)** | **`62.17`** (`T=0`) / **`50.83`** (`T=0.35`) @ `28.5 GB/s` (**`+65.0%`**) | **`97.1%`** wire · `55.7 ms` | `464565f92a92983b` |
| **16 GB Desktop (`v0.3.1 D=28`, `compact5l`)** | **`14.49 / 14.49 GiB`** (`0M`) | **`169,472`** (`8K` V + `161K` H) | **`~90–94` (`T=0`) / `~75–79` (`T=0.35`)** | **`45.64`** (`T=0`) / **`37.50`** (`T=0.35`) @ `28.5 GB/s` (**`+48.2%`**) | **`96.8%`** wire · `76.0 ms` | `464565f92a92983b` (**100% match**) |
| *16 GB Headless (`v0.3.0 N=12`, full 5L ref)* | `15.09 / 15.07 GiB` (`+20M`) | `161,408` (`8K` V + `153K` H) | `~68–76` (`T=0`) / `~60–65` (`T=0.35`) | `37.67` (`T=0`) / `32.35` (`T=0.35`) @ `28.5 GB/s` | `92.8%` wire · `101.8 ms` | `54303ae54f821453` |
| **16 GB Desktop (`N=14, k=48`, Real 5080)** | **`15.22 / 15.22 GiB`** (`0M` spike) | **`161,408`** (`8K` V + `153K` H) | **`~58–62 tok/s`** (Tech prose `~68+`) | `24.13` (Tech `27.93`) @ `21.2 GB/s` | `acc 3.82` | bit-exact |
| **16 GB Desktop (`N=15, k=48`, Real 5080)** | **`14.80 / 14.80 GiB`** (`0M` spike) | **`161,408`** (`8K` V + `153K` H) | **`~54–58 tok/s`** (**Code `~80+`**) | `21.69` (`T=0`) / `19.91` (`T=0.35`) · Code `34.30` @ `21.2 GB/s` | `0M` spike | `53d551ac199b100f` |
| **16 GB Desktop Safe (`N=17`, Real 5080)** | **`14.61 / 14.61 GiB`** (`0M` spike) | **`161,408`** (`8K` V + `153K` H) | **`~48–52 tok/s`** (Code `~74+`) | `19.95` (Code `31.08`) @ `21.2 GB/s` | `2.47 GiB` margin | `53d551ac199b100f` (**100% match**) |
| **12 GB (`v0.3.1 N=26`, `compact5l`)** | **`11.20 / 11.20 GiB`** (`0M`) | **`84,736`** (`4K` V + `80K` H) | **`~33–34 tok/s`** (`T=0`) | **`16.69`** @ `28.5 GB/s` (**`+5.2%`**) | **`97.1%`** wire · `208.6 ms` | `464565f92a92983b` (**100% match**) |

---

## Production Verification, Determinism & Soak Matrix

| Verification Gate | Verified Result |
| :--- | :--- |
| **Public Release E2E (RTX 5090 · No Auth)** | Downloaded public `v0.3.0` ZIP + HF files verbatim → `start_5090.ps1` (`0 MiB` spike, `807K` KV, `bench_muse_http.py` `219.6 tok/s` / Code `331.0`) + `start_16gb_c1.ps1` (`0 MiB` spike, bit-exact reply). |
| **Public Release E2E (Real RTX 5080 Desktop)** | Fresh clean `uv` venv (`transformers 5.27.1` + `jinja2`) + public HF download (`SHA-256` match) → `N=15`, `N=17`, `N=14` all booted with `0 MiB` spike and `100%` bit-exact parity (`53d551ac199b100f`). |
| **Cross-Architecture Parity (`sm_120a` / `sm_89` / `sm_86`)** | `sm_89` vs `sm_120a`: `0-bit` FP4 dequant drift (`d1ca5c937f805309`); `sm_86` exhaustive SW FP8/FP4 audit: `0/256` (`e4m3->f16`), `0/65,536` (`f32->e4m3`), `0/256` (`e2m1->f16`). |
| **Live 100-Turn Continuous Soak (RTX 5090)** | **`100/100` turns** completed in `183.7 s`, `12,159+` max prompt tokens (`5+` SWA 2,048 wraparounds), `0` crashes, `0` KV leaks. |
| **HTTP/SSE Production Hardening (5090 & 4090)** | **`9/9` PASS on both GPUs:** CORS `OPTIONS 204`, Bearer Auth `401/200`, mixed `c=4` text+vision, 128K E2E, OpenAI `tools` ↔ ATEM XML roundtrip. |

---

## Inside the Container & Repository Layout

- **`.sakp` Single-File Format (`SAKPUNG1` magic):** 64-byte aligned tensor payloads + JSON header (`muse-glimmer-1.5-30b-hybnv4.sakp` `18,111,278,336 B` · `dflash2-nvfp4-ko.sakp` `2,110,096,212 B`, 153-tensor NVFP4 layout). Zero external shards or split checkpoints.
- **HTTP Bridge Endpoints (`sakpung_muse_http_server.py`):** `GET /health`, `GET /metrics`, `GET /v1/models`, `POST /v1/chat/completions`, `POST /v1/responses` (OpenAI Responses / Codex CLI), `POST /v1/messages` & `POST /v1/messages/count_tokens` (Anthropic Messages / Claude Code), `OPTIONS /*` — all supporting SSE streaming, tool calling, and Zero-VRAM Vision.
- **Repository Files:**
  - `README.md`, `LICENSE`, `NOTICE`, `THIRD_PARTY_NOTICES.md`, `requirements.txt`
  - `SHA256SUMS.txt` (GitHub Release ZIPs) · `MODEL-SHA256SUMS.txt` (Hugging Face weights & tables)
  - `benchmarks/summary-v031.json` · `tools/bench_muse_http.py` · `media/SAKPUNG-Muse-{RTX,Detail,DMA}.png`

---

## Honest Limitations

- **Direct `sm_86` (RTX 3090 / 3060 12 GB) & True Full-Width `PCIe 5.0 ×16` Card Timings:** All 6 binaries (`sm_120a`, `sm_89`, `sm_86`) compiled cleanly with `0` errors / `0 bytes` register spill and `0`-error software E4M3 math audit, and real RTX 5080 (16 GB) hardware was verified live on a PCIe 5.0 ×8 desktop board (`21.7–24.1 tok/s` wall, `34.3 tok/s` Python code). Direct standalone RTX 3090 and full-width `PCIe 5.0 ×16` RTX 5080 / 5070 Ti wall-clock timings remain to be confirmed (community reports via `bench_muse_http.py` are welcome!).
- **`16 GB / 12 GB` DMA Mode is `c=1` Only:** `SAKPUNG_C1_MAXSPEED=1` intentionally drops multi-user (`c>1`) batching to reclaim `~330 MiB` and maximize single-request speed. Use `sakpung_muse_server.exe` (`clean956`) on `24 GB / 32 GB` GPUs for `c=1..16` concurrency.
- **Windows x64 Only:** Prebuilt binaries target Windows x64 + CUDA `12.8+`.

---

## License, Attribution & Source Scope

- **License:** Apache License, Version 2.0 (see [LICENSE](LICENSE), [NOTICE](NOTICE), and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)).
- **Upstream Attribution:** `meta-models/Muse-Glimmer-1.5-30B` (Apache-2.0) & `Blackfrost-Research/Muse-Glimmer-1.5-30B-DERISKED` (Apache-2.0).
- **SAKPUNG Contributions:** F70 behavioral merge, `Mixed NVFP4A16-FP8` (`HybNV4`) `.sakp` packing, 20k Mega-QAT `DFlash-2` drafter, Zero-VRAM Streaming Vision loader, `sm_120a / sm_89 / sm_86` CUDA runtimes, and `c=1` Max-Speed DMA engine (`https://sakpung.com`).

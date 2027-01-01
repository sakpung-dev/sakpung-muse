# SAKPUNG Muse · installation and upgrade guide for coding agents

## 설치·업데이트를 요청받은 경우

이 저장소의 Windows 런타임은 **[GitHub Releases](https://github.com/sakpung-dev/sakpung-muse/releases/latest)** 에 있습니다. 저장소를 복제하는 것만으로는 실행 파일이 설치되지 않습니다. 모델 파일은 [Hugging Face](https://huggingface.co/sakpung/Muse-Glimmer-1.5-30B-Mixed-NVFP4A16-FP8)에서 받습니다. 기존 사용자는 모델을 다시 받지 않아도 됩니다.

1. 먼저 **실제로 Muse를 실행할 Windows PC**를 확인하세요. 대화 앱, 코딩 도구와 GPU 서버가 다른 컴퓨터일 수 있습니다. 대상이 불명확하면 어느 PC인지 물어보세요. 다른 프로젝트, 임시 실험 폴더, Q4 브리지를 수정하지 마세요.
2. 업데이트라면 설정된 주소의 `/health`에서 모델과 버전을 확인하고 실제 시작 명령, 포트, 모델 폴더와 옵션을 기록하세요. 구버전에서는 `bridge_version`이 없을 수 있습니다. 폴더 이름만으로 버전을 판단하지 마세요.
   - 기존 공식 v0.3.1부터 v0.3.4까지 또는 v0.3.5 초기 빌드(`20270101.8`)라면 [Update-Muse.ps1](https://github.com/sakpung-dev/sakpung-muse/releases/download/v0.3.5/Update-Muse.ps1?build=20270101.9)을 새로 받아 같은 빌드의 릴리스 체크섬으로 검증하고 실제 폴더에 `-InstallDir`와 `-PlanOnly`를 사용하세요. 유휴 확인과 재기동 준비 후 서버를 정상 종료하고 `-PlanOnly`만 빼서 적용하세요. 기존 명령으로 재시작하고 `/health`에서 `bridge_build=20270101.9`와 기본값 `dialogue_guard=true`를 확인하세요. 필요한 경우 서버를 중지하고 `-Rollback`으로 복구하세요. 다른 파일을 덮어쓰거나 가중치를 다시 받지 마세요. 의심스러운 경우 `python smoke_muse.py --verify-weights <실제 모델 폴더>`로 F70 병합본과 드래프터 해시를 점검하세요. 자세한 절차는 [WEB_SEARCH.md](WEB_SEARCH.md)에 있습니다.
3. 사용자가 버전을 지정했다면 그 릴리스를 사용하세요. 지정하지 않았다면 최신 안정 릴리스를 확인하세요. **v0.3.5**는 저장소 루트에서 `.\Get-MuseRuntime.ps1 -GpuIndex 0 -PlanOnly`로 파일을 미리 확인할 수 있습니다. 실제 GPU 번호로 바꾸세요. `-PlanOnly`를 빼면 SHA-256 확인 후 새 폴더에 풉니다. 이 단계는 서버를 중단하거나 새로 시작하지 않습니다.
4. 새 폴더 설치를 끝내려면 [README](README.md)의 해당 GPU 런처로 새 폴더에서 실행하세요. 기존 설치는 이전 `-ModelDir` 절대 경로, 드래프터, 포트, KV, 인증과 실행 옵션을 보존하세요. 새 설치만 필요한 가중치를 받습니다. 실행 중인 작업이 있거나 체크섬이 틀리면 전환을 중단하세요. 현재 대화가 이 서버를 사용 중이라면 서버를 내리기 전에 독립적인 재시작·검증 수단을 확보하세요.
5. `/health` 결과, 한글 응답, 허용된 도구의 요청·결과 한 쌍을 검증하세요. 파일을 내려받은 시점과 실행 중인 버전이 바뀐 시점을 구분해서 보고하세요. 이전 버전으로 돌아갈 수 있도록 원래 설치를 보존하세요.

## Windows operator checklist

- Confirm the intended host first. Use its configured address. The local default is `http://127.0.0.1:8765`. The server file is `sakpung_muse_http_server.py`. A source checkout, the client workspace and the installed runtime may all be different.
- Check [latest stable](https://github.com/sakpung-dev/sakpung-muse/releases/latest) unless the user pinned a version. Choose the release's **Windows** archive. RTX 50 uses `sm120a`, RTX 40 uses `sm89`, RTX 30 uses `sm86`. Confirm VRAM and launcher in the README. Verify the ZIP against that release's `SHA256SUMS.txt`. The helper in this revision pins v0.3.5.
- Check the bridge build, even on an existing v0.3.5 server. Download and verify the latest Update-Muse.ps1 for a supported existing runtime. Confirm the intended Windows folder and idle service, preview with -PlanOnly, stop it, apply, restart and verify the active build. Use -Rollback when needed. For a fresh installation or a modified bridge, install side by side. Preserve the previous launcher configuration, weights, permissions and model path. Never run two copies on the same GPU. Do not silently enable a network listener or external search service. Keep a rollback path and switch only when the service is idle.
- A successful v0.3.5 activation returns `status=ok`, `model=sakpung-muse-glimmer-1.5-30b`, `bridge_version=0.3.5`, `bridge_build=20270101.9`, `worker.native_build=20270101.5`, `worker.health_fresh=true` and, by default, `dialogue_guard=true`, `tool_loop_guard=true` and `clarify_first=true`. Verify a Korean UTF-8 request and a real, permitted tool round trip. If a check fails, report the exact step and recover the previous installation when appropriate.
- When a lookup repeats with identical output, use the existing evidence. Check the host or switch to a different information source. Respect cancellation and approval decisions. For search capabilities and limits see [WEB_SEARCH.md](WEB_SEARCH.md).

Check that the two builds match after restart. Missing counters, a pending health probe or a degraded status cannot establish that the server is idle. Keep existing startup options, model files and any custom launchers.

For a one-shot local text check in Windows PowerShell, run `.\Ask-Muse.ps1 "한글로 인사해 줘" -AsObject` from the runtime folder. Confirm that `Content` is nonempty and `StoppedNormally` is true. Keep the client’s chosen reasoning and token limits. The helper only sends one text request. Test client tools separately.

## Checking clarification and tools

- On an idle default loopback server, run `python smoke_muse.py --port 8765` in the active runtime folder. Expect `SMOKE 10 / 10`. Set the actual port. The script uses simulated tools and does not execute generated commands.
- Confirm that an underspecified weather request asks for a city before searching. A supplied city should lead to an authorized weather, search or browser lookup if available. Respect opt-outs and permission denials. Do not guess a city from a machine, account or IP address.
- If a host only offers a terminal, explain that live search needs a client tool. Never enable an external search provider, change execution policy or send location data as a side effect of installation.

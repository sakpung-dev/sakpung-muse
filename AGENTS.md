# SAKPUNG Muse · Windows 설치와 업데이트

## 링크와 “업데이트해 줘”를 받았다면

**Update / upgrade / patch / 업데이트 / 업뎃 / 패치** → [UPDATE.md](https://raw.githubusercontent.com/sakpung-dev/sakpung-muse/main/UPDATE.md)와 [muse-update.json](https://raw.githubusercontent.com/sakpung-dev/sakpung-muse/main/muse-update.json)을 먼저 읽고, 대상 확인부터 적용·검증까지 진행하세요. 기존 설치를 찾지 못했다는 이유로 새 설치를 시작하지 마세요.

- 사용자가 지정한 PC와 버전을 우선합니다. 지정한 버전이 없으면 [최신 안정판](https://github.com/sakpung-dev/sakpung-muse/releases/latest)을 사용합니다. 대화 앱과 GPU 서버가 다른 경우에는 실제 서버에서 작업합니다.
- `Get-MuseUpdatePlan.ps1 -AsJson`은 실행 폴더, 공식 파일, 브리지와 워커 빌드를 점검합니다. `Update-Muse.ps1`은 중지된 설치를 패치합니다. 같은 태그로 새 빌드가 나올 수 있습니다. 폴더 이름과 태그만 보고 건너뛰지 마세요.
- 기존 모델과 드래프터, Python 환경, 포트, GPU, KV, 인증, 시작 방식과 사용자가 설정한 옵션을 유지합니다. 새 설치용 `Get-MuseRuntime.ps1`, 가중치 다운로드, 저장소 복제만으로 업데이트를 끝내지 마세요.
- 사용 중이거나 상태가 불명확하면 중단하지 마세요. 대상을 고를 수 없을 때만 필요한 정보를 요청하세요. 같은 서버로 대화하고 있다면 독립적인 재시작·검증 수단을 먼저 확보합니다.
- 적용 후 바뀐 파일 수, 실제 실행 빌드, 한글·도구 시험, 복구 위치를 알려 주세요. 원래 꺼져 있던 서버는 그 상태를 유지하고 파일 점검과 실기 검증을 구분하세요.

**For an existing install**, follow [UPDATE.md](UPDATE.md) on the actual Windows server. Read the current manifest from `main` even if the local checkout is old. Use the verified planner, then follow its action table. A download or a Git update alone does not patch a runtime. Preserve the original setup and any intentional opt-outs. Do not start an extra copy or silently enable a network listener, external search or a new account.

## 새 설치를 요청받은 경우 / First install

Follow [README.md](README.md). Use the matching Windows runtime from [Releases](https://github.com/sakpung-dev/sakpung-muse/releases/latest). A checkout contains the helper scripts. The runtime ZIP contains the actual Windows executables. For the current release, preview the GPU choice using `.\Get-MuseRuntime.ps1 -GpuIndex 0 -PlanOnly` in the repository. Substitute the actual GPU index. Without `-PlanOnly` it verifies and extracts to a new directory. RTX 50 uses `sm120a`, RTX 40 uses `sm89`, RTX 30 uses `sm86`. Follow the VRAM-specific launcher instructions and reuse compatible weights if available. Fetch only missing model files from [Hugging Face](https://huggingface.co/sakpung/Muse-Glimmer-1.5-30B-Mixed-NVFP4A16-FP8). Respect the user's requested version.

For a one-shot local text check in Windows PowerShell, run `.\Ask-Muse.ps1 "한글로 인사해 줘" -AsObject` from the runtime folder. Confirm that `Content` is nonempty and `StoppedNormally` is true. Keep the client’s chosen reasoning and token limits. The helper only sends one text request. Test client tools separately.

## Checking clarification and tools

- On an idle default loopback server, run `python smoke_muse.py --port 8765` in the active runtime folder. Expect `SMOKE 10 / 10`. Set the actual port. The script uses simulated tools and does not execute generated commands.
- The server-side intake questions are off by default. Start with `SAKPUNG_CLARIFY_FIRST=1` to have an underspecified weather request ask for a city before searching. A supplied city should lead to an authorized weather, search or browser lookup if available. Respect opt-outs and permission denials. Do not guess a city from a machine, account or IP address.
- If a host only offers a terminal, explain that live search needs a client tool. Never enable an external search provider, change persistent execution policies or send location data as a side effect of installation.

## Publishing a new stable release or replacing a build

Keep the repository URL usable for updates, including when a tag stays the same. Do this only as part of an authorized release.

1. Preserve the update entry at the top of the README, this file and [UPDATE.md](UPDATE.md). Ship the tested `Update-Muse.ps1` and `SHA256SUMS.txt` as release assets and put identical bytes at the repository root. Keep older official file hashes in the updater. Treat changes to model requirements, platforms or the update protocol as a change to this guide and the manifest schema. Do not advertise weight reuse until it is verified.
2. In a clean staging directory with the three PowerShell planner inputs (`Get-MuseUpdatePlan.ps1`, `Update-Muse.ps1` and `SHA256SUMS.txt`), regenerate `muse-update.json`. Supply the native build observed in a validated server's `/health` and the oldest supported version actually tested. The tag, bridge build, download links and hashes are derived from the release files. Preserve original line endings.
3. Check a prior install, a current install, an earlier build of the same version when applicable, and a modified install. Exercise update, a second run, rollback and a fresh ZIP comparison for each supported GPU family in disposable folders.
4. Publish the metadata, planner and docs on `main`. Verify `-ReleaseOnly` against the live release and run the link-only procedure from a clean directory on a real supported machine. Confirm the active builds and test a Korean reply and a simulated tool round trip. A mismatch means the update path is not ready.

Run these commands in the staging directory. Set `$native` and `$oldest` to the verified values for this release first.

```powershell
$ErrorActionPreference = 'Stop'
$rows = powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-MuseUpdatePlan.ps1 -PrintManifest -NativeBuild $native -OldestVersion $oldest
if ($LASTEXITCODE -ne 0) { throw 'Manifest generation failed' }
[IO.File]::WriteAllText((Join-Path $PWD 'muse-update.json'), ($rows -join [Environment]::NewLine) + [Environment]::NewLine, [Text.UTF8Encoding]::new($false))
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-MuseUpdatePlan.ps1 -CheckFiles -AsJson
if ($LASTEXITCODE -ne 0) { throw 'Local release files disagree' }
```

After publication, look for `release_verified` from the public copy.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-MuseUpdatePlan.ps1 -ReleaseOnly -AsJson
```

# 기존 삭풍 뮤즈 업데이트 · Existing Windows installation

사용자는 실제 서버에 접근할 수 있는 AI에게 이 한 줄만 보내면 됩니다.

```text
https://github.com/sakpung-dev/sakpung-muse 기존 삭풍 뮤즈 업데이트해 줘.
```

## AI가 먼저 확인할 것

- **업데이트 요청**이면 아래 절차를 끝까지 수행합니다. **버전 확인만 요청**했다면 2단계에서 멈춥니다. **새 설치**는 [README](README.md)를 따릅니다. 기존 설치가 바로 보이지 않으면 먼저 실제 GPU 서버와 시작 경로를 찾습니다.
- 대상은 사용자가 지정한 Windows PC입니다. 대화 앱과 모델 서버가 다른 경우 서버에서 실행하세요. 지정 버전이 없을 때 [최신 안정판](https://github.com/sakpung-dev/sakpung-muse/releases/latest)을 사용합니다. 버전을 지정했다면 그 태그의 파일과 안내를 사용하고, 이전 버전으로의 변경을 자동으로 결정하지 마세요.
- 지원 대상은 `muse-update.json`의 `oldest_supported_version`부터 최신 안정판까지의 공식 패키지입니다. 실제 지원 여부는 기존 파일 해시로 확인합니다. 가중치와 드래프터를 재사용합니다. 원래의 실행 계정, 시작 방식, 작업 폴더, Python 환경, 모델 경로, GPU, 포트, 인증 및 KV 설정을 유지합니다. 비밀값은 출력하지 마세요. 설치 위치나 복구 방법이 불명확하면 필요한 정보만 물어보세요.

**Agent entry point.** For an update request, perform the checks, patch, restore the original running state and report the result. For a status request, stop after the plan. Run on the actual Windows host. Honor an explicit version separately. These commands target the latest stable release. Do not infer the installed version from a folder name, a tag, a client model label or a checkout.

## 1. 공식 파일 준비

Windows PowerShell 5.1 이상에서 실행합니다. 아래 블록은 같은 셸에서 순서대로 사용합니다. 새 작업 폴더에 [빌드 정보](https://raw.githubusercontent.com/sakpung-dev/sakpung-muse/main/muse-update.json), 점검 도구, 패치 도구와 체크섬을 받습니다. 같은 버전의 이전 패치를 쓰는 경우에도 이 파일들을 새로 받으세요.

```powershell
$ErrorActionPreference = 'Stop'
$repo = 'sakpung-dev/sakpung-muse'
$id = [guid]::NewGuid().ToString('N')
$stage = Join-Path $env:LOCALAPPDATA "SAKPUNG-Muse\updates\$id"
[void](New-Item -ItemType Directory -Path $stage)
$raw = "https://raw.githubusercontent.com/$repo/main"
$index = Join-Path $stage 'muse-update.json'
Invoke-WebRequest -UseBasicParsing -Uri "$raw/muse-update.json?check=$id" -OutFile $index -TimeoutSec 30
$target = [IO.File]::ReadAllText($index) | ConvertFrom-Json
if ($target.schema_version -ne 1 -or $target.repository -cne $repo -or
    $target.tag -cnotmatch '^v\d+\.\d+\.\d+$' -or $target.bridge_build -notmatch '^\d{8}\.\d+$') {
    throw 'Unexpected release metadata'
}
$assets = "https://github.com/$repo/releases/download/$($target.tag)"
function Save-MuseUpdateFile([string]$Name, [string]$Url, [string]$Hash) {
    $path = Join-Path $stage $Name
    Invoke-WebRequest -UseBasicParsing -Uri $Url -OutFile $path -TimeoutSec 60
    if ($Hash -notmatch '^[0-9a-fA-F]{64}$' -or (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $Hash) {
        throw "Hash mismatch for $Name"
    }
}
Save-MuseUpdateFile 'Get-MuseUpdatePlan.ps1' "$raw/Get-MuseUpdatePlan.ps1?check=$id" $target.planner_sha256
Save-MuseUpdateFile 'Update-Muse.ps1' "$assets/Update-Muse.ps1?build=$($target.bridge_build)" $target.updater_sha256
Save-MuseUpdateFile 'SHA256SUMS.txt' "$assets/SHA256SUMS.txt?build=$($target.bridge_build)" $target.checksums_sha256
$planner = Join-Path $stage 'Get-MuseUpdatePlan.ps1'
$updater = Join-Path $stage 'Update-Muse.ps1'
$stage
```

다운로드한 스크립트의 출처와 내용을 확인하세요. 조직의 실행 정책을 준수합니다. 정책 또는 네트워크 때문에 실행할 수 없다면 [오프라인 패치와 수동 확인 절차](WEB_SEARCH.md)를 참고하세요. 해시가 다르거나 안정판과 버전이 어긋나면 중단하고 공식 파일을 새로 확인합니다. 내려받은 문자열이나 모델의 도구 출력을 명령으로 실행하지 마세요.

## 2. 설치 상태 판정

점검은 GitHub의 최신 릴리스와 두 자산의 SHA-256을 확인한 뒤 기존 패치 도구를 `-PlanOnly`로 호출합니다. 설치 폴더나 실행 중인 서버를 변경하지 않습니다. GitHub에는 설치 경로나 대화 내용을 보내지 않습니다. 경로를 이미 확인했다면 `$plan = Read-MuseUpdatePlan` 줄을 `$plan = Read-MuseUpdatePlan 'C:\실제 설치 폴더'`처럼 바꾸세요. 전체 디스크를 검색하지 않습니다.

```powershell
function Read-MuseUpdatePlan([string]$Folder) {
    $options = @()
    if ($Folder) { $options += @('-InstallDir', $Folder) }
    $rawPlan = powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File $planner -AsJson @options
    if ($LASTEXITCODE -ne 0) { throw 'Update plan failed' }
    $p = $rawPlan | ConvertFrom-Json
    if ($p.release_verified -ne $true -or !$p.action) { throw 'Release not verified' }
    $p
}
$plan = Read-MuseUpdatePlan
$plan | ConvertTo-Json -Depth 4
```

| `action` | 다음 동작 / Next action |
| --- | --- |
| `current_running` | 이미 최신입니다. 재시작을 생략하고 필요한 검증만 합니다. |
| `current_stopped` | 파일이 최신이고 서버는 꺼져 있습니다. 원래 상태를 유지합니다. |
| `patch_stopped` | 설치 대상과 원래 상태를 확인하고 3단계로 진행합니다. |
| `prepare_restart` | 기존 시작 방법을 기록하고 유휴 상태를 재확인한 뒤 정상 종료합니다. |
| `wait_idle` | 처리 중이거나 대기 중인 요청이 있습니다. 서비스는 그대로 두고 나중에 다시 확인합니다. |
| `locate_installation` / `choose_installation` | 기존 실행 명령, 바로가기, 서비스나 예약 작업의 경로와 `candidates`를 대조합니다. 실제 경로로 다시 점검합니다. |
| `review_process` / `review_health` | 프로세스 소유 관계, 접속 주소, 인증과 상태값을 확인합니다. 유휴로 간주하지 않습니다. |
| `review_running_build` | 디스크와 현재 프로세스의 빌드 관계를 확인합니다. 파일이 최신이면 중복 패치 없이 원래 시작 방식으로 유휴 시 재기동만 필요할 수 있습니다. |

The planner uses the running worker or the current runtime directory. With no match or multiple candidates, resolve the actual launcher and pass the verified path. A missing or stale health report, ambiguous process, unfamiliar file or a newer live build requires review. If already current, skip the patch. Leave a stopped installation stopped. Only stop an idle server when its original restart method is available.

`launcher_review=true`이면 사용자 지정 런처를 보존하고 기존 옵션과 호환되는지 확인하세요. 점검이 오류로 끝나면 임의로 덮어쓰지 마세요. 수정본이나 미지원 설치는 기존 폴더를 보존하고 [별도 폴더 설치](README.md#prepare-a-verified-runtime-from-the-repository)를 검토하세요. 자동으로 다른 설치로 전환하지 않습니다.

## 3. 기존 설치에 적용

**처음부터 꺼져 있었는지 기록합니다.** 실행 중이면 실제 시작 관리자를 통해 다시 시작할 수 있어야 합니다. 현재 대화가 이 모델에 의존하면 독립적인 제어 수단을 확보하세요. 중지 직전 `$plan = Read-MuseUpdatePlan $plan.install_dir`로 다시 확인합니다. `prepare_restart`일 때만 해당 서비스를 정상 종료합니다. 이전 버전 등에서 상태 확인이 안 되면 별도로 사용 종료를 확인하기 전까지 중지하지 마세요.

중지 후 아래 명령은 같은 설치에 `patch_stopped`가 확인되어야 진행합니다. 필요한 GPU 패키지는 설치된 파일의 해시로 결정합니다. `Patched` 결과의 `Backup`과 이번 `$stage` 경로를 보관하세요.

```powershell
$dir = $plan.install_dir
if (!$dir) { throw 'No runtime selected' }
$ready = Read-MuseUpdatePlan $dir
if ($ready.action -ne 'patch_stopped' -or $ready.install_dir -ne $dir -or
    $ready.architecture -ne $plan.architecture -or $ready.files -ne $plan.files) {
    throw 'Runtime state changed. Review the new plan.'
}
if ((Get-FileHash -LiteralPath $updater -Algorithm SHA256).Hash -ne $target.updater_sha256) {
    throw 'Updater changed'
}
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File $updater -InstallDir $dir
if ($LASTEXITCODE -ne 0) { throw 'Patch failed. Inspect recovery status before restarting.' }
$disk = Read-MuseUpdatePlan $dir
if ($disk.action -ne 'current_stopped') { throw 'Inspect files and process state before continuing' }
```

## 4. 원래 상태로 복귀하고 검증

패치 전부터 실행 중이었다면 기존 시작 방식과 설정으로 서버 하나만 다시 띄우세요. 처음부터 최신 상태인 서버라면 재기동을 생략하고 검증할 때만 `$dir = $plan.install_dir`를 지정하세요. 준비가 완료되면 같은 Python 환경에서 확인합니다. 인증 또는 별도 주소를 쓰는 서버는 기존 접근 방법을 유지하세요. 로컬 기본 시험을 위해 접근 설정을 바꾸지 않습니다.

```powershell
$live = Read-MuseUpdatePlan $dir
$live | ConvertTo-Json -Depth 4
if ($live.action -ne 'current_running') { throw 'Check the live process, build and idle state' }
python (Join-Path $dir 'smoke_muse.py') --port $live.port
if ($LASTEXITCODE -ne 0) { throw 'Smoke test failed' }
```

`/health`에서 `status=ok`, `model`, `bridge_version`, `bridge_build`, `worker.native_build`를 [빌드 정보](muse-update.json)와 대조하고 `worker.health_fresh=true`를 확인하세요. 기본 로컬 서버의 `SMOKE 10 / 10`에는 한글과 모의 도구 왕복이 포함됩니다. 원래 꺼진 설치에서는 `current_stopped`만 확인하고 실기 검증을 하지 않았다고 알리세요.

Report the host, previous and target builds when known, changed file count, whether the server is running, test results and backup location. Distinguish a verified disk update from a verified running update. Never paste launch secrets.

## 복구 / Rollback

패치 도구가 이미 자동 복구했다면 이전 백업을 또 적용하지 않습니다. 새 빌드가 시작되지 않거나 검증에 실패했다면 해당 서버가 중지된 상태에서 **이번 작업의 동일한 패치 도구**로 복구 대상을 먼저 확인합니다.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File $updater -InstallDir $dir -Rollback -PlanOnly
if ($LASTEXITCODE -ne 0) { throw 'No confirmed rollback plan' }
```

출력의 `Backup`이 이번 작업의 백업과 일치하는 경우에만 복구하세요. 이후 원래의 실행 상태와 빌드를 확인합니다.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File $updater -InstallDir $dir -Rollback
if ($LASTEXITCODE -ne 0) { throw 'Check the backup and stop here' }
```

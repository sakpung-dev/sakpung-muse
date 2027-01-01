# SAKPUNG Muse v0.3.7 · 업데이트와 도구 연결

## 기존 설치를 그대로 패치하기

**v0.3.1~v0.3.6 공식 Windows 설치본**은 최신 `Update-Muse.ps1`을 새로 받아 사용하세요. 이번 버전은 브리지와 CUDA 실행 파일을 함께 바꿉니다. 기존 모델 폴더와 실행 옵션을 유지하세요.

1. **실제로 Muse를 실행하는 Windows PC**에서 현재 시작 명령과 모델 경로, 포트, 실행 옵션을 기록하세요. 사용 중인 요청이 끝나면 기존 서버를 정상 종료하세요. 이 서버로 대화하는 중이라면 독립적인 PowerShell 창에서 작업하세요.
2. [Update-Muse.ps1](https://github.com/sakpung-dev/sakpung-muse/releases/download/v0.3.7/Update-Muse.ps1?build=20270102.23)을 `sakpung_muse_http_server.py`와 `sakpung_muse_server.exe`가 있는 폴더에 저장하세요. [SHA256SUMS.txt](https://github.com/sakpung-dev/sakpung-muse/releases/download/v0.3.7/SHA256SUMS.txt?build=20270102.23)와 비교하고 스크립트 내용을 확인하세요.
3. **그 폴더에서** PowerShell로 아래 명령을 실행하세요. Windows가 브라우저에서 내려받은 파일의 서명을 확인할 수 없다고 표시하면, [Microsoft 실행 정책 안내](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_execution_policies)와 조직의 정책을 따르세요. 출처와 파일 해시, 파일 내용을 확인한 뒤 허용된 경우에만 해당 파일의 속성에서 차단을 해제합니다. 실행 정책을 시스템 전체에 적용할 필요는 없습니다.

```powershell
Get-FileHash -LiteralPath .\Update-Muse.ps1 -Algorithm SHA256
```

해시가 [v0.3.7의 SHA256SUMS.txt](https://github.com/sakpung-dev/sakpung-muse/releases/download/v0.3.7/SHA256SUMS.txt?build=20270102.23)에 적힌 `Update-Muse.ps1` 값과 같아야 합니다. `-PlanOnly`로 대상과 변경 내역을 먼저 확인할 수 있습니다.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Update-Muse.ps1
```

4. `Patched` 또는 `Already current`를 확인한 뒤 **원래 시작 명령으로 재시작**하세요. 기본 주소를 사용한다면 새 PowerShell에서 다음 명령으로 검증하세요. 포트를 변경했다면 두 곳에 적용하세요.

```powershell
$h = Invoke-RestMethod http://127.0.0.1:8765/health
$h | Select-Object status, bridge_version, bridge_build, tool_loop_guard, clarify_first, dialogue_guard
$h.worker | Select-Object native_build, health_fresh, active_slots, waiting_queue, prefilling_slots | Format-List
python smoke_muse.py --port 8765
```

상태 조회는 추론 단계가 끝날 때 수집한 새 통계를 사용합니다. `bridge_build=20270102.23`와 `worker.native_build=20270102.6`가 올바른 조합입니다. `worker.health_fresh=true`일 때 활성·대기 요청 수를 확인하세요. `probe_pending` 또는 `degraded`는 유휴 상태를 확인할 수 없다는 뜻입니다. 이때 서버를 중단하지 말고 잠시 뒤 다시 조회하세요.

기본 설정으로 서버가 유휴 상태이면 첫 줄에서 `ok`, `0.3.7`, `20270102.23`, `True`, `False`, `False`를 확인할 수 있습니다. 두 번째 조회에서는 `20270102.6`, `True`와 세 개의 0을 확인하세요. 마지막 점검은 `SMOKE 10 / 10`으로 끝납니다. 실행 중이던 앱이 구버전 대화를 자동으로 다시 시작하지는 않습니다. 멈췄던 작업은 새 요청으로 이어가세요.

### 오프라인 패치와 복구

- [오프라인 패치 ZIP](https://github.com/sakpung-dev/sakpung-muse/releases/download/v0.3.7/sakpung-muse-v0.3.7-update.zip?build=20270102.23)을 검증한 뒤 풀고 `MuseUpdate` 폴더 안에서 아래 명령을 실행하세요. 실제 설치 경로를 입력하세요. 이 폴더 안의 `payload`를 그대로 두면 다운로드 없이 패치합니다.
- 다운로드한 스크립트가 조직 정책이나 서명 요건으로 차단되면 정책을 유지하고 아래의 전체 ZIP 방식을 이용하세요.
- 자체 수정한 런처는 유지됩니다. 추가 옵션을 직접 확인하세요. 다른 버전이나 수정된 서버 파일을 발견하면 덮어쓰지 않습니다. 패치 실패 시 자동 복구를 시도하고, 중단되면 같은 도구로 복구할 수 있습니다. 패치 후 수정한 파일은 자동으로 되돌리지 않습니다.

```powershell
# Preview only
.\Update-Muse.ps1 -InstallDir "C:\Muse" -PlanOnly
# Patch an idle, stopped installation
.\Update-Muse.ps1 -InstallDir "C:\Muse"
```

되돌려야 한다면 서버를 중지하고 같은 업데이트 도구로 다음 명령을 실행한 뒤 원래 서버를 시작하세요. 백업은 설치 폴더 아래 `.muse-backups`에 남습니다.

```powershell
.\Update-Muse.ps1 -InstallDir "C:\Muse" -Rollback
```

### 본체와 드래프터 확인

패치는 가중치를 변경하지 않습니다. **실제 `-ModelDir` 경로**를 확인하세요. 모델 이름이 같아도 다른 버전일 수 있습니다. 아래 명령은 서버를 실행하지 않고 디스크에 있는 본체와 드래프터를 읽어 공개 SHA-256과 비교합니다. 일반 API 점검과는 별도입니다.

```powershell
python smoke_muse.py --verify-weights "C:\Muse\models"
```

`OK` 옆에 `clean-v1` 또는 `F70`이 표시됩니다. 둘 다 공개한 본체입니다. F70에는 행동 튜닝이 병합되어 있어 추가 LoRA가 비활성화되어도 포함됩니다. `MISMATCH`가 나오면 [공개 모델 체크섬](https://github.com/sakpung-dev/sakpung-muse/blob/main/MODEL-SHA256SUMS.txt), 실제 시작 경로와 심볼릭 링크를 확인하세요. 필요한 경우에만 다른 파일을 [모델 저장소](https://huggingface.co/sakpung/Muse-Glimmer-1.5-30B-Mixed-NVFP4A16-FP8/tree/main)에서 새 위치로 받으세요. 사용자 정의 모델은 결과가 다를 수 있습니다.

### Windows patch overview

Download the [updater](https://github.com/sakpung-dev/sakpung-muse/releases/download/v0.3.7/Update-Muse.ps1?build=20270102.23) into the existing runtime folder. Verify it against the release checksums and review it. Stop the idle server and run the first PowerShell command above. Restart using the same environment and options. Verify the live build and run the ten local checks. You can also extract the offline update ZIP and run the included script with `-InstallDir`. Use `-PlanOnly` to preview or `-Rollback` to restore the prior version with the server stopped. Custom launchers are retained. The patch updates the bridge and both GPU executables. It preserves your weights, drafter, settings and execution policy. The optional `--verify-weights` command checks on-disk files only. Check the actual server's model path separately.

## 대화의 반복을 줄이는 선택 설정

**v0.3.7부터 기본으로 꺼져 있습니다.** 아래 동작은 서버 시작 전에 PowerShell에서 `$env:SAKPUNG_DIALOGUE_GUARD = '1'`을 설정했을 때 적용됩니다.

이전 버전의 스크립트를 다시 실행하면 그 버전에 대해 `Already current`가 뜰 수 있습니다. 최신 스크립트로 확인하고, 서버를 원래 명령으로 재시작한 뒤 `/health`에서 `bridge_version=0.3.7`, `bridge_build=20270102.23`, `bridge_channel=stable`을 확인하세요.

### 대화 전환과 이전 항목 확인

이전에 같은 답이 여러 차례 나온 뒤 새 이야기를 요청하면 해당 요청에 쓰는 문맥을 정리합니다. 직전의 단순 목록에서 특정 항목을 그대로 읽어 달라는 요청은 브리지가 직접 답할 수 있습니다. 번역·재작성·도구 실행을 요청하거나 의미가 불명확한 경우에는 모델이 처리합니다. 강수량처럼 지역이 필요한 질문은 지역부터 확인할 수 있습니다. 실제 조회에는 사용자가 허용한 도구가 필요합니다.

반복 검사는 모든 의미상 중복을 찾지는 못합니다. 기능을 켠 서버에서도 요청에 `"dialogue_guard": false`를 지정하면 대화 보정을 끌 수 있습니다. 원래 대화와 모델 파일은 바뀌지 않습니다. 엔진이 도중에 끊기면 전송 전에는 HTTP 오류, 전송 중에는 스트림 오류를 반환합니다. 클라이언트는 받은 부분까지만 표시하고 같은 도구를 자동으로 재실행하기 전에 결과를 확인하세요.

- 짧은 후속 요청이 오면 최근 대화에서 같은 답변이 여러 번 나왔는지, 같은 선택지를 또 묻는지 확인합니다. 반복이 드러나면 해당 요청을 준비할 때만 중복 본문을 줄이고 마지막 요청에 맞게 답하도록 안내합니다. 저장된 대화는 수정하지 않습니다.
- 짧은 답 전체가 완전히 같은 본문의 연속이면 한 번만 표시합니다. 본문이 세 번 연속 확인되면 생성을 일찍 멈출 수 있습니다. 앞서 보낸 답을 그대로 되풀이해 새 내용이 없을 때는 중복을 생략했다는 안내를 보냅니다. 이 과정에서 같은 요청을 자동으로 재전송하지 않습니다.
- 짧은 설명이나 대화에서 번호만 바뀌고 항목 본문 전체가 여러 차례 같은 순서로 나오면 첫 묶음을 남기고 생성을 중단할 수 있습니다. 항목의 숫자, 단위 등 본문이 다르면 이 규칙을 적용하지 않습니다. 목록이나 반복을 명시적으로 요청한 경우에도 이 검사를 건너뜁니다.
- 이 처리가 적용되는 스트리밍 요청은 답변의 첫 4,096자까지 모아서 보낼 수 있습니다. 응답이 이보다 길어져 본문 전송을 시작하면 이미 보낸 부분을 바꾸지 않습니다. 단어를 바꾼 유사 표현까지 모두 잡지는 못합니다.
- 인용, 코드, 번역, 의도한 반복, 강제된 출력 형식과 도구 호출은 별도로 처리합니다. 정확한 원문이 중요할 때는 요청 최상위에 `"dialogue_guard": false`를 지정하면 이 대화 검사를 건너뜁니다. 기존 도구 반복 검사와는 독립된 설정입니다.

`SAKPUNG_CLARIFY_FIRST=1`이면 기기 이름도 확인합니다. 스피커나 프린터의 이름을 물은 직후 사용자가 구체적인 이름으로 답하면, 이름을 문자열로 받는 지원 도구에는 해당 이름을 그대로 쓰도록 안내합니다. 모델이 다른 이름을 제안하면 호출을 보류합니다. 기기 ID, 선택 목록, 별도 권한은 연결 앱이 관리합니다. 이 동작은 기존 입력 확인 기능에 속합니다.

### Repeated replies in ongoing conversations

The optional `dialogue_guard` checks short follow-ups against recent replies. It can condense a repeated block, stop a repeated generation early or flag an answer with no new content. Stored chat history is unchanged. For eligible replies the bridge can buffer up to 4,096 characters of visible text, including in streaming mode. For short explanations and follow-ups, an exact cycle of sentences with advancing item numbers may stop early. Numbers inside the sentences must match. This does not detect all paraphrases. Set `"dialogue_guard": false` at the top level of an individual request. It is off by default. Start with `SAKPUNG_DIALOGUE_GUARD=1` to enable it. The tool loop guard has its own switch.

With `SAKPUNG_CLARIFY_FIRST=1`, after a device question, supported playback and printing tools with a required free-text device label should keep the user's explicit speaker or printer name. The input check withholds a mismatched proposal. It never supplies a device ID or grants permission.

## 새 폴더에 전체 런타임을 준비하는 방법

이전 모델 폴더, 드래프터와 실행 옵션을 유지하세요. 새 ZIP은 **서버를 실행하는 Windows PC**에서 준비합니다. 코딩 앱이 실행되는 PC와 다를 수 있습니다. 저장소 복제만으로는 실행 중인 버전이 바뀌지 않습니다.

1. 기존 시작 명령과 모델 폴더의 절대 경로를 기록합니다. 이미 서버가 실행 중이라면 기존 주소의 `/health`에서 모델과 사용 중인 요청을 확인하세요. 기존 v0.3.1에는 버전 필드가 없을 수 있습니다.
2. [v0.3.7 릴리스](https://github.com/sakpung-dev/sakpung-muse/releases/tag/v0.3.7)에서 GPU에 맞는 Windows ZIP을 받고 `SHA256SUMS.txt`와 대조해 새 폴더에 풉니다. RTX 50은 `sm120a`, 40은 `sm89`, 30은 `sm86`입니다. 대신 저장소의 [Get-MuseRuntime.ps1](https://github.com/sakpung-dev/sakpung-muse/blob/main/Get-MuseRuntime.ps1)을 검토한 뒤 아래처럼 사용할 수도 있습니다.
3. 요청이 끝난 뒤 기존 서비스를 중지하고, 새 폴더의 같은 종류의 런처에 기존 `-ModelDir`과 옵션을 전달합니다. 모델 서버를 사용하는 대화에서 업데이트한다면 중단 뒤에도 재시작할 수 있는 독립적인 실행 수단이 있는지 확인하세요. 실패하면 새 서버를 중지하고 기존 시작 명령으로 복구할 수 있습니다.
4. 실제로 접속하는 주소에서 다음 결과와 [한글 응답](https://github.com/sakpung-dev/sakpung-muse/blob/main/README.md)을 확인하세요. 이전에 중단된 대화는 자동 재개되지 않습니다. 대상 PC를 지정해 새 메시지로 다시 요청하세요.

```powershell
# Run on the target GPU host. Set the correct GPU index.
.\Get-MuseRuntime.ps1 -GpuIndex 0 -PlanOnly
.\Get-MuseRuntime.ps1 -GpuIndex 0 -Destination .\MuseRuntime

# After starting the new server, in another PowerShell window
$health = Invoke-RestMethod 'http://127.0.0.1:8765/health'
$health | Select-Object status, model, bridge_version, bridge_build, tool_loop_guard, search_guidance, exa_web
```

기본값은 `ok`, `sakpung-muse-glimmer-1.5-30b`, `0.3.7`, `20270102.23`, `True`, `True`, `False`입니다. 기존 가중치가 있으면 다시 다운로드하지 마세요.

### 설치 직후 한 번에 확인하기

기본 로컬 서버가 유휴 상태일 때, ZIP을 푼 폴더에서 아래 명령을 실행하세요. 포트를 변경했다면 `--port` 값도 변경합니다.

```powershell
python smoke_muse.py --port 8765
```

정상이라면 `SMOKE 10 / 10`이 표시됩니다. 버전, 한글 스트리밍, OpenAI Chat·Responses 및 Anthropic Messages에서 임의의 확인 코드로 도구 왕복, 반복 결과 처리, 조회 실패 뒤 다시 시도하는지와 이전 대화의 KV를 재사용하는지를 검사합니다. 메일 예시와 회의 준비 목록에 답하면서 전송·알림 생성 도구를 호출하지 않는지도 확인합니다. 모델이 제안한 명령은 실행하지 않습니다. 도구 응답은 로컬에서 만들어 주므로 외부 검색이나 특정 앱의 권한은 별도 확인이 필요합니다.

The optional `smoke_muse.py` check targets the default local, unauthenticated server only. It contacts loopback, uses a new receipt for each API and never executes model-supplied code. No Internet search is performed. Run it when idle and review each failure before using the installation.

<a id="runtime-034"></a>
## 조회가 실패했을 때의 동작

- 실패한 조회는 한 요청에서 여섯 번까지 허용합니다. 로봇 확인 화면, 속도 제한, HTTP 오류처럼 내용이 없는 결과도 실패로 셉니다.
- 같은 조회는 실패했을 때 한 번 더 시도할 수 있습니다. 그다음에는 실행하지 않고, 이유를 모델에 알려 다른 주소나 검색어, 도구를 고르게 합니다.
- 한도를 쓰면 웹 조회만 막고 다른 도구는 계속 쓸 수 있습니다. 확인하지 못한 경우에는 시도한 방법과 실패 이유를 답합니다.
- 사용자가 한 번만 찾아보라고 하면 그 말을 따릅니다.
- 확인하지 못한 것을 없다고 단정하는 답이 드물게 나올 수 있습니다. 중요한 내용은 출처를 확인하세요.

After a failed lookup the bridge lets the model try a different source, address, query or tool, up to six failed lookups per request. An identical repeat is withheld and the model is told why. Once the budget is used, only web lookups stop.

메일, 공지, 편지의 예시나 초안만 요청하면 보내지 말고 글만 쓰도록 모델에 안내합니다. 보내 달라고 명시한 요청에는 적용하지 않습니다. 앱의 전송 승인 절차는 그대로 두세요.

## 확인 질문 기능 (선택)

**v0.3.7부터 기본으로 꺼져 있습니다.** 서버 시작 전에 `$env:SAKPUNG_CLARIFY_FIRST = '1'`을 설정하면 아래 확인 질문과 문안 처리 규칙이 적용됩니다. 기본 설정에서는 모델이 직접 판단합니다.

- 한 줄짜리 코드 원문을 짧게 요청하면 기본적으로 답변부터 생성합니다. 명시적인 추론 설정과 출력 형식을 유지합니다. 복잡한 코드의 동작을 검증할 때는 반환 형식과 입출력 예를 함께 지정하고 실행 결과를 확인하세요.

- **문안과 설명** · 제안 단계의 일은 받는 사람의 의사를 묻는 문장으로 쓰도록 안내합니다. 조건이 단순하고 짧은 제안 초안은 별도 추론 설정이 없으면 직접 답할 수 있습니다. 일부 짧은 설명에서 문단 전체를 똑같이 반복한 경우 하나만 표시합니다. 의도적인 반복, 코드, 도구 결과에는 이 처리를 적용하지 않습니다. 전송 전 일정과 약속이 원문과 일치하는지 확인하세요.
- **예시 요청** · 문장 예시와 수학의 함수, 프로그램 예제의 뜻을 구분하도록 안내합니다. 예시를 요청할 때 주제가 없다면 되묻도록 합니다. 코드나 마크다운을 제외해 달라는 요청을 따로 처리합니다. 간단한 비프로그래밍 예시는 추론 설정을 따로 지정하지 않았을 때 직접 답할 수 있습니다. 코드가 실제로 실행됐다는 뜻은 아닙니다. 실행 전 입력값과 필요한 패키지를 확인하세요.

| 입력 | 기대하는 동작 |
|---|---|
| 오늘 날씨 어때? | 지역이 빠졌다면 도시나 동네를 묻습니다. 컴퓨터 이름과 IP로 위치를 추정하지 않습니다. |
| 대전이야 | 앞서 날씨를 물었다면 제공된 지역과 시점을 사용합니다. 조회는 앱이 연결하고 허용한 도구로만 진행합니다. |
| 내일 부산 가는 기차 시간 알려줘 | 출발역이 없으면 먼저 물어봅니다. 앞에서 이미 받은 정보는 대화에서 찾습니다. |
| 스피커로 음악 좀 틀어줘 | 특정 기기를 선택해야 하는 재생 도구라면 먼저 이름을 묻습니다. |
| 근처에 있는 문서를 찾아줘 | 대화 첫 질문에서 위치가 모호하면 어느 폴더를 검색할지 묻습니다. |
| 지금 몇 시야? | 장소나 문맥이 없는 짧은 첫 질문에서는 서버의 시각과 UTC 오프셋을 함께 표시할 수 있습니다. 클라이언트 시간대는 따로 확인하세요. |
| 금요일까지 제출하라는 메일 예시를 써 줘 | 채팅에 초안을 작성합니다. 자동 도구 선택에서는 메일 발송 도구를 제외합니다. |
| 회의 예약할 때 어떤 정보를 받아야 해? | 날짜와 시간, 참석자 등 필요한 항목을 설명합니다. 일정이나 알림을 만들지 않습니다. |
| cancel_job 호출 문법만 알려줘 | 클라이언트가 제공한 함수 이름과 인자에 맞춰 예시를 설명합니다. 작업을 취소하지 않습니다. |
| 파이썬 설치 방법 설명해줘 | 실제 설치를 시작하지 않고 방법을 설명합니다. |

단순 시각 응답에는 `bridge_clock` 표시가 붙습니다. 전용 시각 도구가 연결된 요청이나 사용자가 다른 지역을 지정한 질문은 이 규칙의 적용 대상에서 제외됩니다. 배포 전용 도구를 쓸 때는 요청에서 인식한 환경 이름과 도구 인자가 다르면 실행을 보류합니다. 예를 들어 `stage`와 `staging`은 서로 다른 환경일 수 있습니다. 대상 이름을 인식할 수 없는 경우도 있으므로 앱에서 한 번 더 확인하세요.

자동 도구 선택에서 메일이나 공지 초안만 요청해 실행 도구를 제외한 경우, 짧은 요청은 본문을 확인한 뒤 한 번에 표시할 수 있습니다. 초안의 처음 4,096개 생성 토큰을 검사해 끝부분에서 같은 구절이 6번 이상 연속으로 108자 이상 반복되면 생성을 중단합니다. 이때 마지막으로 완성된 줄 또는 문장까지 남기고 이유를 표시합니다. 인용, 반복, 목록, 코드 등을 명시한 요청은 검사에서 제외합니다. 이 기능은 일반 대화나 코드 응답에는 적용되지 않습니다.

자동 도구 선택이 켜져 있는 짧은 일정 안내문에서 날짜나 시각을 받지 못하면 생성 중 추가된 일부 날짜와 시각을 `[날짜]`, `[시각]`으로 표시합니다. 다른 작업의 짧은 도구 결과가 대화에 남아 있어도 이 검사를 수행합니다. 사용자가 이전 결과를 인용하거나 자료가 길면 원문 보존을 우선합니다. 한국어 요청에 날짜 단서가 전혀 없다면 본문에 새로 생긴 요일이나 ‘오늘’ 같은 표현도 일부 확인합니다. 이 검사를 위해 해당 초안은 본문이 완성된 뒤 표시될 수 있습니다. 첨부 자료, 외부 조회, 시간대 변환, 가상의 날짜를 지정한 예제 등은 대상에서 제외합니다. 초안을 보내기 전에는 수신자와 실제 일정을 확인하세요.

간단한 농담이나 한 줄 인사처럼 짧은 글만 부탁한 경우에도 앞선 조회를 이어 가지 않고, 같은 반복 검사를 거칩니다. 한 문장이 끝나기도 전에 반복되면 중단 안내만 보일 수 있습니다. 웹 검색, 인용, 반복, 코드 작성, 게시 등의 요청은 이 단순 응답 경로를 사용하지 않습니다.

기한과 할 일만 지정한 짧은 한국어 알림 문안에 한해, 모델이 임의로 연체료나 다른 기한, 요청하지 않은 제출물 등을 덧붙이면 브리지가 사용자가 준 기한과 동사로 정중한 한 문장을 만듭니다. 실제로 발송하지 않습니다. 자료명, 예외 조건, 형식, 여러 기한까지 지정한 요청은 이 단순화 대상에서 제외합니다. 모든 누락이나 오류를 잡을 수는 없으므로 실제 발송 전에 내용을 검토하세요.

확인 질문은 모델과 HTTP 브리지가 함께 만듭니다. 짧은 일반 요청은 규칙으로 처리하거나, 최대 7개의 최근 대화 항목과 선언된 도구의 필수 필드를 참고해 **같은 서버**에서 짧은 추가 추론을 할 수 있습니다. 추가 추론은 도구를 실행하지 않습니다. 이 과정에서 첫 응답까지 시간이 더 걸릴 수 있습니다. OpenAI Chat 응답에서 로컬 질문에는 `sakpung_precision.label=bridge_clarification` 표시가 붙습니다.

확인 질문과 함께 예약 생성, 메일 전송 같은 동작도 제안하면 인식된 실행 명령을 보류합니다. 일반적인 발송·공유 도구의 수신 주소에 현재 대화의 최근 사용자 입력에서 확인하지 못한 이메일 주소가 들어가면 주소 확인을 요청합니다. 도구 이름과 질문 표현을 바탕으로 판단하므로 앱에서 제공하는 도구 이름이나 설명이 모호하면 동작을 놓칠 수 있습니다.

질문에 답한 뒤에도 정보가 틀리거나 불필요한 확인이 생길 수 있습니다. 결제, 예약, 파일 변경을 실행하는 앱은 인수, 권한, 사용자 승인과 실제 결과를 독립적으로 확인해야 합니다. 외부 조회를 원치 않으면 앱에서 웹 도구를 제외하세요. 모델을 설치하는 것만으로 브라우저 접근 권한이 생기지 않습니다. 브라우저가 보낸 성공한 읽기 결과의 URL과 요청한 HTTPS 주소가 일치할 때만 해당 조회의 출처를 자동으로 붙입니다.

Cindy의 날씨 조회에서 허용된 도구가 목록 확인이나 브라우저 읽기 하나로 정해지면 이 두 종류의 도구 선택 단계만 온도 0으로 처리합니다. 일반 답변과 다른 도구의 샘플링 설정은 유지됩니다. 이 경로의 활성 여부는 `/health`의 `cindy_weather_greedy`로 확인할 수 있습니다.

한국어로 오늘이나 내일의 날씨를 간단히 물었을 때, 클라이언트가 읽은 네이버 검색 결과에서 지역, 날짜와 예보 항목을 확인할 수 있으면 브리지가 기온과 강수 확률을 정리합니다. 이 응답에는 `bridge_weather_reading` 표시가 붙습니다. 현재 관측과 일간 예보를 구분합니다. 브리지가 직접 페이지를 방문하지는 않습니다. 날짜나 지역을 대조할 수 없으면 확인이 어렵다고 안내하거나 모델이 읽은 내용을 바탕으로 답합니다. 정보가 없는 경우에는 값을 추측하지 마세요.

Cindy의 도구 목록이 제공된 경우 모델이 브라우저 읽기를 너무 일찍 요청할 수 있습니다. 이때 허용된 도구 목록 조회로만 좁히고, URL과 검색어는 그 단계에서 전달하지 않습니다. 실제 읽기는 목록 확인과 앱의 허용 절차를 거쳐야 합니다.

확인 질문을 표시하는 도구의 바깥 닫기 태그가 누락돼도 질문 배열이 완전하고 형식과 내용 검사를 통과하면 질문을 대화창에 텍스트로 표시할 수 있습니다. 이때 도구를 다시 호출하지 않습니다. 실행 명령은 이 방식으로 복원하지 않습니다.

현재 저장소를 수정할 때 연결된 목록 도구가 작업 폴더가 비었다고 보고하면 저장소 경로와 작업 대상을 먼저 묻습니다. 검색 결과가 없거나 하위 폴더가 빈 경우에는 이 규칙을 적용하지 않습니다.

현재 날씨를 물을 때 직접 인터넷 검색을 금지했고 대화에 예보 자료도 없으면, 수치를 추측하지 않고 확인에 필요한 자료를 안내합니다. 짧은 일반 설명은 도구가 필요한 진단이나 웹 조회와 구분하며, 추론 강도와 출력 형식을 지정하면 요청을 우선합니다.

### PowerShell 5.1에서 요청 형식 확인하기

`messages`에는 `role`과 `content`를 담은 객체를 나란히 넣으세요. 예를 들어 `$messages = @(@{ role = 'user'; content = '안녕' })`를 쓸 수 있습니다. JSON 배열을 이미 받았다면 먼저 `$parsed = $json | ConvertFrom-Json`처럼 변수에 담고 `$messages = @($parsed)`로 구성하세요. 배열이 `value`, `Count` 속성 아래에 들어가면 서버는 도구를 호출하거나 추론을 시작하기 전에 HTTP 400으로 형식을 안내합니다. 한글 요청은 UTF-8 바이트로 보내세요.

### CUDA와 Host KV

v0.3.7의 CUDA 실행 파일은 KV 접두부 재사용을 고쳤습니다. 이전에는 창 어텐션 페이지가 밀려난 뒤 같은 대화로 돌아오면 저장해 둔 앞부분을 쓰지 못하고 처음부터 다시 읽었습니다. 이제 남아 있는 페이지에 다시 연결하고, 이어질 가능성이 높은 대화의 끝부분을 먼저 보존합니다.

- RTX 5090, 전력 제한 400W, 단일 요청. 약 4만 6천 토큰 대화의 다음 요청에서 첫 응답까지 약 17초 → 0.5~0.8초. 처음 읽을 때는 14~17초로 같습니다.
- T=0에서 새로 읽은 답과 재사용한 답이 세 건 모두 같았습니다.
- GPU 실측 범위는 RTX 5090(`sm120a`)과 RTX 4090(`sm89`)입니다. 두 카드에서 기본 엔진과 저용량 DMA 엔진을 모두 실행했습니다. RTX 30용 `sm86`은 빌드만 확인했고 실제 GPU에서는 시험하지 않았습니다. 저용량 엔진은 창 어텐션 공간이 작아, 약 2,000토큰부터는 같은 대화를 이어도 앞부분을 다시 읽습니다. 이전 버전부터 있던 제한이며 이번 재사용 개선은 짧은 대화에만 적용됩니다.

아래 항목은 v0.3.4에서 추가한 RAM 공유 읽기의 설명이며, 수치는 v0.3.3과 v0.3.4의 비교 결과입니다.

무손실 비교의 기준은 배포한 HybNV4 혼합 양자화 모델입니다. 일반 요청은 프리필에서 `d2_mixed`를 사용할 수 있습니다. 전체 요청에 엄격한 W4A16을 지정하려면 OpenAI Chat JSON의 최상위에 `"require_lossless": true`를 넣고 응답의 `sakpung_precision` 값을 확인하세요. 아래 수치는 엄격한 경로에서 측정했습니다.

- `sm120a`에서는 전역 어텐션에 쓰는 페이지 중 1/64 이상이 RAM에 매핑되고 단일 요청의 기본 검증이 16행일 때 8개 행이 같은 타일을 공유할 수 있습니다. 별도의 런타임 LoRA와 기존 `tree_attn8` 경로는 제외합니다. 전체 페이지와 원래 분할 순서를 유지합니다. 창 어텐션(SWA)은 이 타일 공유를 사용하지 않습니다. 기존 16분할 병합 경로에는 고정 크기 커널을 추가했습니다.
- `/health`의 `worker.host_shared_enabled`는 사용 가능 여부입니다. 실제 사용은 `worker.host_shared_steps` 증가로 확인합니다. KV가 모두 VRAM에 있으면 이 수치가 0인 것이 정상입니다. `worker.fixed_merge`는 고정 병합 설정입니다. `sm89`와 `sm86`은 이 두 기능이 기본적으로 꺼져 있습니다.
- RTX 5090, 전력 제한 400W, 단일 요청, T=0, strict W4A16, 동일 F70과 v12에서 검증했습니다. RAM 경로를 강제로 사용하는 별도 시험에서 13개 요청의 생성 토큰 1,664개가 직전 빌드와 모두 일치했습니다. 입력 6,149토큰, 생성 128토큰, 3회 중앙값은 71.62 → 287.02 tok/s였습니다. **RAM 강제 배치 시험**으로, 일반 VRAM 실행이나 전체 1M 입력의 생성 속도를 나타내지 않습니다. v0.3.4의 GPU 실측 범위는 RTX 5090입니다.
- 위 입력은 번호와 속성이 반복되는 목록의 복사 과제입니다. 같은 과제에서 RAM을 강제하지 않은 기존 설정의 디코드 속도는 430.89 → 432.00 tok/s였습니다. 이 설정에서는 공유 읽기 조건에 해당하지 않았습니다. 대화나 코딩 작업의 속도는 입력과 출력에 따라 달라집니다.
- 별도 단일 레이어 시험에서는 32,769~1,048,576토큰 크기의 합성 입력에 대해 기존 커널과 최종 출력 12,124,160개 및 중간값 197,017,600개를 대조했습니다. 검사한 범위에서 비트 차이가 없었습니다. 파라미터와 입력이 달라지면 성능도 달라지므로 실제 서비스의 지연 시간은 사용 중인 설정에서 비교하세요.

### Runtime controls

The defaults apply to ordinary conversational requests. Special formats, explicit tool choices and some mixed tasks bypass these checks. A short local inference may help decide whether to ask for a missing input. The host still validates, authorizes and executes tools. Clients can expose different capabilities, even when using the same model. A browser tool is distinct from the PC's default browser application.

Brief standalone writing requests such as a one-line greeting or joke can also stop an earlier lookup and use the repeat check. Requests for search, code, quoted text or delivery do not use this shortcut.

For a short Korean reminder specifying just a deadline and an action, the bridge can reconstruct a one-sentence draft from those two fields if the generated text drops them or adds details such as an unsupported fee. Explicit formats, named materials and multiple deadlines are outside this narrow recovery rule. Nothing is sent. Review drafts before use.

With `SAKPUNG_CLARIFY_FIRST=1`, if the client offers Cindy browser tools for a weather request, the constrained catalog and read decisions use greedy decoding. Normal generated answers retain the requested sampling settings. Review drafts, recipients and permissions in the client before sending.

Set the following environment variables before starting the process and restart to change the defaults. Removing the variables restores the package defaults.

| Setting | Effect |
|---|---|
| `SAKPUNG_CLARIFY_FIRST=1` | Enable the intake checks. For OpenAI Chat, `"clarify_first": false` opts out per request. |
| `SAKPUNG_DIALOGUE_GUARD=1` | Enable the repeated-dialogue checks. |
| `SAKPUNG_HOST_SHARED=0` | Disable shared reads of mapped global KV pages. |
| `SAKPUNG_FIXED_MERGE=0` | Disable the fixed-size 16-way merge specialization. |

## 설치 후 꼭 확인할 동작

- **검색** · 검색할 수 있는지 물어보는 것과 실제 검색을 요청하는 것은 다릅니다. 웹 검색 도구나 브라우저 제어 도구를 대화 앱이 모델에 제공해야 합니다. PC에 기본 브라우저가 설치되어 있어도 모델이 탭을 읽을 수 있다는 뜻은 아닙니다. 검색 결과가 비었거나 권한이 거절되면 조회가 완료됐다고 간주하지 마세요.
- **파일 작업** · 읽기와 쓰기 도구를 함께 제공하는 앱에서 파일을 지정해 수정하거나 여러 파일의 내용을 합치는 일반적인 요청은 먼저 원본을 읽도록 유도합니다. 앱이 실제로 저장했는지 파일 내용과 변경 내역을 확인하세요.
- **한국어** · Windows PowerShell 5.1에서 직접 JSON을 보낼 때는 아래 예시처럼 UTF-8 바이트와 `charset=utf-8`을 함께 사용하세요. 전송 전에 물음표로 바뀐 글자는 서버에서 되살릴 수 없습니다.

## Tool-call recovery in v0.3.7

The loop guard and function-name checks are on by default. The capability answers, file-name handling and read-first rules below need `SAKPUNG_CLARIFY_FIRST=1`.

- The bridge checks the last 96 messages of the current turn for a repeated suffix of one to four complete tool rounds. Calls must have matching IDs and equal arguments and outputs. The order of parallel results does not matter. Shell transport timeouts do not distinguish otherwise identical commands. A new user turn resets the check.
- After two identical rounds it keeps the latest copy in the temporary model prompt, asks for a different action and filters a further matching call. A useful sibling call can still proceed. Recognized wait tools, explicit polling prompts and forced tool choices are exempt from this loop check. It does not run commands, grant permissions, alter stored chat history or maintain a cross-user cache.
- The bridge also checks declared function names, required fields and basic argument types. It can resolve a doubled tool name when only the short form was declared. These checks do not implement full JSON Schema validation. The host remains responsible for validation and authorization.
- For short capability questions the server can explain available tools without a lookup. An explicit request for a direct answer without tools can disable automatic calls for that request. After a recognized failed lookup for a single named file, the bridge can restrict follow-up to that name or a local listing. Requests for alternative names and multi-file workflows are handled separately.
- Some operational responses come directly from the bridge. Examples include recognized search capability questions, recognized OpenCode permission denials, cancelled calls and a request to identify the correct PC for a Muse upgrade. A recognized busy Muse health response or a failed checksum can stop the upgrade flow. Always check the actual host and release before changing a service.
- If the user asks for a similar filename and the host provides supported directory and file readers, the bridge can request a listing first. It prefers the exact name and checks simple, one-name-per-line listings before allowing a follow-up read. It cannot interpret every listing format. If a path is unclear, provide the exact one.
- For a short request to read or compare multiple bare filenames, supported automatic readers can be limited to the supplied names for the first step. Readers declaring an absolute-path requirement keep their native path handling. Use explicit paths for files outside the current directory. Permission prompts and actual file access stay with the client.
- For some explicit edits or combinations of named files, the bridge restricts the initial automatic choices to read-only tools when both readers and writers are available. It can suppress an unconfirmed completion claim. This heuristic does not validate file contents or guarantee that the host saved a change. Review the diff. Mixed tasks and tools with different names may follow a different path.
- The bridge cannot see history a client omits. Changed commands, truncated history, hidden permissions and longer cycles can escape detection. Leave the client's own approval and loop limits enabled. To opt out of the general guard, set `$env:SAKPUNG_TOOL_LOOP_GUARD = '0'` before launch. The search-specific switch below is separate.

## 처음 사용하는 경우

1. GPU에 맞는 [Windows ZIP](https://github.com/sakpung-dev/sakpung-muse/releases/tag/v0.3.7)을 새 폴더에 풉니다. 기존 모델 폴더는 그대로 사용합니다. 서버를 시작한 뒤 새 PowerShell에서 `(Invoke-RestMethod http://127.0.0.1:8765/health).bridge_version`이 `0.3.7`인지 확인합니다.
2. 코딩 도구에서 검색 함수가 이미 연결되어 있으면 평소처럼 질문하세요. Cindy Pi에선 검색 함수가 없을 때 허용된 기본 브라우저를 먼저 찾도록 안내합니다. 브라우저를 쓸 때 공개 검색어가 검색 사이트로 전달됩니다. 고객 정보, 비공개 코드, 토큰은 검색어에 넣지 마세요.
3. 도구가 없는 채팅에서 공개 웹을 검색하려면 서버를 시작할 때 **선택 사항**인 `-ExaWeb`을 붙입니다. 예시 명령은 RTX 5090용입니다. 다른 GPU에서는 실행 파일 이름만 해당 GPU용으로 바꾸세요.

```powershell
.\start_5090.ps1 -ModelDir .\models -ExaWeb
```

새 PowerShell 창에서 `(Invoke-RestMethod http://127.0.0.1:8765/health).exa_web` 값이 `True`인지 확인합니다. 새 대화에서 **`@web 기상청 날씨누리 공식 사이트`** 한 줄을 보내세요. 브리지는 마지막 사용자 메시지가 `@web `으로 시작할 때 그 뒤의 한 줄(1~300자)을 [Exa](https://exa.ai/mcp)에 보냅니다. 대화 이력이나 시스템 프롬프트를 검색어에 추가하지 않습니다. 앱이 사용자 문구에 문맥을 덧붙이는 경우에는 전송 전 확인하세요. 포트가 공유된 서버에서는 그 서버를 쓰는 다른 사용자도 이 기능을 호출할 수 있습니다. 신뢰하는 환경에서만 켜세요.

응답 하단의 `Exa · Sources`는 검색 서비스가 반환한 URL입니다. 검색 실패 시 `@web` 요청은 답을 생성하지 않고 오류를 반환합니다. 무료 사용량 제한이나 네트워크 정책으로 검색이 실패할 수 있습니다. 오류가 계속되면 클라이언트 검색 기능을 사용하세요. 실시간 결과라고 판단하기 전에 답변의 출처 링크를 직접 확인하세요.

## Setup for coding agents

- For normal prompts, connect a **client-executed function**. Native search, URL readers and MCP tools depend on the active provider, permissions and workspace. A URL reader alone cannot discover pages like a search engine. A hosted tool type alone does not give a local model access to that provider's network.
- For a client with remote HTTP MCP support, an optional search-only [Exa MCP](https://exa.ai/mcp) endpoint is `https://mcp.exa.ai/mcp?tools=web_search_exa`. Add it only if you want that service to receive public queries. Keep the host's normal approval checks. No third-party service is installed by the launchers.
- For a client without working tools, start the local server with **-ExaWeb** and send a single, plain user line starting with **@web** followed by a space and 1–300 printable characters. This optional mode sends that query to Exa over HTTPS. It uses a fixed endpoint and a single request. It disables function calls for the resulting answer. Only use it with public input and trusted clients. Server access implies access to this option. Some apps reserve @ commands, add context or split messages. Use the API example below in that case.
- A fresh launch without `-ExaWeb` disables built-in external requests. The setting does not control external tools in your client. The browser example in Cindy guidance uses Naver for public searches when no provider is specified. Respect search preferences and confirm sensitive operations in the host.
- The standard bridge adds guidance based on advertised tools. It recognizes common ability questions, filters duplicate lookups and stops after a recognized single-lookup request or two recognized failed lookups in the history since the last user message. A recognized cancellation stops retries immediately. This requires tool history and automatic tool choice. It cannot detect loops hidden by the host or guarantee model behavior. Set `$env:SAKPUNG_SEARCH_GUIDANCE = '0'` before launch to disable this guidance and retry guard. The explicit Exa option is independent.
- If you are upgrading, use a fresh ZIP and point `-ModelDir` at the same directory. Do not run both engines concurrently on the same GPU. Upgrade both GPU executables together with the bridge. Retain the same target, drafters and quantization.

### Explicit public search from PowerShell

Start the bridge with `-ExaWeb` first. Run this example in a second window against the default local port.

```powershell
$uri = 'http://127.0.0.1:8765/v1/chat/completions'
$json = @{
    model = 'sakpung-muse-glimmer-1.5-30b'
    messages = @(@{ role = 'user'; content = '@web 기상청 날씨누리 공식 사이트' })
    max_tokens = 2048
} | ConvertTo-Json -Depth 5
$reply = Invoke-RestMethod -Method Post -Uri $uri -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($json))
$reply.choices[0].message.content
```

## Client integration checklist · 27 environments

These links document the client or its underlying agent. Each row describes where to check the tool connection. Some clients only support selected model providers. MCP availability is independent of custom model support. This is a setup guide, not a certification of every application.

| Client and reference | What to check |
| --- | --- |
| [Cindy Pi / Orca](https://github.com/makecindy/cindy) | Inspect the active worker's tool catalog. With both Cindy MCP functions, discover cindy_browser once and use its read action if permitted. |
| [OpenCode](https://opencode.ai/docs/tools/) | Use websearch with a configured provider or enable an MCP search tool. Check the selected agent's permissions. |
| [Claude Code](https://code.claude.com/docs/en/tools-reference) | Use a permitted MCP search function on custom endpoints. A provider-hosted WebSearch block may require the original service. |
| [Codex CLI](https://developers.openai.com/codex/mcp/) | Use a search MCP server with the Responses provider. Check the server in the active profile. Hosted search is a separate service. |
| [GOAT2](https://github.com/goat-si/goat/blob/goat2/README.md) | Check which machine and CLI own the thread. Configure the tool in that CLI on that machine. |
| [T3 Code](https://github.com/pingdotgg/t3code/blob/main/docs/user/providers-opencode.md) | Check the selected provider and its work profile. Tool settings in a separate terminal may not reach that profile. |
| [Herdr](https://herdr.dev/tui/docs/agents/) | Check the CLI in the pane and its working directory. Configure the agent that sends the request. |
| [Google Antigravity](https://antigravity.google/docs/mcp/?tab=ide) | Check the agent's MCP server list and enable the search tool there. |
| [Visual Studio](https://learn.microsoft.com/en-us/visualstudio/ide/mcp-servers) | Use Copilot Agent mode and review the allowed tools in the active solution. |
| [VS Code](https://code.visualstudio.com/docs/agent-customization/mcp-servers) | Use the MCP server list and tool picker in the active workspace. Check remote versus local execution. |
| [Cursor](https://cursor.com/guides/coding-agent-mcp) | Check enabled MCP tools for the active agent and workspace. |
| [Windsurf Cascade](https://docs.windsurf.com/windsurf/cascade/web-search) | Use the application's web search when available. Verify client support before relying on hosted search. |
| [Cline](https://docs.cline.bot/mcp/mcp-overview) | Check the server status and tool approval in the MCP panel. |
| [Continue](https://docs.continue.dev/customize/deep-dives/mcp) | Expose a search server to Agent mode. Verify the function appears in the current model's tool list. |
| [GitHub Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/overview) | Check the active CLI's MCP settings, repository trust and tool approvals. |
| [Gemini CLI](https://geminicli.com/docs/tools/web-search/) | Check google_web_search availability for the selected provider. Use a client-executed function when needed. |
| [Zed](https://zed.dev/docs/ai/mcp) | Connect an MCP server in the agent panel and enable the search tool for the chosen profile. |
| [JetBrains AI Assistant](https://www.jetbrains.com/help/ai-assistant/mcp.html) | Use the MCP client configuration in AI Assistant. Check that the selected agent can see the server. |
| [Kiro CLI](https://kiro.dev/docs/cli/mcp/) | Check the active agent's MCP configuration and tool allowlist. |
| [OpenHands](https://docs.openhands.dev/openhands/usage/settings/mcp-settings) | Configure the MCP server in the runtime used by the agent. Check connectivity from the sandbox. |
| [Kilo Code](https://kilo.ai/docs/automate/mcp/using-in-kilo-code) | Check MCP availability and permissions for the active mode. |
| [Augment / Cosmos](https://docs.augmentcode.com/jetbrains/setup-augment/mcp) | Check the JetBrains integration's MCP server configuration. |
| [Qwen Code](https://qwenlm.github.io/qwen-code-docs/en/developers/tools/web-search/) | Check the web_search backend for the selected model route. Use MCP if the backend is unavailable. |
| [Mistral Vibe CLI](https://docs.mistral.ai/vibe/code/cli/mcp-servers) | Verify the CLI's MCP server and function permissions for the chosen agent. |
| [GitLab Duo](https://docs.gitlab.com/user/gitlab_duo/model_context_protocol/) | Check that the agent platform and session allow client MCP tools. |
| [Amp](https://ampcode.com/docs/customize/mcp) | Verify that the search tool is enabled for the current environment. |
| [goose](https://github.com/aaif-goose/goose/blob/main/documentation/docs/mcp/github-mcp.md) | Add the search provider as a separate MCP extension. Verify that the extension is enabled. |

## Verification

Run `python test_search.py` and `python test_tool_loop.py` beside the bridge for offline checks. Run `python sakpung_muse_http_server.py --self-test-decoder --model-dir .\models` for tokenizer and protocol tests. No weights are downloaded by the offline search checks.

- Live inference used one request at a time on an RTX 5090. Tool selection tests use representative schemas, including the Cindy Pi catalog. A schema test does not execute its corresponding app.
- CLI checks used isolated profiles and a local read-only MCP fixture with a known answer. These verify function dispatch and the returned answer separately from real Internet connectivity.
- An actual Exa lookup was checked for source URLs. External availability, returned page contents and answer accuracy may change. For Anthropic token counts, fetched excerpts are excluded to avoid network calls during estimation.

### 출력이 비어 있을 때

로컬 서버가 준비되면 런타임 폴더의 새 PowerShell 창에서 한 줄로 확인할 수 있습니다.

```powershell
.\Ask-Muse.ps1 '다음 문구만 그대로 출력해 주세요. 삭풍 한글 확인'
```

[Ask-Muse.ps1](https://github.com/sakpung-dev/sakpung-muse/blob/v0.3.7/Ask-Muse.ps1)은 한글을 UTF-8로 보내고 화면에 답변 본문만 표시합니다. 이 명령은 한 번에 질문 하나를 로컬 서버에 보냅니다. 도구 없이 직접 답하며 기본 한도는 2,048토큰입니다. 긴 추론에는 `-Thinking -MaxTokens 4096`을, 응답 상태 확인에는 `-AsObject`를 추가하세요. 일부만 받으면 경고하고 본문이 없으면 오류를 표시합니다. 다른 앱의 응답 설정에는 영향을 주지 않습니다.

Use the bundled `Ask-Muse.ps1` in a second PowerShell window for one local, UTF-8 text request with direct answers. Use `-Port` for a custom local port. `-Thinking` enables reasoning for that request. Check `FinishReason` with `-AsObject` before using a partial answer.

기본 포트는 `8765`입니다. 인증을 사용한다면 현재 프로세스의 `SAKPUNG_API_KEY`를 설정한 상태에서 `-UseApiKey`를 추가하세요. 이 옵션이 없으면 키는 전송되지 않습니다. 이 도우미는 도구를 호출하거나 이전 대화를 전송하지 않습니다. 채팅 앱에서 검색이 되는지 알아보려면 그 앱에서 직접 확인하세요.

v0.3.7는 일반 채팅에서 내부 구간이 닫히고 수신자가 사용자로 명확히 표시되었지만 답변을 구분하는 표식 대신 줄바꿈 하나가 들어간 경우, 정상 종료까지 확인한 뒤 본문을 반환합니다. 이 경우 스트리밍 앱에서도 본문은 마지막에 한 번에 올 수 있습니다. 형식 강제, 도구, 별도 중단 조건이 걸린 요청에서는 이 복구를 적용하지 않습니다. 첫 토큰에서 잘린 수신자 표식은 화면에 내보내지 않습니다.

OpenAI Chat requests for a short direct answer can use `"enable_thinking": false`. When a request runs out of tokens, the bridge honors the limit. It cannot recover an answer the model never finished. Check `finish_reason` and the final content. A recovered, explicitly addressed answer can arrive as a single final chunk.

응답의 `finish_reason`이 `length`라면 요청에서 허용한 출력 토큰을 모두 쓴 것입니다. 추론을 사용하는 요청은 이 한도에 추론 토큰도 포함합니다. 최종 답변을 받으려면 해당 요청의 출력 한도를 늘려 다시 시도하세요. JSON을 사용하는 앱은 최종 답변이 비어 있지 않은지, 실제로 파싱되는지, 앱의 스키마와 일치하는지 각각 확인해야 합니다.

### Checking a running server

After restart, verify `bridge_build=20270102.23` and `worker.native_build=20270102.6`. Check `worker.health_fresh` before reading the slot counters. A pending snapshot is reported as `degraded`. Wait and retry. A stalled scheduler returns HTTP 503. A missing sample cannot establish that the GPU is idle. Monitor `scheduler_steps`, `max_step_ms` and `steps_ge_1s` when diagnosing slow requests. The allocator now reuses idle GPU pages before allocating new pages in system RAM. It checks the identity of a recycled parent page before reusing cached suffixes. `kv_host_used_pages` reports current use, while `kv_host_allocations` and `kv_vram_reclaims` accumulate since startup.

Output budgets include reasoning tokens. If a completion ends with `length` and has no visible answer, allow more output tokens for that request. Validate the final text and any required JSON schema separately.

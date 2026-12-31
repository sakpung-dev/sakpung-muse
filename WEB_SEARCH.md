# SAKPUNG Muse v0.3.3 · 업데이트와 도구 연결

## 기존 설치를 그대로 패치하기

**v0.3.1, v0.3.2, 먼저 받은 v0.3.3** 모두 같은 패치를 씁니다. 실행 파일 두 개와 브리지, 점검 스크립트를 함께 갱신하므로 이전에 저장한 업데이트 도구도 새로 받으세요. 새 v0.3.3은 `/health`의 `bridge_build` 값이 `20270101.4`입니다. 폴더 이름은 바뀌지 않습니다. 모델 파일을 새로 받거나 GPU 종류를 직접 선택할 필요가 없습니다.

1. **실제로 Muse를 실행하는 Windows PC**에서 현재 시작 명령과 모델 경로, 포트, 실행 옵션을 기록하세요. 사용 중인 요청이 끝나면 기존 서버를 정상 종료하세요. 이 서버로 대화하는 중이라면 독립적인 PowerShell 창에서 작업하세요.
2. [Update-Muse.ps1](https://github.com/sakpung-dev/sakpung-muse/releases/download/v0.3.3/Update-Muse.ps1)을 `sakpung_muse_http_server.py`와 `sakpung_muse_server.exe`가 있는 폴더에 저장하세요. [SHA256SUMS.txt](https://github.com/sakpung-dev/sakpung-muse/releases/download/v0.3.3/SHA256SUMS.txt)와 비교하고 스크립트 내용을 확인하세요.
3. **그 폴더에서** PowerShell로 다음 명령을 실행하세요.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Update-Muse.ps1
```

4. `Patched` 또는 `Already current`를 확인한 뒤 **원래 시작 명령으로 재시작**하세요. 기본 주소를 사용한다면 새 PowerShell에서 다음 명령으로 검증하세요. 포트를 변경했다면 두 곳에 적용하세요.

```powershell
$h = Invoke-RestMethod http://127.0.0.1:8765/health
$h | Select-Object status, bridge_version, bridge_build, tool_loop_guard
$h.worker | Select-Object native_build, health_fresh, active_slots, waiting_queue, prefilling_slots | Format-List
python smoke_muse.py --port 8765
```

상태 조회는 추론 단계가 끝날 때 수집한 새 통계를 사용합니다. `worker.native_build`와 `bridge_build`는 모두 `20270101.4`이어야 합니다. `worker.health_fresh=true`일 때 활성·대기 요청 수를 확인하세요. `probe_pending` 또는 `degraded`는 유휴 상태를 확인할 수 없다는 뜻입니다. 이때 서버를 중단하지 말고 잠시 뒤 다시 조회하세요.

기본 설정으로 서버가 유휴 상태이면 첫 줄에서 `ok`, `0.3.3`, `20270101.4`, `True`를 확인할 수 있습니다. 두 번째 조회에서는 `20270101.4`, `True`와 세 개의 0을 확인하세요. 마지막 점검은 `SMOKE 6 / 6`으로 끝납니다. 실행 중이던 앱이 구버전 대화를 자동으로 다시 시작하지는 않습니다. 멈췄던 작업은 새 요청으로 이어가세요.

### 오프라인 패치와 복구

- [오프라인 패치 ZIP](https://github.com/sakpung-dev/sakpung-muse/releases/download/v0.3.3/sakpung-muse-v0.3.3-update.zip)을 검증한 뒤 풀고 `MuseUpdate` 폴더 안에서 아래 명령을 실행하세요. 실제 설치 경로를 입력하세요. 이 폴더 안의 `payload`를 그대로 두면 다운로드 없이 패치합니다.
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

### F70 정본과 드래프터 확인

패치는 가중치를 변경하지 않습니다. **실제 `-ModelDir` 경로**를 확인하세요. 모델 이름이 같아도 다른 버전일 수 있습니다. 아래 명령은 서버를 실행하지 않고 디스크에 있는 본체와 드래프터를 읽어 공개 SHA-256과 비교합니다. 일반 API 점검과는 별도입니다.

```powershell
python smoke_muse.py --verify-weights "C:\Muse\models"
```

기본 본체는 F70 병합본입니다. 추가 LoRA가 비활성화되어도 병합된 튜닝은 포함됩니다. `MISMATCH`가 나오면 [공개 모델 체크섬](https://github.com/sakpung-dev/sakpung-muse/blob/main/MODEL-SHA256SUMS.txt), 실제 시작 경로와 심볼릭 링크를 확인하세요. 정본이 필요한 경우에만 다른 파일을 [모델 저장소](https://huggingface.co/sakpung/Muse-Glimmer-1.5-30B-Mixed-NVFP4A16-FP8/tree/main)에서 새 위치로 받으세요. 사용자 정의 모델은 결과가 다를 수 있습니다.

### Windows patch overview

Download the [updater](https://github.com/sakpung-dev/sakpung-muse/releases/download/v0.3.3/Update-Muse.ps1) into the existing runtime folder. Verify it against the release checksums and review it. Stop the idle server and run the first PowerShell command above. Restart using the same environment and options. Verify the live build and run the six local checks. You can also extract the offline update ZIP and run the included script with `-InstallDir`. Use `-PlanOnly` to preview or `-Rollback` to restore the prior version with the server stopped. Custom launchers are retained. The patch replaces both GPU executables and updates the bridge. It preserves your weights, drafter, settings and execution policy. The optional `--verify-weights` command checks on-disk files only. Check the actual server's model path separately.

## 새 폴더에 전체 런타임을 준비하는 방법

이전 모델 폴더, 드래프터와 실행 옵션을 유지하세요. 새 ZIP은 **서버를 실행하는 Windows PC**에서 준비합니다. 코딩 앱이 실행되는 PC와 다를 수 있습니다. 저장소 복제만으로는 실행 중인 버전이 바뀌지 않습니다.

1. 기존 시작 명령과 모델 폴더의 절대 경로를 기록합니다. 이미 서버가 실행 중이라면 기존 주소의 `/health`에서 모델과 사용 중인 요청을 확인하세요. 기존 v0.3.1에는 버전 필드가 없을 수 있습니다.
2. [v0.3.3 릴리스](https://github.com/sakpung-dev/sakpung-muse/releases/tag/v0.3.3)에서 GPU에 맞는 Windows ZIP을 받고 `SHA256SUMS.txt`와 대조해 새 폴더에 풉니다. RTX 50은 `sm120a`, 40은 `sm89`, 30은 `sm86`입니다. 대신 저장소의 [Get-MuseRuntime.ps1](https://github.com/sakpung-dev/sakpung-muse/blob/main/Get-MuseRuntime.ps1)을 검토한 뒤 아래처럼 사용할 수도 있습니다.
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

기본값은 `ok`, `sakpung-muse-glimmer-1.5-30b`, `0.3.3`, `20270101.4`, `True`, `True`, `False`입니다. 기존 가중치가 있으면 다시 다운로드하지 마세요.

### 설치 직후 한 번에 확인하기

기본 로컬 서버가 유휴 상태일 때, ZIP을 푼 폴더에서 아래 명령을 실행하세요. 포트를 변경했다면 `--port` 값도 변경합니다.

```powershell
python smoke_muse.py --port 8765
```

정상이라면 `SMOKE 6 / 6`이 표시됩니다. 버전, 한글 스트리밍, OpenAI Chat·Responses 및 Anthropic Messages에서 임의의 확인 코드로 도구 왕복, 반복 결과 처리를 검사합니다. 모델이 제안한 명령은 실행하지 않습니다. 도구 응답은 로컬에서 만들어 주므로 외부 검색이나 특정 앱의 권한은 별도 확인이 필요합니다.

The optional `smoke_muse.py` check targets the default local, unauthenticated server only. It contacts loopback, uses a new receipt for each API and never executes model-supplied code. No Internet search is performed. Run it when idle and review each failure before using the installation.

## 설치 후 꼭 확인할 동작

- **검색** · 검색할 수 있는지 물어보는 것과 실제 검색을 요청하는 것은 다릅니다. 웹 검색 도구나 브라우저 제어 도구를 대화 앱이 모델에 제공해야 합니다. PC에 기본 브라우저가 설치되어 있어도 모델이 탭을 읽을 수 있다는 뜻은 아닙니다. 검색 결과가 비었거나 권한이 거절되면 조회가 완료됐다고 간주하지 마세요.
- **파일 작업** · 읽기와 쓰기 도구를 함께 제공하는 앱에서 파일을 지정해 수정하거나 여러 파일의 내용을 합치는 일반적인 요청은 먼저 원본을 읽도록 유도합니다. 앱이 실제로 저장했는지 파일 내용과 변경 내역을 확인하세요.
- **한국어** · Windows PowerShell 5.1에서 직접 JSON을 보낼 때는 아래 예시처럼 UTF-8 바이트와 `charset=utf-8`을 함께 사용하세요. 전송 전에 물음표로 바뀐 글자는 서버에서 되살릴 수 없습니다.

## Tool-call recovery in v0.3.3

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

1. GPU에 맞는 [Windows ZIP](https://github.com/sakpung-dev/sakpung-muse/releases/tag/v0.3.3)을 새 폴더에 풉니다. 기존 모델 폴더는 그대로 사용합니다. 서버를 시작한 뒤 새 PowerShell에서 `(Invoke-RestMethod http://127.0.0.1:8765/health).bridge_version`이 `0.3.3`인지 확인합니다.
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

응답의 `finish_reason`이 `length`라면 요청에서 허용한 출력 토큰을 모두 쓴 것입니다. 추론을 사용하는 요청은 이 한도에 추론 토큰도 포함합니다. 최종 답변을 받으려면 해당 요청의 출력 한도를 늘려 다시 시도하세요. JSON을 사용하는 앱은 최종 답변이 비어 있지 않은지, 실제로 파싱되는지, 앱의 스키마와 일치하는지 각각 확인해야 합니다.

### Checking a running server

After restart, verify both `bridge_build` and `worker.native_build` equal `20270101.4`. Check `worker.health_fresh` before reading the slot counters. A pending snapshot is reported as `degraded`. Wait and retry. A stalled scheduler returns HTTP 503. A missing sample cannot establish that the GPU is idle. Monitor `scheduler_steps`, `max_step_ms` and `steps_ge_1s` when diagnosing slow requests. The allocator now reuses idle GPU pages before allocating new pages in system RAM. It checks the identity of a recycled parent page before reusing cached suffixes. `kv_host_used_pages` reports current use, while `kv_host_allocations` and `kv_vram_reclaims` accumulate since startup.

Output budgets include reasoning tokens. If a completion ends with `length` and has no visible answer, allow more output tokens for that request. Validate the final text and any required JSON schema separately.

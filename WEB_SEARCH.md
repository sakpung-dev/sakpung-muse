# SAKPUNG Muse v0.3.2 · 웹 검색과 코딩 도구 연결

## 처음 사용하는 경우

1. GPU에 맞는 [Windows ZIP](https://github.com/sakpung-dev/sakpung-muse/releases/tag/v0.3.2)을 새 폴더에 풉니다. 기존 모델 폴더는 그대로 사용합니다. 서버를 시작한 뒤 새 PowerShell에서 `(Invoke-RestMethod http://127.0.0.1:8765/health).bridge_version`이 `0.3.2`인지 확인합니다.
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
- If you are upgrading, use a fresh ZIP and point `-ModelDir` at the same directory. Do not run both engines concurrently on the same GPU. The target, drafters, GPU executables and quantization are unchanged.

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

Run `python test_search.py` beside the bridge for offline checks. Run `python sakpung_muse_http_server.py --self-test-decoder --model-dir .\models` for tokenizer and protocol tests. No weights are downloaded by the offline search checks.

- Live inference used one request at a time on an RTX 5090. Tool selection tests use representative schemas, including the Cindy Pi catalog. A schema test does not execute its corresponding app.
- CLI checks used isolated profiles and a local read-only MCP fixture with a known answer. These verify function dispatch and the returned answer separately from real Internet connectivity.
- An actual Exa lookup was checked for source URLs. External availability, returned page contents and answer accuracy may change. For Anthropic token counts, fetched excerpts are excluded to avoid network calls during estimation.

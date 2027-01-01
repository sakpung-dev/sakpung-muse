#Requires -Version 5.1
<#
.SYNOPSIS
Ask the local SAKPUNG Muse server one plain text question.
.DESCRIPTION
Uses UTF-8 and direct answers by default. The script makes one request,
offers no tools, and prints only the public answer. No automatic retries.
Use -Thinking for explicit reasoning, -AsObject for completion status.
.EXAMPLE
.\Ask-Muse.ps1 '다음 문구만 그대로 출력해 주세요. 삭풍 한글 확인'
.EXAMPLE
.\Ask-Muse.ps1 -Question 'What is 17 * 23?' -Thinking -MaxTokens 4096 -AsObject
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true, Position=0)]
    [ValidateNotNullOrEmpty()][string]$Question,
    [ValidateRange(1,65535)][int]$Port = 8765,
    [ValidateRange(1,16384)][int]$MaxTokens = 2048,
    [switch]$Thinking,
    [switch]$UseApiKey,
    [switch]$AsObject
)
$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($Question)) { throw 'Enter a question.' }
if ($UseApiKey -and [string]::IsNullOrWhiteSpace($env:SAKPUNG_API_KEY)) {
    throw 'Set SAKPUNG_API_KEY in this process before using -UseApiKey.'
}
Add-Type -AssemblyName System.Net.Http
$json = @{
    model = 'sakpung-muse-glimmer-1.5-30b'
    messages = @(@{ role = 'user'; content = $Question })
    temperature = 0
    max_tokens = $MaxTokens
    enable_thinking = [bool]$Thinking
    stream = $false
} | ConvertTo-Json -Depth 6 -Compress

$uri = "http://127.0.0.1:$Port/v1/chat/completions"
$handler = [System.Net.Http.HttpClientHandler]::new()
$handler.AllowAutoRedirect = $false
$handler.UseProxy = $false
$client = [System.Net.Http.HttpClient]::new($handler)
$content = $null
$response = $null
try {
    $client.Timeout = [TimeSpan]::FromMinutes(5)
    if ($UseApiKey) {
        $client.DefaultRequestHeaders.Authorization = [System.Net.Http.Headers.AuthenticationHeaderValue]::new('Bearer', $env:SAKPUNG_API_KEY)
    }
    $utf8 = [System.Text.UTF8Encoding]::new($false, $true)
    $content = [System.Net.Http.StringContent]::new($json, $utf8, 'application/json')
    try {
        $response = $client.PostAsync($uri, $content).GetAwaiter().GetResult()
    } catch {
        throw "No reply from Muse on localhost port $Port. Check the server and port."
    }
    if (-not $response.IsSuccessStatusCode) {
        if ([int]$response.StatusCode -eq 401) { throw 'HTTP 401. Check SAKPUNG_API_KEY and -UseApiKey.' }
        throw "Muse returned HTTP $([int]$response.StatusCode). Check the running server."
    }
    try {
        $raw = $response.Content.ReadAsByteArrayAsync().GetAwaiter().GetResult()
        $reply = $utf8.GetString($raw).TrimStart([char]0xFEFF) | ConvertFrom-Json
    } catch { throw 'Invalid UTF-8 JSON from the local endpoint.' }
} finally {
    if ($null -ne $response) { $response.Dispose() }
    if ($null -ne $content) { $content.Dispose() }
    $client.Dispose()
}
if ($reply.model -ne 'sakpung-muse-glimmer-1.5-30b' -or -not $reply.choices -or @($reply.choices).Count -ne 1) {
    throw 'Unexpected response. Check the Muse server port and model.'
}
$choice = $reply.choices[0]
$reason = [string]$choice.finish_reason
if ($choice.message.tool_calls -or $reason -notin @('stop','length')) {
    throw 'Unexpected completion status for a plain text answer. No action was executed.'
}
$answer = $choice.message.content
# In reasoning mode, the first two generated tokens can be the start
# of a recipient header. A cut there is never a complete answer.
$headerCut = $Thinking -and $reason -eq 'length' -and $MaxTokens -le 2
if ($headerCut -or $answer -isnot [string] -or [string]::IsNullOrWhiteSpace($answer)) {
    throw "No visible answer (finish_reason=$reason). Try a shorter question or omit -Thinking."
}
if ($reason -eq 'length') {
    Write-Warning "Partial answer. The $MaxTokens token limit was reached."
}
if ($AsObject) {
    [pscustomobject]@{
        Content = $answer
        FinishReason = $reason
        StoppedNormally = ($reason -eq 'stop')
        CompletionTokens = $reply.usage.completion_tokens
    }
} else {
    $answer
}


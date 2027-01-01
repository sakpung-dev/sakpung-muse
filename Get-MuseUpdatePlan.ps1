#Requires -Version 5.1
<#
.SYNOPSIS
Read-only Windows update plan for an existing SAKPUNG Muse installation.
.DESCRIPTION
Use the four matching files from the official repository, as described
in UPDATE.md. Checks the release before invoking Update-Muse.ps1 -PlanOnly.
No process control, installation, model downloads or inference.
.EXAMPLE
.\Get-MuseUpdatePlan.ps1 -AsJson
.EXAMPLE
.\Get-MuseUpdatePlan.ps1 -InstallDir 'C:\Muse' -AsJson
#>
[CmdletBinding(DefaultParameterSetName='Plan')]
param(
    [Parameter(ParameterSetName='Plan')][string] $InstallDir,
    [Parameter(ParameterSetName='Plan')][ValidateRange(1,65535)][int] $Port,
    [Parameter(ParameterSetName='Files',Mandatory)][switch] $CheckFiles,
    [Parameter(ParameterSetName='Online',Mandatory)][switch] $ReleaseOnly,
    [Parameter(ParameterSetName='Make',Mandatory)][switch] $PrintManifest,
    [Parameter(ParameterSetName='Make',Mandatory)][ValidatePattern('^\d{8}\.\d+$')][string] $NativeBuild,
    [Parameter(ParameterSetName='Make',Mandatory)][ValidatePattern('^\d+\.\d+\.\d+$')][string] $OldestVersion,
    [switch] $AsJson
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$repo = 'sakpung-dev/sakpung-muse'
$api = "https://api.github.com/repos/$repo/releases/latest"
$modelId = 'sakpung-muse-glimmer-1.5-30b'
$updater = Join-Path $PSScriptRoot 'Update-Muse.ps1'
$sums = Join-Path $PSScriptRoot 'SHA256SUMS.txt'

function Get-UpdateDigest([string] $Path) {
    $file = Get-Item -LiteralPath $Path -Force
    if ($file.PSIsContainer -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Expected a regular file at $Path"
    }
    (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
}

function New-ReleaseInfo([string] $Native, [string] $Oldest) {
    # Read literal assignments as text. A package is never executed to read its version.
    $src = [IO.File]::ReadAllText($updater)
    $tagMatch = [regex]::Matches($src, '(?m)^\$release = ''(v\d+\.\d+\.\d+)''\r?$')
    $buildMatch = [regex]::Matches($src, '(?m)^\$build = ''(\d{8}\.\d+)''\r?$')
    if ($tagMatch.Count -ne 1 -or $buildMatch.Count -ne 1) { throw 'Cannot identify this updater.' }
    $tag = $tagMatch[0].Groups[1].Value
    $build = $buildMatch[0].Groups[1].Value
    if ($Native -notmatch '^\d{8}\.\d+$' -or $Oldest -notmatch '^\d+\.\d+\.\d+$' -or
        [version]$Oldest -gt [version]$tag.Substring(1)) { throw 'Check the release build and supported versions.' }
    $base = "https://github.com/$repo/releases/download/$tag"
    if (!$src.Contains(('$sourceBase = ''' + $base + ''''))) { throw 'Updater targets a different release.' }
    $upHash = Get-UpdateDigest $updater
    $lines = [IO.File]::ReadAllLines($sums)
    $match = @($lines | Where-Object { $_ -cmatch '^[a-f0-9]{64}  Update-Muse\.ps1$' })
    if ($match.Count -ne 1 -or $match[0] -cne "$upHash  Update-Muse.ps1") {
        throw 'Update-Muse.ps1 and SHA256SUMS.txt do not match. Download the original bytes.'
    }
    [ordered]@{
        schema_version = 1
        repository = $repo
        latest_release_api = $api
        instructions = 'https://github.com/sakpung-dev/sakpung-muse/blob/main/UPDATE.md'
        tag = $tag
        model = $modelId
        bridge_version = $tag.Substring(1)
        bridge_build = $build
        native_build = $Native
        oldest_supported_version = $Oldest
        platform = 'windows-x64'
        reuse_model_files = $true
        planner = 'Get-MuseUpdatePlan.ps1'
        planner_sha256 = Get-UpdateDigest $PSCommandPath
        updater = 'Update-Muse.ps1'
        updater_url = "$base/Update-Muse.ps1?build=$build"
        updater_sha256 = $upHash
        checksums_url = "$base/SHA256SUMS.txt?build=$build"
        checksums_sha256 = Get-UpdateDigest $sums
        plan_only = '-PlanOnly'
        rollback = '-Rollback'
        same_version_may_need_patch = $true
        runtime_markers = @('sakpung_muse_http_server.py','sakpung_muse_server.exe')
        health_path = '/health'
        health_build_fields = @('bridge_version','bridge_build','worker.native_build')
        idle_counters = @('worker.active_slots','worker.prefilling_slots','worker.waiting_queue')
        planner_switch = '-AsJson'
    }
}

function Send-Plan([string] $Action) {
    $report.action = $Action
    if ($AsJson) {
        # Preserve paths across different parent / child console encodings.
        $json = $report | ConvertTo-Json -Depth 5 -Compress
        [regex]::Replace($json, '[^\x00-\x7f]', { param($m) '\u{0:x4}' -f [int][char]$m.Value })
    }
    else { [pscustomobject]$report }
}

function Confirm-StableRelease {
    # No installation details are sent to GitHub.
    $latest = Invoke-RestMethod -UseBasicParsing -Uri $api -TimeoutSec 20 -Headers @{
        'User-Agent'='SAKPUNG-Muse-Update-Plan'; 'Cache-Control'='no-cache'
    }
    if ($latest.tag_name -cne $info.tag -or $latest.draft -isnot [bool] -or
        $latest.prerelease -isnot [bool] -or $latest.draft -ne $false -or
        $latest.prerelease -ne $false -or
        $latest.html_url -cne "https://github.com/$repo/releases/tag/$($info.tag)") {
        throw 'Latest stable release and local update files differ. Refresh all four files.'
    }
    foreach ($pair in @(@('Update-Muse.ps1',$info.updater_sha256),@('SHA256SUMS.txt',$info.checksums_sha256))) {
        $assets = @($latest.assets | Where-Object { $_.name -ceq $pair[0] })
        $want = "https://github.com/$repo/releases/download/$($info.tag)/$($pair[0])"
        if ($assets.Count -ne 1 -or $assets[0].state -ne 'uploaded' -or
            $assets[0].browser_download_url -cne $want -or $assets[0].digest -cne "sha256:$($pair[1])") {
            throw "Release digest mismatch for $($pair[0]). Do not use a cached script."
        }
    }
    $report.release_verified = $true
}

function Get-LocalHealth($Worker, [string] $Root) {
    # Only query a loopback listener owned by this worker's Muse bridge.
    $parentId = [int]$Worker.ParentProcessId
    $parent = Get-CimInstance -ClassName Win32_Process -Filter "ProcessId=$parentId" -Property Name,CommandLine
    $path = Join-Path $Root 'sakpung_muse_http_server.py'
    if ($parent.Name -notin @('python.exe','pythonw.exe') -or !$parent.CommandLine -or
        $parent.CommandLine.Replace('/','\').IndexOf($path,[StringComparison]::OrdinalIgnoreCase) -lt 0) {
        throw 'Could not bind the worker to the bridge.'
    }
    $ports = @(Get-NetTCPConnection -State Listen -OwningProcess $parentId |
        Where-Object { $_.LocalAddress -in @('127.0.0.1','0.0.0.0') -and (!$Port -or $_.LocalPort -eq $Port) } |
        Select-Object -ExpandProperty LocalPort -Unique)
    if ($ports.Count -ne 1) { throw 'Check the listening port.' }
    $report.port = [int]$ports[0]
    $req = [Net.HttpWebRequest]::Create("http://127.0.0.1:$($report.port)/health")
    $req.Proxy = $null
    $req.AllowAutoRedirect = $false
    $req.Timeout = 5000
    $req.ReadWriteTimeout = 5000
    $res = $req.GetResponse()
    try {
        if ([int]$res.StatusCode -ne 200) { throw 'No local health report.' }
        $reader = [IO.StreamReader]::new($res.GetResponseStream())
        try { $reader.ReadToEnd() | ConvertFrom-Json } finally { $reader.Dispose() }
    } finally { $res.Close() }
}

function Get-RunningAction($Health) {
    if ($Health.model -cne $modelId -or $Health.status -cne 'ok') { return 'review_health' }
    $w = $Health.worker
    $report.live_bridge_version = $Health.bridge_version
    $report.live_bridge_build = $Health.bridge_build
    $report.live_native_build = $w.native_build
    if ($w.ok -isnot [bool] -or !$w.ok -or $w.health_fresh -isnot [bool] -or !$w.health_fresh) {
        return 'review_health'
    }
    foreach ($k in @('active_slots','waiting_queue','prefilling_slots')) {
        $v = $w.$k
        if (($v -isnot [int] -and $v -isnot [long]) -or $v -lt 0) { return 'review_health' }
        if ($v -ne 0) { return 'wait_idle' }
    }
    foreach ($key in @('bridge_version','bridge_build','native_build')) {
        $observed = $report["live_$key"]
        if (!$observed) { continue }
        if ($observed -notmatch '^\d+\.\d+(?:\.\d+)?$' -or [version]$observed -gt [version]$info[$key]) {
            return 'review_running_build'
        }
    }
    if ($report.files -gt 0) { return 'prepare_restart' }
    if ($Health.bridge_version -ceq $info.bridge_version -and $Health.bridge_build -ceq $info.bridge_build -and
        $w.native_build -ceq $info.native_build) { return 'current_running' }
    return 'review_running_build'
}

if ($PrintManifest) {
    New-ReleaseInfo $NativeBuild $OldestVersion | ConvertTo-Json -Depth 4
    return
}

$indexPath = Join-Path $PSScriptRoot 'muse-update.json'
$index = [IO.File]::ReadAllText($indexPath) | ConvertFrom-Json
$info = New-ReleaseInfo $index.native_build $index.oldest_supported_version
foreach ($k in $info.Keys) {
    if ($info[$k] -is [array]) {
        if ($index.$k -isnot [array] -or ($info[$k] -join '|') -cne ($index.$k -join '|')) { throw "Manifest mismatch at $k" }
    } elseif ($info[$k] -is [bool]) {
        if ($index.$k -isnot [bool] -or $index.$k -ne $info[$k]) { throw "Manifest mismatch at $k" }
    } elseif ([string]$info[$k] -cne [string]$index.$k) {
        throw "Manifest mismatch at $k. Get a fresh matching update set."
    }
}
$report = [ordered]@{
    action = $null
    target_tag = $info.tag
    target_bridge_build = $info.bridge_build
    target_native_build = $info.native_build
    release_verified = $false
    install_dir = $null
    architecture = $null
    files = $null
    launcher_review = $false
    running = $null
    port = $null
    live_bridge_version = $null
    live_bridge_build = $null
    live_native_build = $null
}
if ($CheckFiles) { Send-Plan 'files_match'; return }
Confirm-StableRelease
if ($ReleaseOnly) { Send-Plan 'release_verified'; return }

if (Test-Path -LiteralPath (Join-Path $PSScriptRoot 'payload')) { throw 'Use a clean staging folder, separate from an offline bundle.' }
$workerQuery = "Name='sakpung_muse_server.exe' OR Name='sakpung_muse_server_dma.exe'"
$workers = @(Get-CimInstance -ClassName Win32_Process -Filter $workerQuery -Property ExecutablePath,ParentProcessId)
if (@($workers | Where-Object { !$_.ExecutablePath }).Count) { Send-Plan 'review_process'; return }
$runningRoots = @($workers | ForEach-Object { [IO.Path]::GetDirectoryName($_.ExecutablePath) })
if (!$InstallDir) {
    $here = (Get-Location).Path
    # Windows PowerShell 5.1 may initialize in PSHOME when an inherited
    # working directory contains square brackets. Keep that path literal.
    if ($here -eq $PSHOME) { $here = [Environment]::CurrentDirectory }
    $roots = @($runningRoots)
    if ([IO.File]::Exists((Join-Path $here 'sakpung_muse_server.exe')) -and
        [IO.File]::Exists((Join-Path $here 'sakpung_muse_http_server.py'))) { $roots += $here }
    $roots = @($roots | Sort-Object -Unique)
    if (!$roots.Count) { Send-Plan 'locate_installation'; return }
    if ($roots.Count -ne 1) {
        $report.candidates = $roots
        Send-Plan 'choose_installation'
        return
    }
    $InstallDir = $roots[0]
}
$dir = Get-Item -LiteralPath $InstallDir -Force
if (!$dir.PSIsContainer -or $dir.PSProvider.Name -ne 'FileSystem' -or
    !$dir.FullName.StartsWith($dir.PSDrive.Root,[StringComparison]::OrdinalIgnoreCase) -or
    $dir.FullName.StartsWith('\\')) { throw 'Use a local Windows runtime directory.' }
if ($dir.FullName -eq $dir.PSDrive.Root -or $dir.FullName -match '(?i)(^|\\)\.muse-backups(\\|$)') {
    throw 'Refusing a drive root or a backup. Select the real runtime directory.'
}
$dir = Get-Item -LiteralPath ($dir.FullName.TrimEnd('\')) -Force
for ($entry = $dir; $null -ne $entry; $entry = $entry.Parent) {
    if ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint) {
        throw 'Select the real installation path, not a linked folder.'
    }
}
$report.install_dir = $dir.FullName
$active = @($workers | Where-Object { [IO.Path]::GetDirectoryName($_.ExecutablePath) -eq $dir.FullName })
if ($active.Count -gt 1) { Send-Plan 'review_process'; return }
if (!$active.Count) {
    $py = @(Get-CimInstance -ClassName Win32_Process -Filter "(Name='python.exe' OR Name='pythonw.exe') AND CommandLine LIKE '%sakpung_muse_http_server.py%'" -Property CommandLine)
    foreach ($p in $py) {
        if (!$p.CommandLine -or $p.CommandLine.Replace('/','\').IndexOf((Join-Path $dir.FullName 'sakpung_muse_http_server.py'),[StringComparison]::OrdinalIgnoreCase) -ge 0) {
            Send-Plan 'review_process'
            return
        }
    }
    if ($Port) { Send-Plan 'review_process'; return }
}
$report.running = [bool]$active.Count
if ((Get-UpdateDigest $updater) -cne $info.updater_sha256) { throw 'Updater changed during inspection.' }
$plan = & $updater -InstallDir $dir.FullName -PlanOnly -WarningVariable notices -WarningAction SilentlyContinue
$report.launcher_review = [bool]$notices
if ($plan.Runtime -ne $dir.FullName -or $plan.Version -cne $info.tag -or $plan.Build -cne $info.bridge_build -or
    $plan.Status -notin @('Planned','Already current')) { throw 'Unexpected updater response.' }
$report.architecture = $plan.Architecture
$report.files = $plan.Files
if (!$active.Count) {
    if ($plan.Files) { Send-Plan 'patch_stopped' }
    else { Send-Plan 'current_stopped' }
    return
}
try { $health = Get-LocalHealth $active[0] $dir.FullName }
catch { Send-Plan 'review_health'; return }
Send-Plan (Get-RunningAction $health)

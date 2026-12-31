#Requires -Version 5.1
<#
.SYNOPSIS
Prepare a verified SAKPUNG Muse v0.3.3 Windows runtime in a new folder.
.DESCRIPTION
On a multi-GPU server select -GpuIndex N. To prepare a download for a
different PC, specify -Architecture sm120a, sm89, or sm86 instead.
-PlanOnly does not download or create anything. -Archive uses a local ZIP.
No running processes, model files, settings or execution policies are changed.
.EXAMPLE
.\Get-MuseRuntime.ps1 -GpuIndex 0 -PlanOnly
.EXAMPLE
.\Get-MuseRuntime.ps1 -Architecture sm89 -Destination C:\Muse
#>
[CmdletBinding(DefaultParameterSetName='GPU')]
param(
    [Parameter(ParameterSetName='GPU')]
    [ValidateRange(0, 999)]
    [int]$GpuIndex = 0,
    [Parameter(ParameterSetName='Arch', Mandatory)]
    [ValidateSet('sm120a', 'sm89', 'sm86')]
    [string]$Architecture,
    [string]$Destination = '.',
    [string]$Archive,
    [switch]$PlanOnly
)

$ErrorActionPreference = 'Stop'
$version = '0.3.3'
$digests = @{
    'sm120a' = '122ebaf9755b835ded73c9e437d414027744dfe1fb621d518079078580dc5672'
    'sm89'   = 'b0c351e29bfdb1c54ec28d03fa589e256979913ea9e536974c30949a80d29b3a'
    'sm86'   = 'd850dae759e4a88ccfbc4d95c3e089a7d9942725b762238eb518a59d34c8784c'
}
$gpu = $null
$launcher = $null
if ($PSCmdlet.ParameterSetName -eq 'GPU') {
    if (-not (Get-Command 'nvidia-smi.exe' -CommandType Application -ErrorAction SilentlyContinue)) {
        throw 'nvidia-smi.exe not found. On the GPU host, check your NVIDIA driver. For a manual download specify -Architecture.'
    }
    $row = @(nvidia-smi.exe -i $GpuIndex --query-gpu=name,memory.total --format=csv,noheader,nounits)
    if ($LASTEXITCODE -ne 0 -or $row.Count -ne 1 -or $row[0] -notmatch '^(.*\bRTX\s+(30|40|50)\d{2}[^,]*),\s*(\d+)\s*$') {
        throw 'Could not identify a supported GeForce GPU. Check -GpuIndex or select -Architecture manually.'
    }
    $gpu = $Matches[1].Trim()
    $family = $Matches[2]
    $mib = [int]$Matches[3]
    $Architecture = @{'50'='sm120a';'40'='sm89';'30'='sm86'}[$family]
    if ($mib -ge 31000 -and $family -eq '50') { $launcher = 'start_5090.ps1' }
    elseif ($mib -ge 23000 -and $family -eq '40') { $launcher = 'start_4090.ps1' }
    elseif ($mib -ge 23000 -and $family -eq '30') { $launcher = 'start_3090.ps1' }
    elseif ($mib -ge 15500 -and $family -ne '30') { $launcher = 'start_16gb_c1.ps1' }
    elseif ($mib -ge 11500) { $launcher = 'start_12gb_c1.ps1' }
    else { throw "GPU $GpuIndex has less than the supported 12 GB tier. No download made." }
}
$Architecture = $Architecture.ToLowerInvariant()
$stem = "sakpung-muse-v$version-win64-$Architecture"
$fileName = "$stem.zip"
$uri = "https://github.com/sakpung-dev/sakpung-muse/releases/download/v$version/$fileName"
$base = [IO.Path]::GetFullPath($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination))
$target = Join-Path $base $stem
$expected = $digests[$Architecture]
$report = [ordered]@{
    Version = $version
    GPU = $gpu
    Architecture = $Architecture
    Download = $uri
    SHA256 = $expected
    Runtime = $target
    Launcher = $launcher
    Status = 'Planned'
}
if ($PlanOnly) { return [pscustomobject]$report }
if (Test-Path -LiteralPath $target) { throw "Folder already exists. Choose a fresh -Destination. Left untouched: $target" }
if ($Archive) {
    $path = (Get-Item -LiteralPath $Archive -ErrorAction Stop).FullName
} else {
    $path = Join-Path $base $fileName
    if (Test-Path -LiteralPath $path) {
        Write-Verbose 'Checking the existing ZIP against the pinned release digest.'
    } else {
        [void][IO.Directory]::CreateDirectory($base)
        $tmp = Join-Path $base ($fileName + '.' + [guid]::NewGuid().ToString('N') + '.part')
        $ProgressPreference = 'SilentlyContinue'
        try {
            Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $tmp -TimeoutSec 180
            if ((Get-FileHash -LiteralPath $tmp -Algorithm SHA256).Hash -ne $expected) {
                throw 'Downloaded ZIP checksum mismatch. Nothing was extracted.'
            }
            [IO.File]::Move($tmp, $path)
        } finally {
            if ([IO.File]::Exists($tmp)) { Remove-Item -LiteralPath $tmp -Force }
        }
    }
}
if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $expected) {
    throw 'Wrong build or checksum mismatch. Nothing was extracted. Check the archive and selected GPU.'
}
if (Test-Path -LiteralPath $target) { throw 'Destination changed during verification. Existing files left untouched.' }
Expand-Archive -LiteralPath $path -DestinationPath $base
foreach ($item in @('sakpung_muse_http_server.py','test_tool_loop.py','requirements.txt',$launcher)) {
    if ($item -and -not (Test-Path -LiteralPath (Join-Path $target $item) -PathType Leaf)) {
        throw "Incomplete extraction: $item"
    }
}
$report.Status = 'Verified and extracted'
[pscustomobject]$report
Write-Host 'Preparation only. Keep your existing model directory and launch options. No server was started or stopped.'

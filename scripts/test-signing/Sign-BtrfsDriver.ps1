<#
.SYNOPSIS
  Signs a driver (.sys) or catalog (.cat) with a PFX using signtool (Windows SDK).
.PARAMETER DriverPath
  Path to btrfs.sys, btrfs.cat, or another PE/CAT to sign.
.PARAMETER PfxPath
  Path to the code-signing PFX (e.g. from New-TestCodeSigningCert.ps1).
.PARAMETER PfxPassword
  PFX password. If omitted and PFX is encrypted, you are prompted.
.PARAMETER SkipPageHashes
  Omit /ph (use for .cat files; /ph is for PE executables/drivers).
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $DriverPath,

    [Parameter(Mandatory)]
    [string] $PfxPath,

    [SecureString] $PfxPassword,

    [switch] $SkipPageHashes
)

$ErrorActionPreference = 'Stop'

$DriverPath = (Resolve-Path -LiteralPath $DriverPath).Path
$PfxPath = (Resolve-Path -LiteralPath $PfxPath).Path

if (-not (Test-Path $DriverPath)) {
    throw "File not found: $DriverPath"
}
if (-not (Test-Path $PfxPath)) {
    throw "PFX not found: $PfxPath"
}

$roots = @(
    'C:\Program Files (x86)\Windows Kits\10\bin',
    'C:\Program Files\Windows Kits\10\bin'
)

$signtool = $null
foreach ($root in $roots) {
    if (-not (Test-Path $root)) { continue }
    $candidates = Get-ChildItem -Path $root -Recurse -Filter 'signtool.exe' -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -match '\\x64\\signtool\.exe$' }
    if ($candidates) {
        $signtool = ($candidates | Sort-Object FullName -Descending | Select-Object -First 1).FullName
        break
    }
}

if (-not $signtool) {
    throw "signtool.exe (x64) not found under Windows Kits\10\bin. Install the Windows SDK."
}

Write-Host "Using: $signtool"

$plain = $null
if ($PfxPassword) {
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($PfxPassword)
    try {
        $plain = [Runtime.InteropServices.Marshal]::PtrToStringUni($bstr)
    }
    finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) | Out-Null
    }
}

$argList = @(
    'sign', '/v',
    '/fd', 'sha256',
    '/f', $PfxPath
)
if ($plain) {
    $argList += @('/p', $plain)
}

$ext = [IO.Path]::GetExtension($DriverPath).ToLowerInvariant()
if (-not $SkipPageHashes -and $ext -eq '.sys') {
    $argList += '/ph'
}

# Timestamp (optional; improves trust after cert expires). If it fails, retry without.
$timestampUrls = @(
    'http://timestamp.digicert.com',
    'http://timestamp.sectigo.com'
)

function Invoke-Sign {
    param([string[]] $ExtraArgs)
    $all = $argList + $ExtraArgs + @($DriverPath)
    Write-Host ("signtool " + ($all -join ' '))
    $p = Start-Process -FilePath $signtool -ArgumentList $all -Wait -PassThru -NoNewWindow
    return $p.ExitCode
}

$signed = $false
foreach ($ts in $timestampUrls) {
    $code = Invoke-Sign @('/tr', $ts, '/td', 'sha256')
    if ($code -eq 0) {
        $signed = $true
        break
    }
    Write-Warning "Timestamp $ts failed (exit $code). Trying next or unsigned timestamp..."
}

if (-not $signed) {
    Write-Warning "Signing without RFC3161 timestamp (still valid for many test setups)."
    $code = Invoke-Sign @()
    if ($code -ne 0) {
        throw "signtool failed with exit code $code"
    }
}

Write-Host "Signed: $DriverPath"

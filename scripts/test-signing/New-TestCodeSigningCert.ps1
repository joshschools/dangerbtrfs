<#
.SYNOPSIS
  Creates a self-signed code-signing certificate and exports PFX + CER for test-signing drivers.
.PARAMETER Subject
  Certificate subject (default CN=WinBtrfs Test Code Signing).
.PARAMETER OutDir
  Directory for winbtrfs-testsign.pfx and winbtrfs-testsign.cer (default: script directory).
.PARAMETER Password
  PFX password as SecureString. If omitted, you are prompted.
.PARAMETER ValidYears
  Certificate validity in years (default 5).
#>
[CmdletBinding()]
param(
    [string] $Subject = 'CN=WinBtrfs Test Code Signing',
    [string] $OutDir = $PSScriptRoot,
    [SecureString] $Password,
    [int] $ValidYears = 5
)

$ErrorActionPreference = 'Stop'

if (-not $Password) {
    $Password = Read-Host -AsSecureString 'PFX password'
}

if (-not (Test-Path $OutDir)) {
    New-Item -ItemType Directory -Path $OutDir | Out-Null
}

$pfxPath = Join-Path $OutDir 'winbtrfs-testsign.pfx'
$cerPath = Join-Path $OutDir 'winbtrfs-testsign.cer'

$notAfter = (Get-Date).AddYears($ValidYears)

Write-Host "Creating code-signing certificate: $Subject (valid until $notAfter)"

$cert = New-SelfSignedCertificate `
    -Subject $Subject `
    -Type CodeSigningCert `
    -KeySpec Signature `
    -KeyUsage DigitalSignature `
    -KeyExportPolicy Exportable `
    -CertStoreLocation 'Cert:\CurrentUser\My' `
    -HashAlgorithm SHA256 `
    -NotAfter $notAfter `
    -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3')

try {
    Export-PfxCertificate -Cert $cert -FilePath $pfxPath -Password $Password | Out-Null
    Export-Certificate -Cert $cert -FilePath $cerPath -Type CERT | Out-Null
}
finally {
    Remove-Item -LiteralPath $cert.PSPath -Force
}

Write-Host "Wrote:"
Write-Host "  $pfxPath"
Write-Host "  $cerPath"
Write-Host ""
Write-Host "Optional (elevated): import CER into Local Machine Trusted Root:"
Write-Host "  Import-Certificate -FilePath '$cerPath' -CertStoreLocation Cert:\LocalMachine\Root"

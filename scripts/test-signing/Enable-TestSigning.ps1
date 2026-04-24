#Requires -RunAsAdministrator
<#
.SYNOPSIS
  Enables Windows test-signing mode (bcdedit testsigning on).
.NOTES
  Reboot required. Shows "Test Mode" watermark. Development use only.
#>

$ErrorActionPreference = 'Stop'

$bcdedit = Join-Path $env:WINDIR 'System32\bcdedit.exe'
if (-not (Test-Path $bcdedit)) {
    throw "bcdedit not found at $bcdedit"
}

Write-Host "Enabling test signing..."
& $bcdedit /set testsigning ON | Out-Host

Write-Host ""
Write-Host "Test signing is ON. Reboot the PC, then sign btrfs.sys (and btrfs.cat if you use the INF catalog)."
Write-Host "To disable later (elevated): bcdedit /set testsigning OFF"

# Test (self-signed) driver signing

This is for **development machines only**. You enable Windows **Test Mode**, create a **self-signed code-signing certificate**, and sign `btrfs.sys` (and usually `btrfs.cat`) with `signtool`. You do **not** get a Microsoft attestation signature; Secure Boot can stay on, but the desktop shows a **“Test Mode”** watermark.

## 1. Enable test signing (once, Administrator)

In an elevated PowerShell:

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
.\Enable-TestSigning.ps1
```

Reboot when prompted.

To turn it off later:

```powershell
bcdedit /set testsigning OFF
```

## 2. Create a test code-signing certificate (once per machine or per PFX)

```powershell
.\New-TestCodeSigningCert.ps1
```

Defaults write `winbtrfs-testsign.pfx` and `winbtrfs-testsign.cer` next to the script. Set a strong password when prompted (or use `-Password` for automation).

Optional but helps some installs: import the **.cer** into **Local Computer → Trusted Root Certification Authorities** (via `certlm.msc`) or:

```powershell
Import-Certificate -FilePath .\winbtrfs-testsign.cer -CertStoreLocation Cert:\LocalMachine\Root
```

(Run elevated.)

## 3. Sign the driver

After you build `btrfs.sys` (e.g. under `build-mingw\` or MSVC output):

```powershell
.\Sign-BtrfsDriver.ps1 -DriverPath 'C:\path\to\btrfs.sys' -PfxPath .\winbtrfs-testsign.pfx
```

The script looks for `signtool.exe` under the Windows 10/11 SDK. Kernel drivers use the **`/ph`** (page hashes) flag when supported.

## 4. Catalog file (`btrfs.inf` references `btrfs.cat`)

Official packages ship a signed catalog. For a **full** INF install you should:

1. Copy `btrfs.sys`, `shellbtrfs.dll`, `ubtrfs.dll`, `mkbtrfs.exe`, `src\btrfs.inf`, `src\btrfs-vol.inf` into one folder (match the INF layout you use to install).
2. From **“x64 Native Tools”** or a WDK prompt, build the catalog:

   ```text
   Inf2Cat.exe /driver:"C:\path\to\package" /os:10_X64
   ```

3. Sign the catalog:

   ```powershell
   .\Sign-BtrfsDriver.ps1 -DriverPath 'C:\path\to\package\btrfs.cat' -PfxPath .\winbtrfs-testsign.pfx -SkipPageHashes
   ```

   (`/ph` applies to PE images; use `-SkipPageHashes` for `.cat` files.)

Then right-click `btrfs.inf` → Install.

## Linux-built `btrfs.sys`

You can sign on Linux with `osslsigncode` (see `sign-linux.sh`) **or** copy the file to Windows and use `Sign-BtrfsDriver.ps1`.

## References

- [Driver signing requirements](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/code-signing-reqs) (production path; test signing is stricter than “unsigned” but looser than attestation.)
- [The testsigning boot configuration option](https://learn.microsoft.com/en-us/windows-hardware/drivers/install/the-testsigning-boot-configuration-option)
